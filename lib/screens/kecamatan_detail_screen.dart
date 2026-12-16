// lib/screens/kecamatan_detail_screen.dart
// Halaman detail satu kecamatan (hierarki Provinsi → Kabupaten/Kota → Kecamatan):
// breadcrumb navigasi, identitas administratif, status koordinat BIG, peta titik,
// provenance data, serta pintasan ke Kecamatan Explorer dengan fokus kecamatan.
//
// Catatan kejujuran data: aplikasi hanya membundel titik koordinat & atribut
// administratif. Poligon batas kecamatan BIG 1:10.000 tidak dibundel ke aplikasi,
// sehingga peta menampilkan titik lokasi, bukan poligon. Hal ini dinyatakan di UI.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/kab_kota_data.dart';
import '../models/kab_kota.dart';
import '../models/kecamatan.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../widgets/atlas_buttons.dart';
import '../widgets/lokasi_peta_card.dart';
import '../widgets/pucuk_rebung_divider.dart';
import 'detail_screen.dart';
import 'kecamatan_explorer_screen.dart';

class KecamatanDetailScreen extends StatelessWidget {
  final Kecamatan kecamatan;

  /// Opsional: injeksi TileProvider agar pengujian widget berjalan offline.
  final TileProvider? tileProvider;

  /// Opsional: peluncur URL untuk pengujian di Dart VM.
  final Future<bool> Function(Uri uri, LaunchMode mode)? urlLauncher;

  const KecamatanDetailScreen({
    super.key,
    required this.kecamatan,
    this.tileProvider,
    this.urlLauncher,
  });

  static Uri buildGoogleMapsUri(Kecamatan kecamatan) {
    return Uri.https('www.google.com', '/maps/search/', <String, String>{
      'api': '1',
      'query':
          '${kecamatan.lat!.toStringAsFixed(5)},${kecamatan.lon!.toStringAsFixed(5)}',
    });
  }

  Future<void> _bukaGoogleMaps(BuildContext context) async {
    if (!kecamatan.memilikiKoordinatValid) return;
    final uri = buildGoogleMapsUri(kecamatan);
    bool opened = false;
    try {
      final launcher = urlLauncher;
      opened = launcher != null
          ? await launcher(uri, LaunchMode.externalApplication)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka Google Maps di perangkat ini.'),
          ),
        );
    }
  }

  KabKota get _kabKota => daftarKabKota.firstWhere(
    (item) => item.id == kecamatan.kabKotaId,
    orElse: () => daftarKabKota.first,
  );

  void _bukaBeranda(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _bukaKabKota(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            DetailScreen(kabKota: _kabKota, mapTileProvider: tileProvider),
      ),
    );
  }

  void _bukaExplorer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KecamatanExplorerScreen(
          initialKabKotaId: kecamatan.kabKotaId,
          initialKecamatanId: kecamatan.id,
          tileProvider: tileProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.sizeOf(context).width;
    final maxWidth = ResponsiveLayout.contentMaxWidthFor(lebar);
    final hPad = ResponsiveLayout.horizontalPaddingFor(lebar);
    final isDesktop = lebar >= ResponsiveLayout.desktopBreakpoint;

    return Scaffold(
      key: const Key('kecamatan_detail_screen'),
      backgroundColor: ConceptBColors.ivoryBg,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              maxWidth: maxWidth,
              horizontalPadding: hPad,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Breadcrumb(
                          kecamatan: kecamatan,
                          kabKota: _kabKota,
                          onBeranda: () => _bukaBeranda(context),
                          onKabKota: () => _bukaKabKota(context),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'KECAMATAN · ${_kabKota.namaLengkap.toUpperCase()}',
                          style: AppTheme.overline(
                            color: ConceptBColors.hijauTua,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          kecamatan.nama,
                          key: const Key('kecamatan_detail_title'),
                          style: AppTheme.editorialTitle(
                            fontSize: isDesktop ? 42 : 32,
                            height: 1.08,
                            letterSpacing: -0.4,
                            color: ConceptBColors.cokelatArang,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Bagian dari ${kecamatan.namaKabKota}',
                          key: const Key('kecamatan_detail_parent'),
                          style: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 13.5,
                            height: 1.4,
                            color: ConceptBColors.mutedBrownInkAA,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _InfoGrid(kecamatan: kecamatan, isDesktop: isDesktop),
                        const SizedBox(height: 22),
                        _PetaKecamatan(
                          kecamatan: kecamatan,
                          tileProvider: tileProvider,
                          tinggi: isDesktop ? 320 : 240,
                        ),
                        const SizedBox(height: 14),
                        _ProvenanceCard(kecamatan: kecamatan),
                        const SizedBox(height: 20),
                        _AksiRow(
                          kecamatan: kecamatan,
                          namaKabKota: _kabKota.namaLengkap,
                          onExplorer: () => _bukaExplorer(context),
                          onGoogleMaps: kecamatan.memilikiKoordinatValid
                              ? () => _bukaGoogleMaps(context)
                              : null,
                          onKembali: () => Navigator.of(context).maybePop(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final double maxWidth;
  final double horizontalPadding;
  final VoidCallback onBack;

  const _TopBar({
    required this.maxWidth,
    required this.horizontalPadding,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ConceptBColors.ivoryBg,
        border: Border(bottom: BorderSide(color: ConceptBColors.hairlineRule)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              8,
              horizontalPadding,
              8,
            ),
            child: Row(
              children: [
                AtlasIconButton(
                  key: const Key('kecamatan_detail_top_back'),
                  tooltip: 'Kembali',
                  onPressed: onBack,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    size: 21,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
                const SizedBox(width: 10),
                const BintangSongketMark(size: 13),
                const SizedBox(width: 7),
                const Expanded(
                  child: Text(
                    'LEMBAR KECAMATAN · ATLAS RIAU',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: ['Roboto'],
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: ConceptBColors.hijauTua,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  final Kecamatan kecamatan;
  final KabKota kabKota;
  final VoidCallback onBeranda;
  final VoidCallback onKabKota;

  const _Breadcrumb({
    required this.kecamatan,
    required this.kabKota,
    required this.onBeranda,
    required this.onKabKota,
  });

  @override
  Widget build(BuildContext context) {
    const gaya = TextStyle(
      fontFamily: AppTheme.uiFontFamily,
      fontFamilyFallback: ['Roboto'],
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: ConceptBColors.mutedBrownInkAA,
    );

    return Wrap(
      key: const Key('kecamatan_detail_breadcrumb'),
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        InkWell(
          key: const Key('breadcrumb_beranda'),
          onTap: onBeranda,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text('Beranda', style: gaya),
          ),
        ),
        const Text('/', style: gaya),
        InkWell(
          key: const Key('breadcrumb_kabkota'),
          onTap: onKabKota,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text(
              kabKota.namaLengkap,
              style: gaya.copyWith(color: ConceptBColors.hijauTua),
            ),
          ),
        ),
        const Text('/', style: gaya),
        Text(
          kecamatan.nama,
          style: gaya.copyWith(
            color: ConceptBColors.cokelatArang,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final Kecamatan kecamatan;
  final bool isDesktop;

  const _InfoGrid({required this.kecamatan, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final luas = kecamatan.luasKm2;
    final items = <Widget>[
      _InfoBadge(
        icon: Icons.pin_drop_outlined,
        label: 'Kode Wilayah',
        value: kecamatan.kodeWilayah,
        keyValue: const Key('kecamatan_detail_kode'),
      ),
      _InfoBadge(
        icon: Icons.account_balance_outlined,
        label: 'Kabupaten/Kota',
        value: kecamatan.namaKabKota,
      ),
      if (luas != null && luas > 0)
        _InfoBadge(
          icon: Icons.aspect_ratio_rounded,
          label: 'Luas Wilayah (BIG)',
          value: '${luas.toStringAsFixed(2)} km²',
        ),
      _InfoBadge(
        icon: Icons.verified_outlined,
        label: 'Status Koordinat',
        value: kecamatan.labelStatusSingkat,
      ),
    ];

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: items[i]),
          ],
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final lebarItem = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in items) SizedBox(width: lebarItem, child: item),
          ],
        );
      },
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Key? keyValue;

  const _InfoBadge({
    required this.icon,
    required this.label,
    required this.value,
    this.keyValue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: keyValue,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: ConceptBColors.hijauTua),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: ConceptBColors.cokelatArang,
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

class _PetaKecamatan extends StatelessWidget {
  final Kecamatan kecamatan;
  final TileProvider? tileProvider;
  final double tinggi;

  const _PetaKecamatan({
    required this.kecamatan,
    required this.tileProvider,
    required this.tinggi,
  });

  @override
  Widget build(BuildContext context) {
    final punyaKoordinat = kecamatan.memilikiKoordinatValid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('kecamatan_detail_map'),
          height: tinggi,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFE8E2D6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ConceptBColors.hairlineRule),
          ),
          child: punyaKoordinat
              ? FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(kecamatan.lat!, kecamatan.lon!),
                    initialZoom: 12.5,
                    minZoom: 4,
                    maxZoom: 18,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: LokasiPetaCard.osmTileUrlTemplate,
                      userAgentPackageName:
                          LokasiPetaCard.osmUserAgentPackageName,
                      tileProvider:
                          tileProvider ??
                          LokasiPetaCard.buildDefaultTileProvider(),
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(kecamatan.lat!, kecamatan.lon!),
                          width: 44,
                          height: 44,
                          child: const _PetaPin(),
                        ),
                      ],
                    ),
                  ],
                )
              : const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Koordinat kecamatan ini belum terverifikasi, sehingga marker tidak ditampilkan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 12.5,
                        height: 1.45,
                        color: ConceptBColors.mutedBrownInkAA,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          punyaKoordinat
              ? 'Titik: ${kecamatan.labelKoordinat} · ${kecamatan.labelStatusLengkap}'
              : 'Titik koordinat belum tersedia.',
          style: const TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 11,
            height: 1.45,
            color: ConceptBColors.mutedBrownInkAA,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Peta © OpenStreetMap contributors. Poligon batas kecamatan BIG 1:10.000 tidak dibundel ke aplikasi; peta menampilkan titik lokasi, bukan poligon.',
          style: TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 10.5,
            height: 1.45,
            color: ConceptBColors.mutedBrownInkAA,
          ),
        ),
      ],
    );
  }
}

class _PetaPin extends StatelessWidget {
  const _PetaPin();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ConceptBColors.hijauTua,
        shape: BoxShape.circle,
        border: Border.all(color: ConceptBColors.emasSongket, width: 2),
        boxShadow: [
          BoxShadow(
            color: ConceptBColors.cokelatArang.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: const Icon(
        Icons.location_on_rounded,
        size: 22,
        color: ConceptBColors.warmWhite,
      ),
    );
  }
}

class _ProvenanceCard extends StatelessWidget {
  final Kecamatan kecamatan;

  const _ProvenanceCard({required this.kecamatan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SUMBER & AKURASI DATA',
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              color: ConceptBColors.maroonMelayu,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            kecamatan.sumberData,
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11.5,
              height: 1.45,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            kecamatan.keteranganAkurasi,
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11.5,
              height: 1.45,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Diambil: ${kecamatan.tanggalPengambilan}',
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 10.5,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
        ],
      ),
    );
  }
}

class _AksiRow extends StatelessWidget {
  final Kecamatan kecamatan;
  final String namaKabKota;
  final VoidCallback onExplorer;
  final VoidCallback? onGoogleMaps;
  final VoidCallback onKembali;

  const _AksiRow({
    required this.kecamatan,
    required this.namaKabKota,
    required this.onExplorer,
    required this.onKembali,
    this.onGoogleMaps,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtlasPrimaryButton(
          key: const Key('kecamatan_detail_explorer_btn'),
          label: 'Buka di Kecamatan Explorer',
          trailingIcon: Icons.map_outlined,
          onPressed: onExplorer,
        ),
        if (onGoogleMaps != null) ...[
          const SizedBox(height: 10),
          AtlasSecondaryButton(
            key: const Key('kecamatan_detail_gmaps_btn'),
            label: 'Buka di Google Maps',
            leadingIcon: Icons.directions_outlined,
            onPressed: onGoogleMaps!,
          ),
        ],
        const SizedBox(height: 10),
        AtlasSecondaryButton(
          key: const Key('kecamatan_detail_kembali_btn'),
          label: 'Kembali ke $namaKabKota',
          leadingIcon: Icons.arrow_back_rounded,
          onPressed: onKembali,
        ),
      ],
    );
  }
}
