// lib/screens/home_screen.dart
// Wadah utama 3 tab (Jelajah, Favorit, Profil) responsif V4 Concept B:
// - Mobile (< 600 px): Bottom NavigationBar Material 3 (68 px)
// - Tablet (600–1023 px): NavigationRail kiri (88 px) + IndexedStack
// - Desktop (>= 1024 px): Top Editorial Canopy Bar (#174C3C + pita emas 8 px) + IndexedStack

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../data/platform_storage_factory.dart';
import '../data/storage_contracts.dart';
import '../providers/favorit_provider.dart';
import '../services/auth_service.dart';
import '../services/session_storage.dart';
import '../services/sync_service.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../widgets/navigation/desktop_navigation.dart';
import '../widgets/navigation/mobile_navigation.dart';
import '../widgets/navigation/tablet_navigation.dart';
import 'daftar_screen.dart';
import 'favorit_screen.dart';
import 'profil_screen.dart';

/// Layar utama setelah login dengan 3 destinasi wajib:
/// Jelajah (`DaftarScreen`), Favorit (`FavoritScreen`), dan Profil (`ProfilScreen`).
/// Isi tab dibungkus `IndexedStack` agar state pencarian dan profil tidak hilang saat berpindah tab.
class HomeScreen extends StatefulWidget {
  final String email;
  final String? userId;
  final String? initialDisplayName;
  final String? sessionToken;
  final SyncService? syncService;
  final AuthService? authService;
  final SessionStorage? sessionStorage;
  final ProfilStorage? profilStorage;

  const HomeScreen({
    super.key,
    required this.email,
    this.userId,
    this.initialDisplayName,
    this.sessionToken,
    this.syncService,
    this.authService,
    this.sessionStorage,
    this.profilStorage,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  SyncService? _activeSync;
  FavoritProvider? _boundFavoritProvider;
  String? _displayName;
  bool _namaDieditLokal = false;

  SessionStorage get _effectiveSessionStorage =>
      widget.sessionStorage ?? PlatformSessionStorage.instance;

  ProfilStorage? get _effectiveProfilStorage {
    if (widget.profilStorage != null) return widget.profilStorage;
    final isWidgetTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    return isWidgetTest ? null : createPlatformProfilStorage();
  }

  AuthService? get _effectiveAuthService {
    if (widget.authService != null) return widget.authService;
    if (AppConfig.isBackendConfigured) return const AuthService();
    return null;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDisplayName?.trim() ?? '';
    if (initial.isNotEmpty) {
      _displayName = initial;
    }
    final token = widget.sessionToken?.trim() ?? '';
    if (widget.syncService != null) {
      _activeSync = widget.syncService;
    } else if (AppConfig.isBackendConfigured && (kIsWeb || token.isNotEmpty)) {
      _activeSync = SyncService(sessionToken: kIsWeb ? null : token);
    }

    if (_activeSync != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _hubungkanSinkronisasi();
      });
    }
  }

  Future<void> _hubungkanSinkronisasi() async {
    final sync = _activeSync;
    if (!mounted || sync == null) return;
    final favoritProvider = context.read<FavoritProvider>();
    _boundFavoritProvider = favoritProvider;

    final currentUserId = widget.userId?.trim() ?? '';
    final lastUserId = await _effectiveSessionStorage.readLastSyncedUserId();
    if (!mounted) return;

    final gantiAkun = currentUserId.isNotEmpty &&
        lastUserId != null &&
        lastUserId.isNotEmpty &&
        lastUserId != currentUserId;

    try {
      if (gantiAkun) {
        // Isolasi lintas-akun: JANGAN menggabungkan cache lokal milik akun sebelumnya
        // ke akun baru. Ambil daftar favorit sah milik akun baru dari D1 lalu ganti cache.
        final serverIds = await sync.fetchFavorites();
        if (!mounted) return;
        await favoritProvider.siapkanUntukAkun(
          serverIds: serverIds,
          gantiAkun: true,
        );
        await _effectiveSessionStorage.writeLastSyncedUserId(currentUserId);
      } else {
        // Akun sama atau pemulihan sesi: gabungkan aman secara offline-first.
        final merged = await sync.syncFavorites(
          favoritProvider.ids,
          merge: true,
        );
        if (!mounted) return;
        await favoritProvider.siapkanUntukAkun(
          serverIds: merged,
          gantiAkun: false,
        );
        if (currentUserId.isNotEmpty) {
          await _effectiveSessionStorage.writeLastSyncedUserId(currentUserId);
        }
      }

      if (!mounted) return;
      favoritProvider.onChangedSync = (ids) async {
        await sync.syncFavorites(ids, merge: false);
      };
    } catch (_) {
      // Tetap offline-first bila server sementara tidak terjangkau;
      // data lokal tidak pernah dihapus saat kegagalan jaringan.
      if (!gantiAkun && mounted) {
        favoritProvider.onChangedSync = (ids) async {
          await sync.syncFavorites(ids, merge: false);
        };
      }
    }

    // Tarik nama tampilan terbaru dari D1 (`GET /api/profile`) secara terpisah
    // agar kegagalan salah satu endpoint tidak saling menghalangi.
    try {
      final cloudName = await sync.fetchDisplayName();
      if (!mounted || cloudName == null || cloudName.isEmpty) return;
      if (_namaDieditLokal) return;
      final storage = _effectiveProfilStorage;
      if (storage != null) {
        await storage.simpanNama(widget.email, cloudName).catchError((_) {});
      }
      if (!mounted || _namaDieditLokal) return;
      if (_displayName != cloudName) {
        setState(() {
          _displayName = cloudName;
        });
      }
    } catch (_) {
      // Tetap gunakan nama lokal / sesi bila server sementara tidak terjangkau.
    }
  }

  Future<void> _handleLogoutRevoke() async {
    if (_boundFavoritProvider != null) {
      _boundFavoritProvider!.onChangedSync = null;
    }
    final auth = _effectiveAuthService;
    if (auth != null) {
      await auth.signOut(token: widget.sessionToken);
    }
    await _effectiveSessionStorage.clearSession();
  }

  @override
  void dispose() {
    if (_boundFavoritProvider != null) {
      _boundFavoritProvider!.onChangedSync = null;
    }
    super.dispose();
  }

  void _pilihTab(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildIndexedContent() {
    final sync = _activeSync;
    return IndexedStack(
      index: _selectedIndex,
      children: [
        const DaftarScreen(),
        const FavoritScreen(),
        ProfilScreen(
          email: widget.email,
          initialDisplayName: _displayName,
          profilStorage: widget.profilStorage,
          onNamaBerubah: (namaBaru) {
            if (!mounted || _displayName == namaBaru) return;
            setState(() {
              _displayName = namaBaru;
            });
          },
          onNamaDisimpanSync: sync == null
              ? null
              : (namaBaru) {
                  _namaDieditLokal = true;
                  return sync.updateDisplayName(namaBaru);
                },
          onLogoutRevoke: (_effectiveAuthService != null ||
                  widget.sessionStorage != null)
              ? _handleLogoutRevoke
              : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewport = ResponsiveLayout.of(context);
    final favoritCount = context.select<FavoritProvider, int>(
      (provider) => provider.ids.length,
    );

    if (viewport == ViewportClass.desktop) {
      return Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: Column(
          children: [
            DesktopNavigation(
              selectedIndex: _selectedIndex,
              favoritCount: favoritCount,
              email: widget.email,
              displayName: _displayName,
              onSelectTab: _pilihTab,
            ),
            Expanded(child: _buildIndexedContent()),
          ],
        ),
      );
    }

    if (viewport == ViewportClass.tablet) {
      return Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: Row(
          children: [
            TabletNavigation(
              selectedIndex: _selectedIndex,
              favoritCount: favoritCount,
              onSelectTab: _pilihTab,
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: ConceptBColors.hairlineRule,
            ),
            Expanded(child: _buildIndexedContent()),
          ],
        ),
      );
    }

    // Mobile (< 600 px): pertahankan persis struktur Android Concept B.
    return Scaffold(
      body: _buildIndexedContent(),
      bottomNavigationBar: MobileNavigation(
        selectedIndex: _selectedIndex,
        onSelectTab: _pilihTab,
      ),
    );
  }
}
