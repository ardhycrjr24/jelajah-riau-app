// lib/screens/profil_screen.dart
// Tab Profil pada HomeScreen (tahap P10: avatar, nama, email, edit nama, & keluar).

import 'package:flutter/material.dart';

import '../data/platform_storage_factory.dart';
import '../data/storage_contracts.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../widgets/profil/desktop_profil_layout.dart';
import 'edit_profil_screen.dart';
import 'login_screen.dart';

/// Layar tab Profil yang menerima `email` dari `HomeScreen`,
/// memuat dan menyimpan nama tampilan secara permanen (SQLite di Android / localStorage di Web),
/// mendukung ubah nama via `await Navigator.push<String>`, serta keluar via `pushAndRemoveUntil`.
class ProfilScreen extends StatefulWidget {
  final String email;
  final String? initialDisplayName;
  final ProfilStorage? profilStorage;
  final ValueChanged<String>? onNamaBerubah;
  final Future<void> Function(String namaBaru)? onNamaDisimpanSync;
  final Future<void> Function()? onLogoutRevoke;

  const ProfilScreen({
    super.key,
    required this.email,
    this.initialDisplayName,
    this.profilStorage,
    this.onNamaBerubah,
    this.onNamaDisimpanSync,
    this.onLogoutRevoke,
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late String _nama;
  late final ProfilStorage? _storage;
  bool _sudahDieditSesiIni = false;

  @override
  void initState() {
    super.initState();
    final namaAwal = widget.initialDisplayName?.trim() ?? '';
    final bagianDepan = widget.email.split('@').first.trim();
    _nama = namaAwal.isNotEmpty
        ? namaAwal
        : (bagianDepan.isNotEmpty ? bagianDepan : 'Pengguna');

    final isWidgetTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    _storage = widget.profilStorage ??
        (isWidgetTest ? null : createPlatformProfilStorage());
    _muatNamaTersimpan();
  }

  @override
  void didUpdateWidget(covariant ProfilScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final cloudBaru = widget.initialDisplayName?.trim() ?? '';
    final cloudLama = oldWidget.initialDisplayName?.trim() ?? '';
    if (!_sudahDieditSesiIni &&
        cloudBaru.isNotEmpty &&
        cloudBaru != cloudLama &&
        cloudBaru != _nama) {
      _nama = cloudBaru;
    }
  }

  Future<void> _muatNamaTersimpan() async {
    final storage = _storage;
    if (storage == null) return;
    try {
      final tersimpan = await storage.bacaNama(widget.email);
      if (!mounted || tersimpan == null || tersimpan.isEmpty) return;
      if (_sudahDieditSesiIni) return;
      if (tersimpan != _nama) {
        setState(() {
          _nama = tersimpan;
        });
      }
      widget.onNamaBerubah?.call(tersimpan);
    } catch (_) {
      // Tetap gunakan nama bawaan dari email bila storage lokal tidak tersedia.
    }
  }

  /// Membuka `EditProfilScreen` dan menunggu hasil nama baru.
  /// Menyimpan nama baru ke penyimpanan lokal lintas platform (SQLite/Web)
  /// dan memicu sinkronisasi cloud opsional sebelum menampilkan branded toast.
  Future<void> _bukaEditNama() async {
    final hasil = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) => EditProfilScreen(nama: _nama),
      ),
    );
    if (!mounted || hasil == null) return;

    final namaBaru = hasil.trim();
    if (namaBaru.isEmpty || namaBaru == _nama.trim()) return;

    final storage = _storage;
    if (storage != null) {
      try {
        await storage.simpanNama(widget.email, namaBaru);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Gagal menyimpan perubahan nama. Coba lagi.'),
            ),
          );
        return;
      }
    }

    if (!mounted) return;
    _sudahDieditSesiIni = true;
    setState(() {
      _nama = namaBaru;
    });
    widget.onNamaBerubah?.call(namaBaru);

    final syncCb = widget.onNamaDisimpanSync;
    if (syncCb != null) {
      syncCb(namaBaru).catchError((_) {});
    }

    _tampilkanNotifikasiNamaBerhasil();
  }

  /// Menampilkan notifikasi branded toast secara lokal menggunakan `ScaffoldMessenger`
  /// dan `SnackBar` tanpa mengubah tema global maupun notifikasi di layar lain.
  void _tampilkanNotifikasiNamaBerhasil() {
    final colorScheme = Theme.of(context).colorScheme;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          clipBehavior: Clip.none,
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          duration: const Duration(milliseconds: 2500),
          dismissDirection: DismissDirection.down,
          content: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Container(
                key: const Key('profil_nama_toast'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: colorScheme.onPrimary.withValues(alpha: 0.14),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.charcoal.withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.16),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 19,
                      color: colorScheme.onPrimary,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'Nama berhasil diperbarui',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: const ['Roboto'],
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                          height: 1.25,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  }

  /// Menampilkan dialog konfirmasi logout; jika dikonfirmasi, hapus seluruh riwayat route
  /// dan arahkan pengguna kembali ke `LoginScreen`.
  Future<void> _konfirmasiKeluar() async {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colorScheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          icon: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.errorContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.logout,
              size: 22,
              color: colorScheme.error,
            ),
          ),
          title: Text(
            'Keluar dari akun?',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          content: Text(
            'Anda perlu masuk kembali untuk mengakses aplikasi.',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          actions: [
            TextButton(
              key: const Key('logout_batal_btn'),
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              key: const Key('logout_konfirmasi_btn'),
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.error,
                foregroundColor: colorScheme.onError,
                shape: const StadiumBorder(),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (konfirmasi == true) {
      final revoke = widget.onLogoutRevoke;
      if (revoke != null) {
        try {
          await revoke();
        } catch (_) {
          // Tetap lanjutkan logout lokal walau server sementara tidak terjangkau.
        }
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final inisial = _nama.isNotEmpty ? _nama[0].toUpperCase() : '?';

    final identityCard = Card(
      margin: EdgeInsets.zero,
      elevation: 0.5,
      color: colorScheme.surfaceContainerLowest,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 38,
              backgroundColor: colorScheme.primaryContainer,
              foregroundColor: colorScheme.onPrimaryContainer,
              child: Text(
                inisial,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _nama,
              key: const Key('profil_nama_text'),
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.email,
              key: const Key('profil_email_text'),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Divider(
              height: 1,
              thickness: 1,
              color: colorScheme.surfaceContainerHigh,
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status Akun',
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Aktif · Jelajah Riau',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final actionButtons = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            key: const Key('profil_edit_nama_btn'),
            onPressed: _bukaEditNama,
            style: FilledButton.styleFrom(
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit Nama'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            key: const Key('profil_keluar_btn'),
            onPressed: _konfirmasiKeluar,
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              backgroundColor: colorScheme.surfaceContainerLowest,
              side: BorderSide(color: colorScheme.error, width: 1.2),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Keluar'),
          ),
        ),
      ],
    );

    final viewport = ResponsiveLayout.of(context);
    if (viewport == ViewportClass.desktop || viewport == ViewportClass.tablet) {
      return Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: SafeArea(
          child: DesktopProfilLayout(
            nama: _nama,
            email: widget.email,
            isDesktop: viewport == ViewportClass.desktop,
            onEditNama: _bukaEditNama,
            onKeluar: _konfirmasiKeluar,
          ),
        ),
      );
    }

    // Mobile (< 600 px): pertahankan persis layout mobile Profil yang sudah lulus audit.
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profil',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                identityCard,
                const SizedBox(height: 20),
                actionButtons,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
