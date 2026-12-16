// lib/widgets/lokasi_peta_card.dart
// Kartu peta interaktif OpenStreetMap (flutter_map + latlong2) untuk DetailScreen
// Jelajah Riau V4 Concept B — Modern Cultural Atlas.
//
// Menggunakan koordinat dataset resmi (`KabKota.lat` & `KabKota.lon`) tanpa izin GPS,
// tanpa Google Maps SDK/API key, serta menampilkan atribusi OpenStreetMap sesuai
// kebijakan penggunaan tile resmi (OSM Tile Usage Policy).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/kab_kota.dart';
import '../theme/app_theme.dart';
import 'atlas_buttons.dart';

/// Kartu peta interaktif untuk menampilkan posisi geografis satu [KabKota]
/// berdasarkan koordinat lokal (`lat`, `lon`).
class LokasiPetaCard extends StatefulWidget {
  /// URL template resmi server tile standar OpenStreetMap.
  static const String osmTileUrlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Identitas aplikasi untuk header `User-Agent` sesuai OSM Tile Usage Policy.
  static const String osmUserAgentPackageName =
      'id.ac.jelajahriau.jelajah_riau';

  /// Tautan resmi lisensi & atribusi OpenStreetMap.
  static final Uri osmCopyrightUri = Uri.https(
    'www.openstreetmap.org',
    '/copyright',
  );

  /// Batas ukuran cache tile OpenStreetMap di penyimpanan lokal native (100 MB).
  static const int defaultMaxCacheSizeBytes = 100 * 1024 * 1024;

  /// Identitas User-Agent standar untuk platform native sesuai OSM Tile Usage Policy.
  static const String osmUserAgentHeader =
      'JelajahRiau/1.0 ($osmUserAgentPackageName)';

  /// Tingkat zoom awal, minimum, dan maksimum peta.
  static const double defaultZoom = 11.0;
  static const double minZoom = 4.0;
  static const double maxZoom = 18.0;

  final KabKota kabKota;
  final VoidCallback onOpenGoogleMaps;
  final VoidCallback? onOpenOsmAttribution;

  /// Opsional: injeksi [TileProvider] agar pengujian widget berjalan offline,
  /// deterministik, dan bebas ketergantungan server tile live.
  final TileProvider? tileProvider;

  /// Opsional: injeksi [MapCachingProvider] khusus (mis. untuk pengujian cache).
  final MapCachingProvider? cachingProvider;

  /// Opsional: injeksi [MapController] untuk inspeksi kamera/zoom pada pengujian.
  final MapController? mapController;

  /// Opsional: tinggi kanvas peta eksplisit (mis. lebih luas di Desktop/Tablet).
  final double? mapHeight;

  const LokasiPetaCard({
    super.key,
    required this.kabKota,
    required this.onOpenGoogleMaps,
    this.onOpenOsmAttribution,
    this.tileProvider,
    this.cachingProvider,
    this.mapController,
    this.mapHeight,
  });

  /// Menentukan provider cache tile default sesuai lingkungan eksekusi:
  /// - Runtime produksi (Android/iOS/Desktop/Web): memakai [BuiltInMapCachingProvider]
  ///   yang menghormati header HTTP `Cache-Control` / `Expires` dari server OSM
  ///   (pada Web otomatis mendelegasikan ke cache HTTP bawaan browser).
  /// - Pengujian widget headless (`TestWidgetsFlutterBinding`): memakai
  ///   [DisabledMapCachingProvider] agar tidak membuka channel `path_provider`
  ///   atau isolate background yang menggantung di Dart VM test.
  static MapCachingProvider resolveDefaultCachingProvider({
    bool? isWidgetTestOverride,
    String? cacheDirectory,
  }) {
    final runningInTest = isWidgetTestOverride ??
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (runningInTest) {
      return const DisabledMapCachingProvider();
    }
    return BuiltInMapCachingProvider.getOrCreateInstance(
      cacheDirectory: cacheDirectory,
      maxCacheSize: defaultMaxCacheSizeBytes,
    );
  }

  /// Menyusun [NetworkTileProvider] standar dengan kepatuhan OSM Tile Usage Policy:
  /// - Menghormati HTTP cache headers (via [BuiltInMapCachingProvider] di native
  ///   dan cache HTTP browser di Web).
  /// - Menyertakan header `User-Agent` hanya pada platform non-Web (browser Web
  ///   otomatis mengirim `User-Agent` + `Referer` tanpa memicu CORS preflight).
  static NetworkTileProvider buildDefaultTileProvider({
    http.Client? httpClient,
    MapCachingProvider? cachingProvider,
    bool? isWebOverride,
    bool? isWidgetTestOverride,
    String? cacheDirectory,
  }) {
    final isWeb = isWebOverride ?? kIsWeb;
    final resolvedCaching = cachingProvider ??
        resolveDefaultCachingProvider(
          isWidgetTestOverride: isWidgetTestOverride,
          cacheDirectory: cacheDirectory,
        );
    return NetworkTileProvider(
      httpClient: httpClient,
      cachingProvider: resolvedCaching,
      headers: isWeb
          ? null
          : <String, String>{
              'User-Agent': osmUserAgentHeader,
            },
    );
  }

  /// Menyusun URI pencarian Google Maps berbasis koordinat [KabKota]
  /// tanpa memerlukan Google Maps SDK maupun API key.
  static Uri buildGoogleMapsUri(KabKota kabKota) {
    final latStr = kabKota.lat.toStringAsFixed(4);
    final lonStr = kabKota.lon.toStringAsFixed(4);
    return Uri.https(
      'www.google.com',
      '/maps/search/',
      <String, String>{
        'api': '1',
        'query': '$latStr,$lonStr',
      },
    );
  }

  @override
  State<LokasiPetaCard> createState() => _LokasiPetaCardState();
}

class _LokasiPetaCardState extends State<LokasiPetaCard> {
  MapController? _ownedMapController;
  http.Client? _ownedHttpClient;
  TileProvider? _ownedTileProvider;

  bool _hasLoadedAnyTile = false;
  bool _hasTileError = false;
  bool _postFrameScheduled = false;
  int _reloadRevision = 0;
  double _currentZoom = LokasiPetaCard.defaultZoom;

  MapController get _controller =>
      widget.mapController ?? (_ownedMapController ??= MapController());

  TileProvider get _effectiveTileProvider {
    final injected = widget.tileProvider;
    if (injected != null) return injected;
    return _ownedTileProvider ??= _createDefaultTileProvider();
  }

  TileProvider _createDefaultTileProvider() {
    _ownedHttpClient?.close();
    _ownedHttpClient = http.Client();
    return LokasiPetaCard.buildDefaultTileProvider(
      httpClient: _ownedHttpClient,
      cachingProvider: widget.cachingProvider,
    );
  }

  LatLng get _targetLatLng => LatLng(widget.kabKota.lat, widget.kabKota.lon);

  @override
  void initState() {
    super.initState();
    if (widget.mapController == null) {
      _ownedMapController = MapController();
    }
    if (widget.tileProvider == null) {
      _ownedTileProvider = _createDefaultTileProvider();
    }
  }

  @override
  void didUpdateWidget(covariant LokasiPetaCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tileProvider != widget.tileProvider) {
      if (widget.tileProvider == null && _ownedTileProvider == null) {
        _ownedTileProvider = _createDefaultTileProvider();
      }
      _hasLoadedAnyTile = false;
      _hasTileError = false;
      _reloadRevision++;
    }

    final koordinatBerubah =
        oldWidget.kabKota.id != widget.kabKota.id ||
        oldWidget.kabKota.lat != widget.kabKota.lat ||
        oldWidget.kabKota.lon != widget.kabKota.lon;

    if (koordinatBerubah) {
      _hasLoadedAnyTile = false;
      _hasTileError = false;
      _currentZoom = LokasiPetaCard.defaultZoom;
      _reloadRevision++;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _controller.move(_targetLatLng, LokasiPetaCard.defaultZoom);
        } catch (_) {
          // Abaikan jika MapController belum siap; initialCenter sudah memakai koordinat baru.
        }
      });
    }
  }

  @override
  void dispose() {
    _ownedTileProvider?.dispose();
    _ownedHttpClient?.close();
    _ownedMapController?.dispose();
    super.dispose();
  }

  void _scheduleStateUpdate(VoidCallback updater) {
    updater();
    if (_postFrameScheduled) return;
    _postFrameScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _postFrameScheduled = false;
      if (mounted) {
        setState(() {});
      }
    });
  }

  void _handleTileBuild(TileImage tileImage) {
    if (tileImage.loadFinishedAt != null && !tileImage.loadError) {
      if (!_hasLoadedAnyTile || _hasTileError) {
        _scheduleStateUpdate(() {
          _hasLoadedAnyTile = true;
          _hasTileError = false;
        });
      }
    }
  }

  void _handleTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (!_hasLoadedAnyTile && !_hasTileError) {
      _scheduleStateUpdate(() {
        _hasTileError = true;
      });
    }
  }

  void _muatUlangPeta() {
    setState(() {
      _hasLoadedAnyTile = false;
      _hasTileError = false;
      _reloadRevision++;
      if (widget.tileProvider == null) {
        _ownedTileProvider?.dispose();
        _ownedTileProvider = _createDefaultTileProvider();
      }
    });
  }

  void _ubahZoom(double delta) {
    try {
      final camera = _controller.camera;
      final nextZoom = (camera.zoom + delta).clamp(
        LokasiPetaCard.minZoom,
        LokasiPetaCard.maxZoom,
      );
      _controller.move(camera.center, nextZoom);
      setState(() {
        _currentZoom = nextZoom;
      });
    } catch (_) {
      final nextZoom = (_currentZoom + delta).clamp(
        LokasiPetaCard.minZoom,
        LokasiPetaCard.maxZoom,
      );
      setState(() {
        _currentZoom = nextZoom;
      });
    }
  }

  void _pusatkanUlang() {
    try {
      _controller.move(_targetLatLng, LokasiPetaCard.defaultZoom);
    } catch (_) {
      // Aman jika dipanggil sebelum peta selesai layout.
    }
    setState(() {
      _currentZoom = LokasiPetaCard.defaultZoom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final kabKota = widget.kabKota;
    final latText = kabKota.lat.toStringAsFixed(4);
    final lonText = kabKota.lon.toStringAsFixed(4);
    final sedangMemuat = !_hasLoadedAnyTile && !_hasTileError;
    final tampilkanError = !_hasLoadedAnyTile && _hasTileError;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final mapHeight = widget.mapHeight ?? (viewportHeight < 700 ? 186.0 : 228.0);

    return Container(
      key: const Key('lokasi_peta_card'),
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header informasi peta: label, nama kabupaten/kota, & koordinat 4 desimal
          const Text(
            'PETA LOKASI · OPENSTREETMAP',
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: ConceptBColors.hijauTua,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Lokasi ${kabKota.namaLengkap}',
            key: const Key('peta_nama_wilayah'),
            style: AppTheme.editorialTitle(
              fontSize: 19,
              height: 1.2,
              color: ConceptBColors.cokelatArang,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _KoordinatBadge(
                badgeKey: const Key('peta_lat_text'),
                label: 'Lat $latText',
              ),
              _KoordinatBadge(
                badgeKey: const Key('peta_lon_text'),
                label: 'Lon $lonText',
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Kanvas peta interaktif OpenStreetMap
          ClipRRect(
            borderRadius: BorderRadius.circular(
              ConceptBMetrics.controlRadius - 2,
            ),
            child: Container(
              height: mapHeight,
              decoration: BoxDecoration(
                color: ConceptBColors.hijauTint,
                border: Border.all(color: ConceptBColors.hairlineRule),
                borderRadius: BorderRadius.circular(
                  ConceptBMetrics.controlRadius - 2,
                ),
              ),
              child: Stack(
                children: [
                  FlutterMap(
                    key: ValueKey<String>(
                      'flutter_map_${kabKota.id}_$_reloadRevision',
                    ),
                    mapController: _controller,
                    options: MapOptions(
                      initialCenter: _targetLatLng,
                      initialZoom: LokasiPetaCard.defaultZoom,
                      minZoom: LokasiPetaCard.minZoom,
                      maxZoom: LokasiPetaCard.maxZoom,
                      backgroundColor: ConceptBColors.hijauTint,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                      onPositionChanged: (camera, _) {
                        _currentZoom = camera.zoom;
                      },
                    ),
                    children: [
                      TileLayer(
                        key: ValueKey<String>(
                          'osm_tiles_${kabKota.id}_$_reloadRevision',
                        ),
                        urlTemplate: LokasiPetaCard.osmTileUrlTemplate,
                        userAgentPackageName:
                            LokasiPetaCard.osmUserAgentPackageName,
                        tileProvider: _effectiveTileProvider,
                        evictErrorTileStrategy:
                            EvictErrorTileStrategy.notVisibleRespectMargin,
                        errorTileCallback: _handleTileError,
                        tileBuilder: (context, tileWidget, tile) {
                          _handleTileBuild(tile);
                          return tileWidget;
                        },
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            key: const Key('peta_lokasi_marker'),
                            point: _targetLatLng,
                            width: 44,
                            height: 44,
                            alignment: Alignment.topCenter,
                            child: const _AtlasMapPin(),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Kontrol zoom in, zoom out, dan pusatkan ulang di pojok kanan atas
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MapControlButton(
                          buttonKey: const Key('peta_zoom_in_btn'),
                          icon: Icons.add_rounded,
                          tooltip: 'Perbesar peta',
                          onPressed: _currentZoom >= LokasiPetaCard.maxZoom
                              ? null
                              : () => _ubahZoom(1.0),
                        ),
                        const SizedBox(height: 6),
                        _MapControlButton(
                          buttonKey: const Key('peta_zoom_out_btn'),
                          icon: Icons.remove_rounded,
                          tooltip: 'Perkecil peta',
                          onPressed: _currentZoom <= LokasiPetaCard.minZoom
                              ? null
                              : () => _ubahZoom(-1.0),
                        ),
                        const SizedBox(height: 6),
                        _MapControlButton(
                          buttonKey: const Key('peta_recenter_btn'),
                          icon: Icons.center_focus_strong_rounded,
                          tooltip: 'Pusatkan ulang peta',
                          onPressed: _pusatkanUlang,
                        ),
                      ],
                    ),
                  ),

                  // Indikator loading ketika tile awal sedang dimuat
                  if (sedangMemuat)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        key: const Key('peta_loading_indicator'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: ConceptBColors.warmWhite.withValues(
                            alpha: 0.94,
                          ),
                          borderRadius: BorderRadius.circular(
                            ConceptBMetrics.controlInnerRadius,
                          ),
                          border: Border.all(
                            color: ConceptBColors.hairlineRule,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 13,
                              height: 13,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ConceptBColors.hijauTua,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Memuat peta...',
                              style: TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontFamilyFallback: ['Roboto'],
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: ConceptBColors.hijauTua,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Tampilan error informatif tanpa crash bila tile gagal dimuat
                  if (tampilkanError)
                    Positioned.fill(
                      child: Container(
                        key: const Key('peta_error_banner'),
                        color: ConceptBColors.ivoryBg.withValues(alpha: 0.92),
                        padding: const EdgeInsets.fromLTRB(14, 10, 52, 34),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: SizedBox(
                                  width: constraints.maxWidth.clamp(
                                    160.0,
                                    320.0,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.map_outlined,
                                        size: 24,
                                        color: ConceptBColors.maroonMelayu,
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Peta gagal dimuat',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: AppTheme.uiFontFamily,
                                          fontFamilyFallback: ['Roboto'],
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: ConceptBColors.cokelatArang,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Periksa koneksi internet Anda lalu coba muat ulang tile peta.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: AppTheme.uiFontFamily,
                                          fontFamilyFallback: ['Roboto'],
                                          fontSize: 11.5,
                                          height: 1.32,
                                          color: ConceptBColors.mutedBrownInkAA,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      OutlinedButton.icon(
                                        key: const Key('peta_retry_btn'),
                                        onPressed: _muatUlangPeta,
                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                          size: 16,
                                        ),
                                        label: const Text('Muat ulang peta'),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(48, 38),
                                          backgroundColor:
                                              ConceptBColors.warmWhite,
                                          foregroundColor:
                                              ConceptBColors.hijauTua,
                                          side: const BorderSide(
                                            color: ConceptBColors.hijauTua,
                                            width: 1.2,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              ConceptBMetrics
                                                  .controlInnerRadius,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          textStyle: const TextStyle(
                                            fontFamily: AppTheme.uiFontFamily,
                                            fontFamilyFallback: ['Roboto'],
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                  // Atribusi wajib OpenStreetMap selalu terlihat jelas di sudut bawah peta
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Material(
                      color: ConceptBColors.warmWhite.withValues(alpha: 0.92),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          ConceptBMetrics.controlInnerRadius,
                        ),
                        side: const BorderSide(
                          color: ConceptBColors.hairlineRule,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const Key('peta_osm_attribution'),
                        onTap: widget.onOpenOsmAttribution,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Text(
                            '© OpenStreetMap contributors',
                            style: TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: ConceptBColors.cokelatArang,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Tombol eksternal membuka koordinat yang sama di Google Maps via url_launcher
          AtlasSecondaryButton(
            key: const Key('detail_google_maps_btn'),
            label: 'Buka di Google Maps',
            leadingIcon: Icons.directions_outlined,
            onPressed: widget.onOpenGoogleMaps,
          ),
        ],
      ),
    );
  }
}

/// Pin marker khas Concept B (Marun Melayu `#8B2028` dengan sorotan Emas Songket).
class _AtlasMapPin extends StatelessWidget {
  const _AtlasMapPin();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Icon(
          Icons.location_on_rounded,
          size: 40,
          color: ConceptBColors.maroonMelayu,
          shadows: [
            Shadow(
              color: Color(0x55332A25),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        Positioned(
          top: 9,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: ConceptBColors.emasSongket,
              shape: BoxShape.circle,
              border: Border.all(
                color: ConceptBColors.warmWhite,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Lencana koordinat kompak (Lat / Lon, maksimal 4 angka desimal).
class _KoordinatBadge extends StatelessWidget {
  final Key badgeKey;
  final String label;

  const _KoordinatBadge({
    required this.badgeKey,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: ConceptBColors.ivoryBg,
        borderRadius: BorderRadius.circular(ConceptBMetrics.controlInnerRadius),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      child: Text(
        label,
        key: badgeKey,
        style: const TextStyle(
          fontFamily: AppTheme.uiFontFamily,
          fontFamilyFallback: ['Roboto'],
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: ConceptBColors.cokelatArang,
        ),
      ),
    );
  }
}

/// Tombol kontrol kecil di atas kanvas peta (zoom in / zoom out / pusatkan ulang).
class _MapControlButton extends StatelessWidget {
  final Key buttonKey;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _MapControlButton({
    required this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ConceptBColors.warmWhite.withValues(alpha: 0.94),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ConceptBMetrics.controlInnerRadius),
        side: const BorderSide(color: ConceptBColors.hairlineRule),
      ),
      elevation: 1,
      shadowColor: ConceptBColors.cokelatArang.withValues(alpha: 0.14),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 38,
        height: 38,
        child: IconButton(
          key: buttonKey,
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          onPressed: onPressed,
          icon: Icon(
            icon,
            size: 19,
            color: onPressed == null
                ? ConceptBColors.disabledIcon
                : ConceptBColors.hijauTua,
          ),
        ),
      ),
    );
  }
}
