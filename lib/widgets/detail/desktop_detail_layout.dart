// lib/widgets/detail/desktop_detail_layout.dart
// Pengalaman halaman Detail Kabupaten/Kota khusus Desktop Web (>= 1024 px) dan
// Tablet adaptif (600–1023 px):
// - Bilah navigasi atas terstruktur dengan breadcrumb (Beranda / Koridor / Wilayah) & tombol Favorit berlabel.
// - Desktop: tata letak 2 kolom editorial (Kiri 7/12: Foto Hero dominan + Monograf + Peta OSM luas |
//   Kanan 5/12: Panel Cuaca + Ringkasan Geografis & Aksi + Wilayah Lain di Koridor Ini).
// - Tablet: bagian atas 2 kolom (Foto | Identitas & Cuaca), diikuti Peta OSM luas & Monograf/Aksi.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';

import '../../data/kab_kota_data.dart';
import '../../data/kab_kota_koridor.dart';
import '../../data/kab_kota_photos.dart';
import '../../data/kontak.dart';
import '../../models/kab_kota.dart';
import '../../providers/favorit_provider.dart';
import '../../services/cuaca_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive_layout.dart';
import '../atlas_buttons.dart';
import '../cuaca_card.dart';
import '../kecamatan/kecamatan_explorer_banner.dart';
import '../lokasi_peta_card.dart';
import 'kecamatan_wilayah_section.dart';
import '../pucuk_rebung_divider.dart';

/// Tata letak Detail khusus Desktop Web (`>= 1024 px`) dengan breadcrumb,
/// hierarki editorial 2 kolom, peta OpenStreetMap luas, dan panel wilayah koridor.
class DesktopDetailLayout extends StatelessWidget {
  final KabKota kabKota;
  final ScrollController scrollController;
  final CuacaService? cuacaService;
  final TileProvider? mapTileProvider;
  final MapController? mapController;
  final VoidCallback onBack;
  final VoidCallback onLaunchWikipedia;
  final VoidCallback onLaunchTelepon;
  final VoidCallback onLaunchGoogleMaps;
  final VoidCallback onLaunchOsmAttribution;
  final ValueChanged<KabKota> onOpenRelatedRegion;
  final VoidCallback? onOpenKecamatanExplorer;

  const DesktopDetailLayout({
    super.key,
    required this.kabKota,
    required this.scrollController,
    required this.cuacaService,
    required this.mapTileProvider,
    required this.mapController,
    required this.onBack,
    required this.onLaunchWikipedia,
    required this.onLaunchTelepon,
    required this.onLaunchGoogleMaps,
    required this.onLaunchOsmAttribution,
    required this.onOpenRelatedRegion,
    this.onOpenKecamatanExplorer,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = ResponsiveLayout.contentMaxWidthFor(screenWidth);
    final hPad = ResponsiveLayout.horizontalPaddingFor(screenWidth);
    final isLarge = screenWidth >= ResponsiveLayout.largeDesktopBreakpoint;
    final isCompactLaptop = screenWidth < 1400;

    final photoMeta = fotoUntukKabKota(kabKota.id);
    final koridor = koridorUntukKabKota(kabKota.id);
    final nomorLembar = kabKota.id.toString().padLeft(2, '0');
    final koordinat =
        '${kabKota.lat.toStringAsFixed(4)}, ${kabKota.lon.toStringAsFixed(4)}';
    final relatedRegions = wilayahDalamKoridor(
      daftarKabKota,
      koridor,
    ).where((item) => item.id != kabKota.id).toList();

    final heroHeight = isLarge ? 430.0 : (isCompactLaptop ? 340.0 : 390.0);
    final mapHeight = isLarge ? 420.0 : (isCompactLaptop ? 340.0 : 380.0);

    return Scaffold(
      backgroundColor: ConceptBColors.ivoryBg,
      body: Column(
        children: [
          // Bilah Atas Editorial + Breadcrumb + Tombol Favorit Berlabel
          _DetailBreadcrumbBar(
            maxWidth: maxWidth,
            horizontalPadding: hPad,
            kabKota: kabKota,
            koridor: koridor,
            nomorLembar: nomorLembar,
            onBack: onBack,
            isCompact: false,
          ),

          // Ruang Kerja 2 Kolom Editorial Desktop
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    key: const Key('detail_desktop_two_column'),
                    padding: EdgeInsets.fromLTRB(hPad, 28, hPad, 44),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Judul Editorial Kiri-Rata (bukan mobile center-aligned)
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.end,
                          spacing: 24,
                          runSpacing: 14,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 10,
                                  runSpacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: ConceptBColors.maroonTint,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: ConceptBColors.maroonMelayu
                                              .withValues(alpha: 0.25),
                                        ),
                                      ),
                                      child: Text(
                                        'KORIDOR ${koridor.kodeRomawi} · ${koridor.judul.toUpperCase()}',
                                        style: const TextStyle(
                                          fontFamily: AppTheme.uiFontFamily,
                                          fontFamilyFallback: ['Roboto'],
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.1,
                                          color: ConceptBColors.maroonMelayu,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'LEMBAR $nomorLembar / 12',
                                      style: AppTheme.overline(
                                        color: ConceptBColors.hijauTua,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  kabKota.namaLengkap,
                                  style: AppTheme.editorialTitle(
                                    fontSize: isLarge ? 44 : 38,
                                    height: 1.12,
                                    letterSpacing: -0.4,
                                    color: ConceptBColors.cokelatArang,
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                _DesktopInfoBadge(
                                  icon: Icons.account_balance_outlined,
                                  label: 'Ibu Kota',
                                  value: kabKota.ibukota,
                                  highlight: true,
                                ),
                                _DesktopInfoBadge(
                                  icon: Icons.my_location_rounded,
                                  label: 'Koordinat',
                                  value: koordinat,
                                  highlight: false,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Komposisi 2 Kolom Asimetris (7/12 Kiri | 5/12 Kanan)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Kolom Kiri (7/12): Foto Hero Dominan + Monograf + Peta OSM Luas
                            Expanded(
                              flex: 7,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _DesktopHeroPhotoFrame(
                                    photoMeta: photoMeta,
                                    height: heroHeight,
                                  ),
                                  const SizedBox(height: 24),
                                  _DesktopMonographPanel(
                                    kabKota: kabKota,
                                    koridor: koridor,
                                  ),
                                  const SizedBox(height: 24),
                                  LokasiPetaCard(
                                    kabKota: kabKota,
                                    mapHeight: mapHeight,
                                    tileProvider: mapTileProvider,
                                    mapController: mapController,
                                    onOpenGoogleMaps: onLaunchGoogleMaps,
                                    onOpenOsmAttribution:
                                        onLaunchOsmAttribution,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: isLarge ? 36 : 28),

                            // Kolom Kanan (5/12): Cuaca Live + Fakta & Rujukan + Wilayah Sekoridor
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: CuacaCard(
                                      lat: kabKota.lat,
                                      lon: kabKota.lon,
                                      namaLokasi: kabKota.namaLengkap,
                                      cuacaService: cuacaService,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  _DesktopFactsAndActionsPanel(
                                    kabKota: kabKota,
                                    koridor: koridor,
                                    koordinat: koordinat,
                                    onLaunchWikipedia: onLaunchWikipedia,
                                    onLaunchTelepon: onLaunchTelepon,
                                  ),
                                  if (onOpenKecamatanExplorer != null) ...[
                                    const SizedBox(height: 20),
                                    KecamatanExplorerBanner(
                                      buttonKey: const Key(
                                        'detail_kecamatan_explorer_btn',
                                      ),
                                      kabKota: kabKota,
                                      compact: true,
                                      onTap: onOpenKecamatanExplorer!,
                                    ),
                                  ],
                                  if (relatedRegions.isNotEmpty) ...[
                                    const SizedBox(height: 20),
                                    _RelatedCorridorRegionsPanel(
                                      koridor: koridor,
                                      regions: relatedRegions,
                                      onOpenRegion: onOpenRelatedRegion,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        KecamatanWilayahSection(
                          kabKota: kabKota,
                          tileProvider: mapTileProvider,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tata letak Detail adaptif khusus Tablet (`600–1023 px`):
/// Breadcrumb atas -> baris atas 2 kolom (Foto | Identitas & Cuaca) -> Peta OSM lebar -> Monograf & Aksi.
class TabletDetailLayout extends StatelessWidget {
  final KabKota kabKota;
  final ScrollController scrollController;
  final CuacaService? cuacaService;
  final TileProvider? mapTileProvider;
  final MapController? mapController;
  final VoidCallback onBack;
  final VoidCallback onLaunchWikipedia;
  final VoidCallback onLaunchTelepon;
  final VoidCallback onLaunchGoogleMaps;
  final VoidCallback onLaunchOsmAttribution;
  final VoidCallback? onOpenKecamatanExplorer;

  const TabletDetailLayout({
    super.key,
    required this.kabKota,
    required this.scrollController,
    required this.cuacaService,
    required this.mapTileProvider,
    required this.mapController,
    required this.onBack,
    required this.onLaunchWikipedia,
    required this.onLaunchTelepon,
    required this.onLaunchGoogleMaps,
    required this.onLaunchOsmAttribution,
    this.onOpenKecamatanExplorer,
  });

  @override
  Widget build(BuildContext context) {
    final photoMeta = fotoUntukKabKota(kabKota.id);
    final koridor = koridorUntukKabKota(kabKota.id);
    final nomorLembar = kabKota.id.toString().padLeft(2, '0');
    final koordinat =
        '${kabKota.lat.toStringAsFixed(4)}, ${kabKota.lon.toStringAsFixed(4)}';

    return Scaffold(
      backgroundColor: ConceptBColors.ivoryBg,
      body: Column(
        children: [
          _DetailBreadcrumbBar(
            maxWidth: ResponsiveLayout.tabletMaxContentWidth,
            horizontalPadding: 24,
            kabKota: kabKota,
            koridor: koridor,
            nomorLembar: nomorLembar,
            onBack: onBack,
            isCompact: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 34),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ResponsiveLayout.tabletMaxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Bagian Atas 2 Kolom Adaptif Tablet
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 52,
                            child: _DesktopHeroPhotoFrame(
                              photoMeta: photoMeta,
                              height: 270,
                              compactCaption: true,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            flex: 48,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'KORIDOR ${koridor.kodeRomawi} · ${koridor.labelSingkat.toUpperCase()}',
                                  style: AppTheme.overline(
                                    color: ConceptBColors.maroonMelayu,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  kabKota.namaLengkap,
                                  style: AppTheme.editorialTitle(
                                    fontSize: 28,
                                    height: 1.14,
                                    color: ConceptBColors.cokelatArang,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _DesktopInfoBadge(
                                      icon: Icons.account_balance_outlined,
                                      label: 'Ibu Kota',
                                      value: kabKota.ibukota,
                                      highlight: true,
                                    ),
                                    _DesktopInfoBadge(
                                      icon: Icons.my_location_rounded,
                                      label: 'Koordinat',
                                      value: koordinat,
                                      highlight: false,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CuacaCard(
                                    lat: kabKota.lat,
                                    lon: kabKota.lon,
                                    namaLokasi: kabKota.namaLengkap,
                                    cuacaService: cuacaService,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      LokasiPetaCard(
                        kabKota: kabKota,
                        mapHeight: 300,
                        tileProvider: mapTileProvider,
                        mapController: mapController,
                        onOpenGoogleMaps: onLaunchGoogleMaps,
                        onOpenOsmAttribution: onLaunchOsmAttribution,
                      ),
                      const SizedBox(height: 22),
                      KecamatanWilayahSection(
                        kabKota: kabKota,
                        tileProvider: mapTileProvider,
                      ),
                      const SizedBox(height: 22),
                      if (onOpenKecamatanExplorer != null) ...[
                        KecamatanExplorerBanner(
                          buttonKey: const Key('detail_kecamatan_explorer_btn'),
                          kabKota: kabKota,
                          onTap: onOpenKecamatanExplorer!,
                        ),
                        const SizedBox(height: 20),
                      ],
                      _DesktopMonographPanel(
                        kabKota: kabKota,
                        koridor: koridor,
                      ),
                      const SizedBox(height: 20),
                      _DesktopFactsAndActionsPanel(
                        kabKota: kabKota,
                        koridor: koridor,
                        koordinat: koordinat,
                        onLaunchWikipedia: onLaunchWikipedia,
                        onLaunchTelepon: onLaunchTelepon,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailBreadcrumbBar extends StatelessWidget {
  final double maxWidth;
  final double horizontalPadding;
  final KabKota kabKota;
  final KoridorRiau koridor;
  final String nomorLembar;
  final VoidCallback onBack;
  final bool isCompact;

  const _DetailBreadcrumbBar({
    required this.maxWidth,
    required this.horizontalPadding,
    required this.kabKota,
    required this.koridor,
    required this.nomorLembar,
    required this.onBack,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('detail_breadcrumb_bar'),
      decoration: const BoxDecoration(
        color: ConceptBColors.warmWhite,
        border: Border(bottom: BorderSide(color: ConceptBColors.hairlineRule)),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 12,
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: onBack,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ConceptBColors.cokelatArang,
                      side: const BorderSide(
                        color: ConceptBColors.hairlineRule,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: Text(
                      isCompact ? 'Kembali' : 'Kembali ke Jelajah',
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Breadcrumb Trail Desktop/Tablet
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          InkWell(
                            onTap: onBack,
                            borderRadius: BorderRadius.circular(6),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Text(
                                'Beranda',
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: ConceptBColors.hijauTua,
                                ),
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: ConceptBColors.mutedBrownInkAA,
                            ),
                          ),
                          if (!isCompact) ...[
                            Text(
                              'Koridor ${koridor.kodeRomawi} · ${koridor.labelSingkat}',
                              style: const TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontFamilyFallback: ['Roboto'],
                                fontSize: 12.5,
                                color: ConceptBColors.mutedBrownInkAA,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: ConceptBColors.mutedBrownInkAA,
                              ),
                            ),
                          ],
                          Text(
                            kabKota.namaLengkap,
                            style: const TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: ConceptBColors.cokelatArang,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  if (!isCompact) ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BintangSongketMark(size: 13),
                        const SizedBox(width: 6),
                        Text(
                          'LEMBAR $nomorLembar / 12 · ATLAS RIAU',
                          style: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            color: ConceptBColors.hijauTua,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                  ],

                  // Tombol Favorit Desktop/Tablet berlabel (mempertahankan Key('detail_favorit_btn'))
                  _DesktopFavoritButton(
                    kabKotaId: kabKota.id,
                    compact: isCompact,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopFavoritButton extends StatelessWidget {
  final int kabKotaId;
  final bool compact;

  const _DesktopFavoritButton({required this.kabKotaId, required this.compact});

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritProvider>(
      builder: (context, favorit, _) {
        final sudahFavorit = favorit.isFavorit(kabKotaId);
        final sedangSibuk =
            favorit.isLoading || favorit.isSedangDiproses(kabKotaId);

        Future<void> onTap() async {
          final berhasil = await favorit.toggle(kabKotaId);
          if (!context.mounted) return;
          final pesanError = favorit.toggleError;
          if (!berhasil && pesanError != null) {
            favorit.clearToggleError();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(pesanError)));
          }
        }

        final tooltip = favorit.isLoading
            ? 'Memuat status favorit...'
            : (sudahFavorit ? 'Hapus dari favorit' : 'Tambah ke favorit');

        return Tooltip(
          message: tooltip,
          child: OutlinedButton.icon(
            key: const Key('detail_favorit_btn'),
            onPressed: sedangSibuk ? null : onTap,
            style: OutlinedButton.styleFrom(
              backgroundColor: sudahFavorit
                  ? ConceptBColors.maroonTint
                  : ConceptBColors.warmWhite,
              foregroundColor: sudahFavorit
                  ? ConceptBColors.maroonMelayu
                  : ConceptBColors.cokelatArang,
              side: BorderSide(
                color: sudahFavorit
                    ? ConceptBColors.maroonMelayu
                    : ConceptBColors.hairlineRule,
                width: sudahFavorit ? 1.4 : 1.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 16,
                vertical: 11,
              ),
            ),
            icon: sedangSibuk
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ConceptBColors.maroonMelayu,
                    ),
                  )
                : Icon(
                    sudahFavorit
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: sudahFavorit
                        ? ConceptBColors.maroonMelayu
                        : ConceptBColors.cokelatArang,
                  ),
            label: Text(
              compact
                  ? (sudahFavorit ? 'Favorit' : 'Simpan')
                  : (sudahFavorit
                        ? 'Tersimpan di Favorit'
                        : 'Simpan ke Favorit'),
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DesktopHeroPhotoFrame extends StatelessWidget {
  final KabKotaPhotoMeta? photoMeta;
  final double height;
  final bool compactCaption;

  const _DesktopHeroPhotoFrame({
    required this.photoMeta,
    required this.height,
    this.compactCaption = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: height,
            decoration: const BoxDecoration(
              color: ConceptBColors.hijauTua,
              border: Border(
                bottom: BorderSide(color: ConceptBColors.emasSongket, width: 3),
              ),
            ),
            child: photoMeta != null
                ? Image.asset(
                    photoMeta!.assetPath,
                    fit: BoxFit.cover,
                    alignment: photoMeta!.alignment,
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: ConceptBColors.hijauTua),
                  )
                : const ColoredBox(color: ConceptBColors.hijauTua),
          ),
          if (photoMeta != null)
            Padding(
              key: const Key('detail_photo_caption'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: compactCaption
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.photo_camera_outlined,
                              size: 14,
                              color: ConceptBColors.hijauTua,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                photoMeta!.namaDestinasi,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: ConceptBColors.cokelatArang,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.only(left: 21),
                          child: Text(
                            photoMeta!.atribusiRingkas,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 11.5,
                              color: ConceptBColors.mutedBrownInkAA,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        const Icon(
                          Icons.photo_camera_outlined,
                          size: 15,
                          color: ConceptBColors.hijauTua,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            photoMeta!.namaDestinasi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: ConceptBColors.cokelatArang,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            photoMeta!.atribusiRingkas,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 11.5,
                              color: ConceptBColors.mutedBrownInkAA,
                            ),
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

class _DesktopInfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  const _DesktopInfoBadge({
    required this.icon,
    required this.label,
    required this.value,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlight ? ConceptBColors.hijauTint : ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlight
              ? const Color(0xFFC6DDD4)
              : ConceptBColors.hairlineRule,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: highlight
                ? ConceptBColors.hijauTua
                : ConceptBColors.mutedBrownInkAA,
          ),
          const SizedBox(width: 7),
          Text(
            '$label: ',
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 12,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: const ['Roboto'],
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: highlight
                  ? ConceptBColors.hijauTua
                  : ConceptBColors.cokelatArang,
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopMonographPanel extends StatelessWidget {
  final KabKota kabKota;
  final KoridorRiau koridor;

  const _DesktopMonographPanel({required this.kabKota, required this.koridor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: ConceptBColors.maroonMelayu),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MONOGRAF SEJARAH & BUDAYA · ${koridor.judul.toUpperCase()}',
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: ConceptBColors.maroonMelayu,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tentang Wilayah',
                      style: AppTheme.editorialTitle(
                        fontSize: 22,
                        height: 1.2,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      kabKota.deskripsi,
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 14.5,
                        height: 1.65,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopFactsAndActionsPanel extends StatelessWidget {
  final KabKota kabKota;
  final KoridorRiau koridor;
  final String koordinat;
  final VoidCallback onLaunchWikipedia;
  final VoidCallback onLaunchTelepon;

  const _DesktopFactsAndActionsPanel({
    required this.kabKota,
    required this.koridor,
    required this.koordinat,
    required this.onLaunchWikipedia,
    required this.onLaunchTelepon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'RINGKASAN WILAYAH & RUJUKAN',
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: ConceptBColors.hijauTua,
            ),
          ),
          const SizedBox(height: 14),
          _FactRow(label: 'Nama Wilayah', value: kabKota.namaLengkap),
          _FactRow(label: 'Jenis Administratif', value: kabKota.jenis),
          _FactRow(label: 'Ibu Kota', value: kabKota.ibukota),
          _FactRow(
            label: 'Koridor Geografis',
            value: '${koridor.kodeRomawi} · ${koridor.judul}',
          ),
          _FactRow(label: 'Koordinat', value: koordinat, showDivider: false),
          const SizedBox(height: 16),
          const Divider(height: 1, color: ConceptBColors.hairlineRule),
          const SizedBox(height: 16),
          const Text(
            'RUJUKAN & KONTAK CONTOH LATIHAN · $nomorContoh',
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AtlasPrimaryButton(
                      key: const Key('detail_wikipedia_btn'),
                      label: 'Baca di Wikipedia',
                      trailingIcon: Icons.open_in_new_rounded,
                      onPressed: onLaunchWikipedia,
                    ),
                    const SizedBox(height: 10),
                    AtlasSecondaryButton(
                      key: const Key('detail_telepon_btn'),
                      label: 'Telepon',
                      leadingIcon: Icons.call_outlined,
                      onPressed: onLaunchTelepon,
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: AtlasPrimaryButton(
                      key: const Key('detail_wikipedia_btn'),
                      label: 'Baca di Wikipedia',
                      trailingIcon: Icons.open_in_new_rounded,
                      onPressed: onLaunchWikipedia,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 4,
                    child: AtlasSecondaryButton(
                      key: const Key('detail_telepon_btn'),
                      label: 'Telepon',
                      leadingIcon: Icons.call_outlined,
                      onPressed: onLaunchTelepon,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          const Text(
            'Wikipedia membuka browser · Nomor $nomorContoh hanya contoh latihan, bukan layanan resmi.',
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11,
              height: 1.45,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _FactRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 132,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 12.5,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: ConceptBColors.warmSand),
      ],
    );
  }
}

class _RelatedCorridorRegionsPanel extends StatelessWidget {
  final KoridorRiau koridor;
  final List<KabKota> regions;
  final ValueChanged<KabKota> onOpenRegion;

  const _RelatedCorridorRegionsPanel({
    required this.koridor,
    required this.regions,
    required this.onOpenRegion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'WILAYAH LAIN DI KORIDOR ${koridor.kodeRomawi}',
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: ConceptBColors.hijauTua,
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < regions.length; i++) ...[
            _RelatedRegionTile(
              item: regions[i],
              onTap: () => onOpenRegion(regions[i]),
            ),
            if (i < regions.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _RelatedRegionTile extends StatefulWidget {
  final KabKota item;
  final VoidCallback onTap;

  const _RelatedRegionTile({required this.item, required this.onTap});

  @override
  State<_RelatedRegionTile> createState() => _RelatedRegionTileState();
}

class _RelatedRegionTileState extends State<_RelatedRegionTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final photo = fotoUntukKabKota(widget.item.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: _hovered ? ConceptBColors.hijauTint : ConceptBColors.ivoryBg,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          hoverColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: SizedBox(
                    width: 52,
                    height: 44,
                    child: photo != null
                        ? Image.asset(
                            photo.assetPath,
                            fit: BoxFit.cover,
                            alignment: photo.alignment,
                          )
                        : const ColoredBox(color: ConceptBColors.hijauTua),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.editorialTitle(
                          fontSize: 15,
                          height: 1.15,
                          color: ConceptBColors.cokelatArang,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Ibu Kota: ${widget.item.ibukota}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 11.5,
                          color: ConceptBColors.hijauTua,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: ConceptBColors.maroonMelayu,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
