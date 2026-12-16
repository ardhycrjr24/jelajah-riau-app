// lib/widgets/kecamatan/kecamatan_map_panel.dart
// Panel peta interaktif OpenStreetMap untuk Kecamatan Explorer:
// - Marker seluruh kecamatan berkoordinat valid dengan pembedaan visual tegas
//   antara Kantor Camat resmi BIG RBI 1:25.000 vs Titik Wilayah Poligon BIG 1:10.000.
// - Spatial clustering adaptif zoom (pure Dart) agar 172 marker tetap bersih & responsif.
// - Sinkronisasi dua arah: tap marker → aktifkan item di daftar & tampilkan kartu detail;
//   tap cluster → perbesar kamera ke batas cluster.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/kecamatan.dart';
import '../../theme/app_theme.dart';
import '../../utils/kecamatan_clustering.dart';

/// Panel peta interaktif OpenStreetMap untuk menampilkan marker & klaster kecamatan.
class KecamatanMapPanel extends StatelessWidget {
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String osmUserAgentPackageName = 'id.ac.jelajahriau.jelajah_riau';

  final MapController mapController;
  final List<Kecamatan> visibleKecamatan;
  final Kecamatan? selectedKecamatan;
  final double currentZoom;
  final bool isCompact;
  final TileProvider? tileProvider;
  final ValueChanged<double> onZoomChanged;
  final ValueChanged<Kecamatan> onSelectKecamatan;
  final ValueChanged<KecamatanMapCluster> onSelectCluster;
  final VoidCallback onClearSelection;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFitAll;
  final VoidCallback? onShowInList;
  final ValueChanged<Kecamatan>? onOpenDetail;

  const KecamatanMapPanel({
    super.key,
    required this.mapController,
    required this.visibleKecamatan,
    required this.selectedKecamatan,
    required this.currentZoom,
    required this.isCompact,
    required this.onZoomChanged,
    required this.onSelectKecamatan,
    required this.onSelectCluster,
    required this.onClearSelection,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onFitAll,
    this.tileProvider,
    this.onShowInList,
    this.onOpenDetail,
  });

  Future<void> _bukaGoogleMaps(BuildContext context, Kecamatan kec) async {
    if (!kec.memilikiKoordinatValid) return;
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query='
      '${kec.lat!.toStringAsFixed(5)},${kec.lon!.toStringAsFixed(5)}',
    );
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka Google Maps di perangkat ini.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka tautan peta eksternal.'),
          ),
        );
      }
    }
  }

  Future<void> _bukaAtribusiOsm() async {
    final uri = Uri.parse('https://www.openstreetmap.org/copyright');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Abaikan bila launcher eksternal tidak tersedia di lingkungan test.
    }
  }

  @override
  Widget build(BuildContext context) {
    final validItems = KecamatanClustering.validMarkersOnly(visibleKecamatan);
    final kantorCount = validItems
        .where((item) => item.isKantorCamatResmi)
        .length;
    final poligonCount = validItems
        .where(
          (item) =>
              item.statusVerifikasi ==
              StatusVerifikasiKoordinat.titikWilayahPoligonBig,
        )
        .length;

    final clusters = KecamatanClustering.buildClusters(
      items: validItems,
      zoom: currentZoom,
      selectedKecamatanId: selectedKecamatan?.id,
    );

    final initialCenter = selectedKecamatan?.memilikiKoordinatValid == true
        ? LatLng(selectedKecamatan!.lat!, selectedKecamatan!.lon!)
        : KecamatanClustering.riauDefaultCenter;
    final initialZoom = selectedKecamatan?.memilikiKoordinatValid == true
        ? (currentZoom < 11.5 ? 12.0 : currentZoom)
        : currentZoom;

    return Stack(
      key: const Key('kecamatan_map_panel'),
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: initialZoom,
            minZoom: 6.2,
            maxZoom: 17.0,
            onPositionChanged: (camera, _) {
              final z = camera.zoom;
              if ((z - currentZoom).abs() >= 0.25) {
                onZoomChanged(z);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: osmTileUrl,
              userAgentPackageName: osmUserAgentPackageName,
              tileProvider: tileProvider,
              maxZoom: 18,
            ),
            MarkerLayer(
              markers: clusters.map((cluster) {
                if (cluster.isCluster) {
                  return Marker(
                    point: cluster.center,
                    width: 48,
                    height: 48,
                    child: _ClusterMarkerBadge(
                      key: Key('kec_cluster_${cluster.clusterId}'),
                      count: cluster.count,
                      onTap: () => onSelectCluster(cluster),
                    ),
                  );
                }
                final kec = cluster.primary;
                final isSelected = selectedKecamatan?.id == kec.id;
                return Marker(
                  point: cluster.center,
                  width: isSelected ? 46 : 34,
                  height: isSelected ? 46 : 34,
                  alignment: Alignment.center,
                  child: _KecamatanPinMarker(
                    key: Key('kec_marker_${kec.id}'),
                    kecamatan: kec,
                    selected: isSelected,
                    onTap: () => onSelectKecamatan(kec),
                  ),
                );
              }).toList(growable: false),
            ),
          ],
        ),

        // Legenda status koordinat (pojok kiri atas)
        Positioned(
          top: 14,
          left: 14,
          right: 68,
          child: Align(
            alignment: Alignment.topLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: ConceptBColors.warmWhite.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ConceptBColors.hairlineRule),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x18172722),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _LegendDot(
                    color: ConceptBColors.hijauTua,
                    label: 'Kantor Camat BIG ($kantorCount)',
                  ),
                  if (poligonCount > 0)
                    _LegendDot(
                      color: const Color(0xFFB27B1D),
                      label: 'Titik Poligon BIG ($poligonCount)',
                      isDiamond: true,
                    ),
                ],
              ),
            ),
          ),
        ),

        // Kontrol Zoom & Fit All (pojok kanan atas)
        Positioned(
          top: 14,
          right: 14,
          child: Column(
            children: [
              _MapToolButton(
                buttonKey: const Key('kec_map_zoom_in'),
                tooltip: 'Perbesar peta',
                icon: Icons.add_rounded,
                onPressed: onZoomIn,
              ),
              const SizedBox(height: 6),
              _MapToolButton(
                buttonKey: const Key('kec_map_zoom_out'),
                tooltip: 'Perkecil peta',
                icon: Icons.remove_rounded,
                onPressed: onZoomOut,
              ),
              const SizedBox(height: 6),
              _MapToolButton(
                buttonKey: const Key('kec_map_fit_all'),
                tooltip: 'Sesuaikan seluruh marker terlihat',
                icon: Icons.fit_screen_rounded,
                onPressed: onFitAll,
              ),
            ],
          ),
        ),

        // Atribusi OSM + BIG wajib & kartu detail kecamatan terpilih dalam satu kolom bawah
        // agar lencana atribusi selalu memiliki jarak aman (8 px) dan tidak pernah menumpuk kartu.
        Positioned(
          left: 14,
          right: 14,
          bottom: 14,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: _bukaAtribusiOsm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ConceptBColors.warmWhite.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: ConceptBColors.hairlineRule.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                    child: const Text(
                      '© OpenStreetMap contributors · Geodata: BIG RI',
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
              if (selectedKecamatan != null) ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isCompact ? double.infinity : 540,
                  ),
                  child: _SelectedKecamatanCard(
                    kecamatan: selectedKecamatan!,
                    isCompact: isCompact,
                    onClose: onClearSelection,
                    onOpenGoogleMaps: () =>
                        _bukaGoogleMaps(context, selectedKecamatan!),
                    onShowInList: onShowInList,
                    onOpenDetail: onOpenDetail == null
                        ? null
                        : () => onOpenDetail!(selectedKecamatan!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ClusterMarkerBadge extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _ClusterMarkerBadge({
    super.key,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Tooltip(
          message: '$count kecamatan (ketuk untuk perbesar)',
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ConceptBColors.hijauTua,
              border: Border.all(
                color: ConceptBColors.emasSongket,
                width: 2.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x38172722),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              '$count',
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: ConceptBColors.warmWhite,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KecamatanPinMarker extends StatelessWidget {
  final Kecamatan kecamatan;
  final bool selected;
  final VoidCallback onTap;

  const _KecamatanPinMarker({
    super.key,
    required this.kecamatan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isKantor = kecamatan.isKantorCamatResmi;
    final fillColor = selected
        ? ConceptBColors.maroonMelayu
        : (isKantor ? ConceptBColors.hijauTua : const Color(0xFFB27B1D));
    final borderColor = selected
        ? ConceptBColors.emasSongket
        : ConceptBColors.warmWhite;
    final size = selected ? 38.0 : 28.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Semantics(
        button: true,
        selected: selected,
        label:
            'Marker Kecamatan ${kecamatan.nama}, ${kecamatan.namaKabKota} (${kecamatan.labelStatusSingkat})',
        child: GestureDetector(
          onTap: onTap,
          child: Tooltip(
            message:
                '${kecamatan.nama} (${kecamatan.kodeWilayah}) · ${kecamatan.labelStatusSingkat}',
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: isKantor ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: isKantor ? null : BorderRadius.circular(8),
                  color: fillColor,
                  border: Border.all(
                    color: borderColor,
                    width: selected ? 2.6 : 1.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: selected
                          ? const Color(0x558B2028)
                          : const Color(0x30172722),
                      blurRadius: selected ? 10 : 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  isKantor
                      ? Icons.location_city_rounded
                      : Icons.crop_free_rounded,
                  size: selected ? 18 : 13,
                  color: ConceptBColors.warmWhite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedKecamatanCard extends StatelessWidget {
  final Kecamatan kecamatan;
  final bool isCompact;
  final VoidCallback onClose;
  final VoidCallback onOpenGoogleMaps;
  final VoidCallback? onShowInList;
  final VoidCallback? onOpenDetail;

  const _SelectedKecamatanCard({
    required this.kecamatan,
    required this.isCompact,
    required this.onClose,
    required this.onOpenGoogleMaps,
    this.onShowInList,
    this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final isKantor = kecamatan.isKantorCamatResmi;
    final badgeBg = isKantor
        ? ConceptBColors.hijauTint
        : const Color(0xFFFAF0DC);
    final badgeBorder = isKantor
        ? ConceptBColors.hijauTua.withValues(alpha: 0.25)
        : const Color(0xFFB27B1D).withValues(alpha: 0.35);
    final badgeFg = isKantor
        ? ConceptBColors.hijauTua
        : const Color(0xFF83550B);

    return Container(
      key: const Key('kec_selected_info_card'),
      padding: EdgeInsets.all(isCompact ? 14 : 18),
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ConceptBColors.hairlineRule),
        boxShadow: const [
          BoxShadow(
            color: Color(0x28172722),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: ConceptBColors.maroonTint,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            kecamatan.kodeWilayah,
                            style: const TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: ConceptBColors.maroonMelayu,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: badgeBorder),
                          ),
                          child: Text(
                            kecamatan.labelStatusSingkat,
                            style: TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: const ['Roboto'],
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: badgeFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Kecamatan ${kecamatan.nama}',
                      style: AppTheme.editorialTitle(
                        fontSize: isCompact ? 19 : 21,
                        height: 1.15,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${kecamatan.namaKabKota} (${kecamatan.kodeKabKota})'
                      '${kecamatan.luasKm2 != null ? ' · ${kecamatan.luasKm2!.toStringAsFixed(1)} km²' : ''}',
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ConceptBColors.hijauTua,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('kec_selected_close_btn'),
                tooltip: 'Tutup info kecamatan',
                onPressed: onClose,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: ConceptBColors.mutedBrownInkAA,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            kecamatan.keteranganAkurasi,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11.8,
              height: 1.45,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: ConceptBColors.ivoryBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.my_location_rounded,
                      size: 13,
                      color: ConceptBColors.hijauTua,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      kecamatan.labelKoordinat,
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                  ],
                ),
              ),
              if (kecamatan.memilikiKoordinatValid)
                OutlinedButton.icon(
                  onPressed: onOpenGoogleMaps,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ConceptBColors.hijauTua,
                    side: const BorderSide(color: ConceptBColors.hijauTua),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.directions_outlined, size: 14),
                  label: const Text(
                    'Google Maps',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
              if (onOpenDetail != null)
                FilledButton.icon(
                  key: const Key('kec_selected_detail_btn'),
                  onPressed: onOpenDetail,
                  style: FilledButton.styleFrom(
                    backgroundColor: ConceptBColors.hijauTua,
                    foregroundColor: ConceptBColors.warmWhite,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 13.5),
                  label: const Text(
                    'Lihat Detail',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ),
              if (onShowInList != null)
                TextButton.icon(
                  onPressed: onShowInList,
                  style: TextButton.styleFrom(
                    foregroundColor: ConceptBColors.maroonMelayu,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.list_alt_rounded, size: 15),
                  label: const Text(
                    'Lihat di Daftar',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDiamond;

  const _LegendDot({
    required this.color,
    required this.label,
    this.isDiamond = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: isDiamond ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: isDiamond ? BorderRadius.circular(2.5) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: ConceptBColors.cokelatArang,
          ),
        ),
      ],
    );
  }
}

class _MapToolButton extends StatelessWidget {
  final Key buttonKey;
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  const _MapToolButton({
    required this.buttonKey,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ConceptBColors.warmWhite,
      elevation: 2,
      shadowColor: const Color(0x22172722),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: ConceptBColors.hairlineRule),
      ),
      child: IconButton(
        key: buttonKey,
        tooltip: tooltip,
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 19, color: ConceptBColors.hijauTua),
      ),
    );
  }
}
