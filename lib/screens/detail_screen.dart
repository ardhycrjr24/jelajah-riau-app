// lib/screens/detail_screen.dart
// Layar Detail Lembar Atlas satu kabupaten/kota di Provinsi Riau —
// Jelajah Riau V4 Concept B (Modern Cultural Atlas — Halaman 3 + Refinement Halaman 5).
// Mempertahankan penuh kontrak P8, Favorit SQLite/Provider & Native URL Launcher (P11),
// serta CuacaCard OpenWeather (P12).

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/kab_kota_koridor.dart';
import '../data/kab_kota_photos.dart';
import '../data/kecamatan_data.dart';
import '../data/kontak.dart';
import '../models/kab_kota.dart';
import '../providers/favorit_provider.dart';
import '../services/cuaca_service.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../widgets/atlas_buttons.dart';
import '../widgets/cuaca_card.dart';
import '../widgets/detail/desktop_detail_layout.dart';
import '../widgets/detail/kecamatan_wilayah_section.dart';
import '../widgets/lokasi_peta_card.dart';
import '../widgets/pucuk_rebung_divider.dart';
import 'kecamatan_explorer_screen.dart';

/// Fungsi opsional peluncur URL untuk kebutuhan pengujian di Dart VM.
/// Pada aplikasi nyata, `DetailScreen` langsung memanggil `launchUrl` dari `url_launcher`.
typedef DetailUrlLauncher = Future<bool> Function(Uri uri, LaunchMode mode);

/// Menampilkan lembar atlas budaya satu kabupaten/kota secara dinamis untuk
/// seluruh 12 wilayah Riau (`kabKota`):
/// 1) Bilah atas monograf: tombol Kembali (`48×48dp`), label `LEMBAR XX / 12 · ATLAS RIAU`
///    dengan penanda Bintang Songket, dan tombol Favorit (`48×48dp`, state selected/unselected/loading).
/// 2) Bingkai foto lengkung *Jendela Istana* ber-keyline Emas Songket + atribusi 2 baris di bawahnya.
/// 3) Overline koridor geografis-editorial, judul `kabKota.namaLengkap`, dan stempel `Ibu Kota` & `Koordinat`.
/// 4) Pita instrumen cuaca kontekstual [CuacaCard] (P12 — runtime OpenWeather).
/// 5) Lembar monograf berpunggung Marun (`MONOGRAF SEJARAH & BUDAYA` · `Tentang Wilayah`).
/// 6) Keterangan kontak contoh latihan (`$nomorContoh`) & baris aksi 50%/50% (`Baca di Wikipedia` + `Telepon`).
class DetailScreen extends StatelessWidget {
  final KabKota kabKota;
  final DetailUrlLauncher? urlLauncher;
  final CuacaService? cuacaService;
  final TileProvider? mapTileProvider;
  final MapController? mapController;

  const DetailScreen({
    super.key,
    required this.kabKota,
    this.urlLauncher,
    this.cuacaService,
    this.mapTileProvider,
    this.mapController,
  });

  /// Menyusun URI halaman Wikipedia Bahasa Indonesia berdasarkan `namaLengkap`.
  static Uri buildWikipediaUri(KabKota kabKota) {
    final slug = kabKota.namaLengkap.replaceAll(' ', '_');
    return Uri.https('id.wikipedia.org', '/wiki/$slug');
  }

  /// Menyusun URI dialer telepon menggunakan konstanta [nomorContoh].
  static Uri buildTeleponUri() {
    return Uri(scheme: 'tel', path: nomorContoh);
  }

  /// Menyusun URI Google Maps menggunakan koordinat resmi [KabKota].
  static Uri buildGoogleMapsUri(KabKota kabKota) {
    return LokasiPetaCard.buildGoogleMapsUri(kabKota);
  }

  Future<void> _luncurkanEksternal(
    BuildContext context, {
    required Uri uri,
    required String pesanGagal,
  }) async {
    bool berhasil = false;
    try {
      final peluncur = urlLauncher;
      berhasil = peluncur != null
          ? await peluncur(uri, LaunchMode.externalApplication)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      berhasil = false;
    }

    if (!context.mounted) return;
    if (!berhasil) {
      if (kIsWeb && uri.scheme == 'tel' && urlLauncher == null) {
        await Clipboard.setData(const ClipboardData(text: nomorContoh));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Nomor $nomorContoh disalin ke clipboard (contoh latihan)',
              ),
            ),
          );
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(pesanGagal)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DetailAtlasBody(
      kabKota: kabKota,
      cuacaService: cuacaService,
      mapTileProvider: mapTileProvider,
      mapController: mapController,
      onLaunchWikipedia: () => _luncurkanEksternal(
        context,
        uri: buildWikipediaUri(kabKota),
        pesanGagal: 'Tidak bisa membuka halaman Wikipedia',
      ),
      onLaunchTelepon: () => _luncurkanEksternal(
        context,
        uri: buildTeleponUri(),
        pesanGagal: 'Tidak bisa membuka aplikasi telepon',
      ),
      onLaunchGoogleMaps: () => _luncurkanEksternal(
        context,
        uri: buildGoogleMapsUri(kabKota),
        pesanGagal: 'Tidak bisa membuka Google Maps',
      ),
      onLaunchOsmAttribution: () => _luncurkanEksternal(
        context,
        uri: LokasiPetaCard.osmCopyrightUri,
        pesanGagal: 'Tidak bisa membuka halaman atribusi OpenStreetMap',
      ),
    );
  }
}

class _DetailAtlasBody extends StatefulWidget {
  final KabKota kabKota;
  final CuacaService? cuacaService;
  final TileProvider? mapTileProvider;
  final MapController? mapController;
  final VoidCallback onLaunchWikipedia;
  final VoidCallback onLaunchTelepon;
  final VoidCallback onLaunchGoogleMaps;
  final VoidCallback onLaunchOsmAttribution;

  const _DetailAtlasBody({
    required this.kabKota,
    required this.cuacaService,
    required this.mapTileProvider,
    required this.mapController,
    required this.onLaunchWikipedia,
    required this.onLaunchTelepon,
    required this.onLaunchGoogleMaps,
    required this.onLaunchOsmAttribution,
  });

  @override
  State<_DetailAtlasBody> createState() => _DetailAtlasBodyState();
}

class _DetailAtlasBodyState extends State<_DetailAtlasBody> {
  final ScrollController _scrollController = ScrollController();
  bool _isStickyVisible = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShow = _scrollController.offset > 220;
    if (shouldShow != _isStickyVisible) {
      setState(() {
        _isStickyVisible = shouldShow;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final kabKota = widget.kabKota;
    final photoMeta = fotoUntukKabKota(kabKota.id);
    final koridor = koridorUntukKabKota(kabKota.id);
    final nomorLembar = kabKota.id.toString().padLeft(2, '0');
    final koordinat =
        '${kabKota.lat.toStringAsFixed(4)}, ${kabKota.lon.toStringAsFixed(4)}';
    final viewportClass = ResponsiveLayout.of(context);
    void bukaKecamatanWilayah() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => KecamatanExplorerScreen(
            initialKabKotaId: kabKota.id,
            tileProvider: widget.mapTileProvider,
          ),
        ),
      );
    }

    if (viewportClass == ViewportClass.desktop) {
      return DesktopDetailLayout(
        kabKota: kabKota,
        scrollController: _scrollController,
        cuacaService: widget.cuacaService,
        mapTileProvider: widget.mapTileProvider,
        mapController: widget.mapController,
        onBack: () => Navigator.of(context).maybePop(),
        onLaunchWikipedia: widget.onLaunchWikipedia,
        onLaunchTelepon: widget.onLaunchTelepon,
        onLaunchGoogleMaps: widget.onLaunchGoogleMaps,
        onLaunchOsmAttribution: widget.onLaunchOsmAttribution,
        onOpenKecamatanExplorer: bukaKecamatanWilayah,
        onOpenRelatedRegion: (related) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => DetailScreen(
                kabKota: related,
                cuacaService: widget.cuacaService,
                mapTileProvider: widget.mapTileProvider,
              ),
            ),
          );
        },
      );
    }

    if (viewportClass == ViewportClass.tablet) {
      return TabletDetailLayout(
        kabKota: kabKota,
        scrollController: _scrollController,
        cuacaService: widget.cuacaService,
        mapTileProvider: widget.mapTileProvider,
        mapController: widget.mapController,
        onBack: () => Navigator.of(context).maybePop(),
        onLaunchWikipedia: widget.onLaunchWikipedia,
        onLaunchTelepon: widget.onLaunchTelepon,
        onLaunchGoogleMaps: widget.onLaunchGoogleMaps,
        onLaunchOsmAttribution: widget.onLaunchOsmAttribution,
        onOpenKecamatanExplorer: bukaKecamatanWilayah,
      );
    }

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final isCompactViewport = viewportHeight < 700;
    final archHeight = isCompactViewport ? 172.0 : 254.0;
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final photoAndHeaderColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _JendelaIstanaPhotoFrame(
            photoMeta: photoMeta,
            height: archHeight,
          ),
        ),
        if (photoMeta != null) ...[
          SizedBox(height: isCompactViewport ? 10 : 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              key: const Key('detail_photo_caption'),
              children: [
                Text(
                  photoMeta.namaDestinasi,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.32,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  photoMeta.atribusiRingkas,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 11.5,
                    height: 1.35,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: isCompactViewport ? 14 : 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Text(
                'KORIDOR ${koridor.kodeRomawi} · ${koridor.judul.toUpperCase()}',
                textAlign: TextAlign.center,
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
                kabKota.namaLengkap,
                textAlign: TextAlign.center,
                style: AppTheme.editorialTitle(
                  fontSize: 30,
                  height: 1.14,
                  letterSpacing: -0.3,
                  color: ConceptBColors.cokelatArang,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  _MetadataStamp(
                    backgroundColor: ConceptBColors.hijauTint,
                    borderColor: const Color(0xFFCFE0D9),
                    label: 'Ibu Kota',
                    labelColor: ConceptBColors.hijauNavInactive,
                    value: kabKota.ibukota,
                    valueColor: ConceptBColors.hijauTua,
                  ),
                  _MetadataStamp(
                    backgroundColor: ConceptBColors.warmSand,
                    borderColor: ConceptBColors.hairlineRule,
                    label: 'Koordinat',
                    labelColor: ConceptBColors.mutedBrownInkAA,
                    value: koordinat,
                    valueColor: ConceptBColors.cokelatArang,
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: isCompactViewport ? 18 : 24),
        CuacaCard(
          lat: kabKota.lat,
          lon: kabKota.lon,
          namaLokasi: kabKota.namaLengkap,
          cuacaService: widget.cuacaService,
        ),
      ],
    );

    final mapMonographActionsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LokasiPetaCard(
            kabKota: kabKota,
            tileProvider: widget.mapTileProvider,
            mapController: widget.mapController,
            onOpenGoogleMaps: widget.onLaunchGoogleMaps,
            onOpenOsmAttribution: widget.onLaunchOsmAttribution,
          ),
        ),
        SizedBox(height: isCompactViewport ? 18 : 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _MonographSheet(deskripsi: kabKota.deskripsi),
        ),
        SizedBox(height: isCompactViewport ? 18 : 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: KecamatanWilayahSection(
            kabKota: kabKota,
            tileProvider: widget.mapTileProvider,
          ),
        ),
        SizedBox(height: isCompactViewport ? 18 : 24),
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            bottomInset + (isCompactViewport ? 22 : 28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'RUJUKAN & KONTAK CONTOH LATIHAN · $nomorContoh',
                style: TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: ConceptBColors.mutedBrownInkAA,
                ),
              ),
              const SizedBox(height: 12),
              _DetailActionRow(
                onLaunchWikipedia: widget.onLaunchWikipedia,
                onLaunchTelepon: widget.onLaunchTelepon,
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('detail_kecamatan_explorer_btn'),
                onPressed: bukaKecamatanWilayah,
                style: OutlinedButton.styleFrom(
                  foregroundColor: ConceptBColors.hijauTua,
                  backgroundColor: ConceptBColors.warmWhite,
                  side: const BorderSide(color: ConceptBColors.hairlineRule),
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.map_outlined, size: 17),
                label: Text(
                  'Jelajahi ${kecamatanUntukKabKota(kabKota.id).length} Kecamatan di ${kabKota.nama}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Wikipedia membuka browser · Nomor $nomorContoh hanya contoh latihan, bukan layanan resmi.',
                textAlign: TextAlign.center,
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
        ),
      ],
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: topInset + (isCompactViewport ? 72 : 82)),
                  photoAndHeaderColumn,
                  SizedBox(height: isCompactViewport ? 18 : 24),
                  mapMonographActionsColumn,
                ],
              ),
            ),

            // Bilah Atas Monograf (tetap rapi saat di puncak & beralih sticky saat digulir)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: _isStickyVisible
                      ? ConceptBColors.warmWhite
                      : ConceptBColors.ivoryBg.withValues(alpha: 0.96),
                  border: _isStickyVisible
                      ? const Border(
                          bottom: BorderSide(
                            color: ConceptBColors.hairlineRule,
                          ),
                        )
                      : null,
                  boxShadow: _isStickyVisible
                      ? [
                          BoxShadow(
                            color: ConceptBColors.cokelatArang.withValues(
                              alpha: 0.08,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Row(
                      children: [
                        AtlasIconButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 21,
                            color: ConceptBColors.cokelatArang,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: _isStickyVisible
                                ? Text(
                                    kabKota.nama,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.editorialTitle(
                                      fontSize: 19,
                                      color: ConceptBColors.cokelatArang,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const BintangSongketMark(size: 13),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          'LEMBAR $nomorLembar / 12 · ATLAS RIAU',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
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
                        _DetailFavoritButton(kabKotaId: kabKota.id),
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

/// Tombol favorit terisolasi yang hanya berlangganan [FavoritProvider]
/// agar tap ikon hati tidak memicu rebuild [CuacaCard] maupun foto lengkung.
///
/// Memakai [AtlasIconButton] (`48×48dp`, radius `10dp`) yang tetap membungkus
/// `IconButton(key: Key('detail_favorit_btn'))` sesuai kontrak pengujian P11.
class _DetailFavoritButton extends StatelessWidget {
  final int kabKotaId;

  const _DetailFavoritButton({required this.kabKotaId});

  Future<void> _toggleFavorit(BuildContext context) async {
    final provider = context.read<FavoritProvider>();
    final berhasil = await provider.toggle(kabKotaId);
    if (!context.mounted) return;
    final pesanError = provider.toggleError;
    if (!berhasil && pesanError != null) {
      provider.clearToggleError();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(pesanError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorit = context.watch<FavoritProvider>();
    final isFav = favorit.isFavorit(kabKotaId);
    final isLoadingAwal = favorit.isLoading;
    final sedangDiproses = favorit.isSedangDiproses(kabKotaId);

    return AtlasIconButton(
      buttonKey: const Key('detail_favorit_btn'),
      isSelected: isFav,
      isLoading: isLoadingAwal,
      tooltip: isLoadingAwal
          ? 'Memuat status favorit...'
          : (isFav ? 'Hapus dari favorit' : 'Tambah ke favorit'),
      onPressed: (isLoadingAwal || sedangDiproses)
          ? null
          : () => _toggleFavorit(context),
      icon: isLoadingAwal
          ? const SizedBox(
              width: 19,
              height: 19,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: ConceptBColors.hijauTua,
              ),
            )
          : Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              size: 21,
              color: isFav
                  ? ConceptBColors.maroonMelayu
                  : ConceptBColors.cokelatArang,
            ),
    );
  }
}

/// Bingkai foto destinasi melengkung *Jendela Istana* dengan keyline Emas Songket.
/// Memakai `DecoratedBox(DecorationImage(AssetImage))` agar foto lokal tampil tajam
/// sekaligus menjaga kompatibilitas selector `find.byType(Image)` pada pengujian P12.
class _JendelaIstanaPhotoFrame extends StatelessWidget {
  final KabKotaPhotoMeta? photoMeta;
  final double height;

  const _JendelaIstanaPhotoFrame({
    required this.photoMeta,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final meta = photoMeta;

    return LayoutBuilder(
      builder: (context, constraints) {
        final archRadius = (constraints.maxWidth * 0.36).clamp(92.0, 148.0);
        final outerRadius = BorderRadius.only(
          topLeft: Radius.circular(archRadius),
          topRight: Radius.circular(archRadius),
          bottomLeft: const Radius.circular(ConceptBMetrics.controlRadius),
          bottomRight: const Radius.circular(ConceptBMetrics.controlRadius),
        );
        final innerRadius = BorderRadius.only(
          topLeft: Radius.circular(archRadius - 1.5),
          topRight: Radius.circular(archRadius - 1.5),
          bottomLeft: const Radius.circular(
            ConceptBMetrics.controlRadius - 1.5,
          ),
          bottomRight: const Radius.circular(
            ConceptBMetrics.controlRadius - 1.5,
          ),
        );

        return Container(
          height: height,
          decoration: BoxDecoration(
            color: ConceptBColors.hijauTua,
            borderRadius: outerRadius,
            border: Border.all(color: ConceptBColors.emasSongket, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: ConceptBColors.cokelatArang.withValues(alpha: 0.10),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: innerRadius,
            child: DecoratedBox(
              key: const Key('detail_hero_photo'),
              decoration: BoxDecoration(
                color: ConceptBColors.hijauTua,
                image: meta != null
                    ? DecorationImage(
                        image: AssetImage(meta.assetPath),
                        fit: BoxFit.cover,
                        alignment: meta.alignment,
                      )
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Stempel metadata kompak Concept B (`r = 6dp`) untuk `Ibu Kota` dan `Koordinat`.
class _MetadataStamp extends StatelessWidget {
  final Color backgroundColor;
  final Color borderColor;
  final String label;
  final Color labelColor;
  final String value;
  final Color valueColor;

  const _MetadataStamp({
    required this.backgroundColor,
    required this.borderColor,
    required this.label,
    required this.labelColor,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(ConceptBMetrics.controlInnerRadius),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: const ['Roboto'],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
          Text(
            ': ',
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: const ['Roboto'],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: const ['Roboto'],
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lembar monograf deskripsi wilayah berpunggung Marun (`4dp #8B2028`) di sisi kiri.
class _MonographSheet extends StatelessWidget {
  final String deskripsi;

  const _MonographSheet({required this.deskripsi});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(3),
          bottomLeft: Radius.circular(3),
          topRight: Radius.circular(ConceptBMetrics.controlRadius),
          bottomRight: Radius.circular(ConceptBMetrics.controlRadius),
        ),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(2),
          bottomLeft: Radius.circular(2),
          topRight: Radius.circular(ConceptBMetrics.controlRadius - 1),
          bottomRight: Radius.circular(ConceptBMetrics.controlRadius - 1),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: ConceptBColors.maroonMelayu),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MONOGRAF SEJARAH & BUDAYA',
                        style: TextStyle(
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
                          fontSize: 19,
                          height: 1.2,
                          color: ConceptBColors.cokelatArang,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        deskripsi,
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 14,
                          height: 1.58,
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
      ),
    );
  }
}

/// Baris aksi seimbang `Baca di Wikipedia` (Primary Marun) dan `Telepon` (Secondary Hijau)
/// dengan fallback otomatis menjadi tumpukan vertikal pada lebar sempit (`< 312dp`) atau
/// pembesaran teks aksesibilitas (`> 1.25×`).
class _DetailActionRow extends StatelessWidget {
  final VoidCallback onLaunchWikipedia;
  final VoidCallback onLaunchTelepon;

  const _DetailActionRow({
    required this.onLaunchWikipedia,
    required this.onLaunchTelepon,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertical = constraints.maxWidth < 312 || textScale > 1.22;

        final wikipediaBtn = AtlasPrimaryButton(
          key: const Key('detail_wikipedia_btn'),
          label: 'Baca di Wikipedia',
          trailingIcon: Icons.open_in_new_rounded,
          onPressed: onLaunchWikipedia,
        );

        final teleponBtn = AtlasSecondaryButton(
          key: const Key('detail_telepon_btn'),
          label: 'Telepon',
          leadingIcon: Icons.phone_outlined,
          onPressed: onLaunchTelepon,
        );

        if (stackVertical) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [wikipediaBtn, const SizedBox(height: 10), teleponBtn],
          );
        }

        return Row(
          children: [
            Expanded(flex: 6, child: wikipediaBtn),
            const SizedBox(width: 10),
            Expanded(flex: 4, child: teleponBtn),
          ],
        );
      },
    );
  }
}
