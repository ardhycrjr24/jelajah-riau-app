// lib/screens/kecamatan_explorer_screen.dart
// Layar Kecamatan Explorer Jelajah Riau (172 kecamatan pada 12 kabupaten/kota):
// - Desktop (>= 1024 px): Header editorial Warm White + layout 2 kolom (daftar samping | peta utama).
// - Tablet (600–1023 px): Proporsi 2 kolom seimbang (daftar 304 px | peta interaktif).
// - Mobile (< 600 px): Layout nyaman satu layar dengan switcher Daftar | Peta (tanpa memaksa 2 kolom).
// - Sinkronisasi dua arah: daftar <-> marker peta + pencarian & filter konsisten.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/kab_kota_data.dart';
import '../data/kecamatan_data.dart';
import '../models/kecamatan.dart';
import '../theme/app_theme.dart';
import '../utils/kecamatan_clustering.dart';
import '../utils/responsive_layout.dart';
import '../widgets/kecamatan/kecamatan_list_panel.dart';
import '../widgets/kecamatan/kecamatan_map_panel.dart';
import 'kecamatan_detail_screen.dart';
import 'login_screen.dart';

/// Layar interaktif untuk menjelajahi seluruh 172 kecamatan di 12 kabupaten/kota Provinsi Riau.
class KecamatanExplorerScreen extends StatefulWidget {
  /// Opsional: prafilter langsung ke satu kabupaten/kota (mis. dari halaman Detail Kab/Kota).
  final int? initialKabKotaId;

  /// Opsional: ID kecamatan yang langsung dipilih & difokuskan di peta
  /// (mis. dari halaman Detail Kecamatan).
  final String? initialKecamatanId;

  /// Opsional: override dataset untuk pengujian otomatis (termasuk uji koordinat tidak valid).
  final List<Kecamatan>? datasetOverride;

  /// Opsional: override TileProvider peta untuk pengujian widget offline.
  final TileProvider? tileProvider;

  const KecamatanExplorerScreen({
    super.key,
    this.initialKabKotaId,
    this.initialKecamatanId,
    this.datasetOverride,
    this.tileProvider,
  });

  @override
  State<KecamatanExplorerScreen> createState() =>
      _KecamatanExplorerScreenState();
}

class _KecamatanExplorerScreenState extends State<KecamatanExplorerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _listScrollController = ScrollController();
  final MapController _mapController = MapController();
  final Map<String, GlobalKey> _itemKeys = <String, GlobalKey>{};

  int? _selectedKabKotaId;
  StatusVerifikasiKoordinat? _statusFilter;
  String _searchQuery = '';
  String? _selectedKecamatanId;
  double _currentZoom = 7.4;

  /// Khusus Mobile (< 600 px): `0 = Daftar`, `1 = Peta`.
  int _mobileViewIndex = 0;

  List<Kecamatan> get _dataset => widget.datasetOverride ?? daftarKecamatanRiau;

  @override
  void initState() {
    super.initState();
    _selectedKabKotaId = widget.initialKabKotaId;
    _selectedKecamatanId = widget.initialKecamatanId;
    final kecamatanAwal = _kecamatanById(widget.initialKecamatanId);
    if (kecamatanAwal != null) {
      _selectedKabKotaId ??= kecamatanAwal.kabKotaId;
      // Saat dibuka dari Detail Kecamatan, langsung tampilkan peta terfokus
      // pada mobile agar pengguna melihat lokasi kecamatan yang dipilih.
      _mobileViewIndex = 1;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (kecamatanAwal != null) {
        _fokusKecamatan(kecamatanAwal);
      } else {
        _fitVisibleMarkers();
      }
    });
  }

  Kecamatan? _kecamatanById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final item in _dataset) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Memfokuskan kamera peta ke satu kecamatan terpilih tanpa mengubah filter
  /// pencarian/status yang sudah ada. Bila koordinat tidak tersedia, peta
  /// kembali menampilkan seluruh kecamatan yang lolos filter.
  void _fokusKecamatan(Kecamatan kecamatan) {
    if (!kecamatan.memilikiKoordinatValid) {
      _fitVisibleMarkers();
      return;
    }
    _safeMoveCamera(LatLng(kecamatan.lat!, kecamatan.lon!), 12.5);
    _scrollListToKecamatan(kecamatan);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _listScrollController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  List<Kecamatan> get _filteredKecamatan {
    final q = _searchQuery.trim().toLowerCase();
    return _dataset
        .where((item) {
          if (_selectedKabKotaId != null &&
              item.kabKotaId != _selectedKabKotaId) {
            return false;
          }
          if (_statusFilter != null && item.statusVerifikasi != _statusFilter) {
            return false;
          }
          if (q.isEmpty) return true;
          return item.nama.toLowerCase().contains(q) ||
              item.kodeWilayah.toLowerCase().contains(q) ||
              item.namaKabKota.toLowerCase().contains(q);
        })
        .toList(growable: false);
  }

  Kecamatan? get _selectedKecamatan {
    final id = _selectedKecamatanId;
    if (id == null) return null;
    for (final item in _filteredKecamatan) {
      if (item.id == id) return item;
    }
    return null;
  }

  void _ensureSelectionStillVisible() {
    if (_selectedKecamatanId == null) return;
    final stillThere = _filteredKecamatan.any(
      (item) => item.id == _selectedKecamatanId,
    );
    if (!stillThere) {
      _selectedKecamatanId = null;
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _ensureSelectionStillVisible();
    });
  }

  void _onClearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _ensureSelectionStillVisible();
    });
  }

  void _onSelectKabKota(int? kabKotaId) {
    setState(() {
      _selectedKabKotaId = kabKotaId;
      _ensureSelectionStillVisible();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fitVisibleMarkers();
    });
  }

  void _onSelectStatusFilter(StatusVerifikasiKoordinat? status) {
    setState(() {
      _statusFilter = status;
      _ensureSelectionStillVisible();
    });
  }

  void _onResetAll() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedKabKotaId = null;
      _statusFilter = null;
      _selectedKecamatanId = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fitVisibleMarkers();
    });
  }

  void _safeMoveCamera(LatLng center, double zoom) {
    try {
      _mapController.move(center, zoom);
      if ((zoom - _currentZoom).abs() >= 0.05) {
        setState(() => _currentZoom = zoom);
      }
    } catch (_) {
      // Abaikan bila MapController belum terpasang (mis. saat tab Daftar aktif di Mobile).
    }
  }

  void _fitVisibleMarkers() {
    final bounds = KecamatanClustering.boundsFor(_filteredKecamatan);
    try {
      if (bounds != null) {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: EdgeInsets.fromLTRB(
              56,
              72,
              56,
              _selectedKecamatanId != null ? 295 : 56,
            ),
            maxZoom: 12.2,
          ),
        );
        final nextZoom = _mapController.camera.zoom;
        if ((nextZoom - _currentZoom).abs() >= 0.1) {
          setState(() => _currentZoom = nextZoom);
        }
      } else {
        _mapController.move(KecamatanClustering.riauDefaultCenter, 7.4);
      }
    } catch (_) {
      // Abaikan bila peta sedang tidak terpasang pada mode Daftar Mobile.
    }
  }

  /// Interaksi Daftar → Peta: aktifkan kecamatan & arahkan peta ke markernya.
  void _onTapFromList(Kecamatan kec, {required bool isMobile}) {
    setState(() {
      _selectedKecamatanId = kec.id;
      if (isMobile) {
        _mobileViewIndex = 1;
      }
    });

    if (!kec.memilikiKoordinatValid) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Koordinat Kecamatan ${kec.nama} belum terverifikasi sehingga tidak ditampilkan sebagai marker peta.',
            ),
          ),
        );
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetZoom = _currentZoom < 11.5 ? 12.0 : _currentZoom;
      _safeMoveCamera(LatLng(kec.lat!, kec.lon!), targetZoom);
    });
  }

  /// Menggulir daftar ke item kecamatan terpilih meskipun item berada jauh di bawah
  /// daftar malas (`ListView` belum me-mount `GlobalKey` item di luar `cacheExtent`).
  void _scrollListToKecamatan(Kecamatan kec, {int attempt = 0}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final itemCtx = _itemKeys[kec.id]?.currentContext;
      if (itemCtx != null) {
        Scrollable.ensureVisible(
          itemCtx,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: 0.3,
        );
        return;
      }

      if (!_listScrollController.hasClients || attempt >= 3) return;

      // Hitung estimasi proporsional posisi item dalam daftar terkelompok 12 kab/kota
      final filtered = _filteredKecamatan;
      if (filtered.isEmpty) return;

      var unitsBefore = 0.0;
      var totalUnits = 0.0;
      var found = false;

      for (final kab in daftarKabKota) {
        final groupItems = filtered
            .where((item) => item.kabKotaId == kab.id)
            .toList(growable: false);
        if (groupItems.isEmpty) continue;

        // Header grup kabupaten/kota (~0.78 tinggi baris rata-rata)
        if (!found) unitsBefore += 0.78;
        totalUnits += 0.78;

        for (final item in groupItems) {
          final weight = item.isKantorCamatResmi ? 1.0 : 1.28;
          if (item.id == kec.id) {
            found = true;
          } else if (!found) {
            unitsBefore += weight;
          }
          totalUnits += weight;
        }
      }

      if (!found || totalUnits <= 0) return;

      final pos = _listScrollController.position;
      final totalExtent = pos.maxScrollExtent + pos.viewportDimension;
      final fraction = (unitsBefore / totalUnits).clamp(0.0, 1.0);
      final targetOffset =
          (fraction * totalExtent - pos.viewportDimension * 0.3).clamp(
            0.0,
            pos.maxScrollExtent,
          );

      _listScrollController.jumpTo(targetOffset);
      _scrollListToKecamatan(kec, attempt: attempt + 1);
    });
  }

  /// Interaksi Peta → Daftar: aktifkan kecamatan & gulir daftar agar item terlihat.
  void _onTapFromMap(Kecamatan kec) {
    setState(() {
      _selectedKecamatanId = kec.id;
    });
    _scrollListToKecamatan(kec);
  }

  void _onTapCluster(KecamatanMapCluster cluster) {
    try {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: cluster.bounds,
          padding: const EdgeInsets.all(56),
          maxZoom: 12.5,
        ),
      );
      final nextZoom = _mapController.camera.zoom;
      setState(() => _currentZoom = nextZoom);
    } catch (_) {
      _safeMoveCamera(cluster.center, (_currentZoom + 2.0).clamp(7.0, 13.0));
    }
  }

  void _zoomBy(double delta) {
    try {
      final cam = _mapController.camera;
      final nextZoom = (cam.zoom + delta).clamp(6.2, 17.0);
      _mapController.move(cam.center, nextZoom);
      setState(() => _currentZoom = nextZoom);
    } catch (_) {
      // Abaikan bila peta belum siap.
    }
  }

  void _handleBack() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
    }
  }

  String _activeSubtitle() {
    if (_selectedKabKotaId != null) {
      final kab = daftarKabKota.firstWhere(
        (e) => e.id == _selectedKabKotaId,
        orElse: () => daftarKabKota.first,
      );
      return '${kab.namaLengkap} · ${_filteredKecamatan.length} Kecamatan';
    }
    if (_searchQuery.trim().isNotEmpty || _statusFilter != null) {
      return 'Hasil Penyaringan · ${_filteredKecamatan.length} dari ${_dataset.length} Kecamatan BIG';
    }
    return '12 Kabupaten & Kota · ${_dataset.length} Kecamatan Resmi BIG';
  }

  @override
  Widget build(BuildContext context) {
    final viewport = ResponsiveLayout.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final filtered = _filteredKecamatan;
    final selected = _selectedKecamatan;

    final listWidget = KecamatanListPanel(
      searchController: _searchController,
      scrollController: _listScrollController,
      allKecamatan: _dataset,
      filteredKecamatan: filtered,
      selectedKabKotaId: _selectedKabKotaId,
      statusFilter: _statusFilter,
      selectedKecamatanId: selected?.id,
      itemKeys: _itemKeys,
      onSearchChanged: _onSearchChanged,
      onClearSearch: _onClearSearch,
      onSelectKabKota: _onSelectKabKota,
      onSelectStatusFilter: _onSelectStatusFilter,
      onResetAll: _onResetAll,
      onTapKecamatan: (kec) =>
          _onTapFromList(kec, isMobile: viewport == ViewportClass.mobile),
    );

    final mapWidget = KecamatanMapPanel(
      mapController: _mapController,
      visibleKecamatan: filtered,
      selectedKecamatan: selected,
      currentZoom: _currentZoom,
      isCompact: viewport == ViewportClass.mobile,
      tileProvider: widget.tileProvider,
      onZoomChanged: (z) => setState(() => _currentZoom = z),
      onSelectKecamatan: _onTapFromMap,
      onSelectCluster: _onTapCluster,
      onClearSelection: () => setState(() => _selectedKecamatanId = null),
      onZoomIn: () => _zoomBy(1.2),
      onZoomOut: () => _zoomBy(-1.2),
      onFitAll: _fitVisibleMarkers,
      onShowInList: viewport == ViewportClass.mobile
          ? () {
              setState(() => _mobileViewIndex = 0);
              if (selected != null) {
                _scrollListToKecamatan(selected);
              }
            }
          : null,
      onOpenDetail: (kec) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => KecamatanDetailScreen(
              kecamatan: kec,
              tileProvider: widget.tileProvider,
            ),
          ),
        );
      },
    );

    if (viewport == ViewportClass.desktop) {
      final isLarge = screenWidth >= ResponsiveLayout.largeDesktopBreakpoint;
      final sidebarWidth = isLarge ? 430.0 : 390.0;
      return Scaffold(
        key: const Key('kec_desktop_layout'),
        backgroundColor: ConceptBColors.ivoryBg,
        body: Column(
          children: [
            _ExplorerHeaderBar(
              isDesktop: true,
              subtitle: _activeSubtitle(),
              visibleCount: filtered.length,
              onBack: _handleBack,
              onFitAll: _fitVisibleMarkers,
            ),
            Expanded(
              child: Row(
                children: [
                  SizedBox(width: sidebarWidth, child: listWidget),
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: ConceptBColors.hairlineRule,
                  ),
                  Expanded(child: mapWidget),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (viewport == ViewportClass.tablet) {
      return Scaffold(
        key: const Key('kec_tablet_layout'),
        backgroundColor: ConceptBColors.ivoryBg,
        body: SafeArea(
          child: Column(
            children: [
              _ExplorerHeaderBar(
                isDesktop: false,
                subtitle: _activeSubtitle(),
                visibleCount: filtered.length,
                onBack: _handleBack,
                onFitAll: _fitVisibleMarkers,
              ),
              Expanded(
                child: Row(
                  children: [
                    SizedBox(width: 332, child: listWidget),
                    const VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: ConceptBColors.hairlineRule,
                    ),
                    Expanded(child: mapWidget),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Mobile (< 600 px): switcher Daftar | Peta yang lega & bebas overflow
    return Scaffold(
      key: const Key('kec_mobile_layout'),
      backgroundColor: ConceptBColors.ivoryBg,
      body: SafeArea(
        child: Column(
          children: [
            _MobileExplorerHeader(
              subtitle: _activeSubtitle(),
              listCount: filtered.length,
              mapCount: KecamatanClustering.validMarkersOnly(filtered).length,
              selectedViewIndex: _mobileViewIndex,
              onBack: _handleBack,
              onChangeView: (idx) {
                setState(() => _mobileViewIndex = idx);
                if (idx == 0 && selected != null) {
                  _scrollListToKecamatan(selected);
                } else if (idx == 1) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    if (selected != null && selected.memilikiKoordinatValid) {
                      _safeMoveCamera(
                        LatLng(selected.lat!, selected.lon!),
                        _currentZoom < 11.5 ? 12.0 : _currentZoom,
                      );
                    } else {
                      _fitVisibleMarkers();
                    }
                  });
                }
              },
            ),
            Expanded(child: _mobileViewIndex == 0 ? listWidget : mapWidget),
          ],
        ),
      ),
    );
  }
}

class _ExplorerHeaderBar extends StatelessWidget {
  final bool isDesktop;
  final String subtitle;
  final int visibleCount;
  final VoidCallback onBack;
  final VoidCallback onFitAll;

  const _ExplorerHeaderBar({
    required this.isDesktop,
    required this.subtitle,
    required this.visibleCount,
    required this.onBack,
    required this.onFitAll,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ConceptBColors.warmWhite,
        border: Border(
          top: BorderSide(color: ConceptBColors.emasSongket, width: 2.5),
          bottom: BorderSide(color: ConceptBColors.hairlineRule),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 24 : 16,
        vertical: isDesktop ? 13 : 10,
      ),
      child: Row(
        children: [
          OutlinedButton.icon(
            key: const Key('kec_back_btn'),
            onPressed: onBack,
            style: OutlinedButton.styleFrom(
              foregroundColor: ConceptBColors.hijauTua,
              side: const BorderSide(color: ConceptBColors.hairlineRule),
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 14 : 10,
                vertical: 9,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 17),
            label: Text(
              isDesktop ? 'Kembali' : 'Kembali',
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Kecamatan Explorer · Provinsi Riau',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.editorialTitle(
                    fontSize: isDesktop ? 21 : 18,
                    height: 1.12,
                    color: ConceptBColors.hijauTua,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 12,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: ConceptBColors.hijauTint,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: ConceptBColors.hijauTua.withValues(alpha: 0.2),
              ),
            ),
            child: Text(
              '$visibleCount Tampil',
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ConceptBColors.hijauTua,
              ),
            ),
          ),
          if (isDesktop) ...[
            const SizedBox(width: 10),
            FilledButton.icon(
              onPressed: onFitAll,
              style: FilledButton.styleFrom(
                backgroundColor: ConceptBColors.hijauTua,
                foregroundColor: ConceptBColors.warmWhite,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.fit_screen_rounded, size: 17),
              label: const Text(
                'Sesuaikan Peta',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MobileExplorerHeader extends StatelessWidget {
  final String subtitle;
  final int listCount;
  final int mapCount;
  final int selectedViewIndex;
  final VoidCallback onBack;
  final ValueChanged<int> onChangeView;

  const _MobileExplorerHeader({
    required this.subtitle,
    required this.listCount,
    required this.mapCount,
    required this.selectedViewIndex,
    required this.onBack,
    required this.onChangeView,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ConceptBColors.hijauTua,
        border: Border(
          bottom: BorderSide(color: ConceptBColors.emasSongket, width: 2.5),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('kec_back_btn'),
                tooltip: 'Kembali',
                onPressed: onBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: ConceptBColors.warmWhite,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kecamatan Explorer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.editorialTitle(
                        fontSize: 20,
                        height: 1.15,
                        color: ConceptBColors.warmWhite,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 11.5,
                        color: Color(0xFFD5E4DD),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFF103A2D),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MobileSwitchPill(
                    pillKey: const Key('kec_mobile_tab_list'),
                    icon: Icons.list_alt_rounded,
                    label: 'Daftar ($listCount)',
                    selected: selectedViewIndex == 0,
                    onTap: () => onChangeView(0),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _MobileSwitchPill(
                    pillKey: const Key('kec_mobile_tab_map'),
                    icon: Icons.map_outlined,
                    label: 'Peta ($mapCount)',
                    selected: selectedViewIndex == 1,
                    onTap: () => onChangeView(1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileSwitchPill extends StatelessWidget {
  final Key pillKey;
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MobileSwitchPill({
    required this.pillKey,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ConceptBColors.warmWhite : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        key: pillKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? ConceptBColors.hijauTua
                    : const Color(0xFFCFE0D8),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: const ['Roboto'],
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? ConceptBColors.hijauTua
                        : ConceptBColors.warmWhite,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
