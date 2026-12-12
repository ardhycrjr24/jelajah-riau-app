// lib/screens/detail_screen.dart
// Layar detail satu kabupaten/kota di Provinsi Riau — Jelajah Riau V2.1 (P8)
// dengan proteksi penuh integrasi favorit & fitur native (P11) serta CuacaCard (P12).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/kab_kota_photos.dart';
import '../data/kontak.dart';
import '../models/kab_kota.dart';
import '../providers/favorit_provider.dart';
import '../services/cuaca_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cuaca_card.dart';
import '../widgets/pucuk_rebung_divider.dart';

/// Fungsi opsional peluncur URL untuk kebutuhan pengujian di Dart VM.
/// Pada aplikasi nyata, `DetailScreen` langsung memanggil `launchUrl` dari `url_launcher`.
typedef DetailUrlLauncher = Future<bool> Function(Uri uri, LaunchMode mode);

/// Menampilkan detail lengkap satu kabupaten/kota dalam tata letak editorial V2.1:
/// 1) Foto hero autentik + kredit fotografer di dalam `SingleChildScrollView`
///    disertai sticky AppBar (`kabKota.nama`) dengan tombol Back & Favorit (`48 × 48 dp`).
/// 2) Kategori wilayah (`KOTA`/`KABUPATEN`) dan judul `kabKota.namaLengkap`.
/// 3) Kartu informasi berisi dua `ListTile` (`Ibu Kota` dan `Koordinat`).
/// 4) Kartu cuaca terkini ([CuacaCard]) tepat di bawah kartu informasi (P12).
/// 5) Kartu deskripsi singkat (`Tentang Wilayah`).
/// 6) 1× pemisah `PucukRebungDivider` dan tombol fitur native `Baca di Wikipedia`
///    serta `Telepon` via `url_launcher` (P11).
class DetailScreen extends StatelessWidget {
  final KabKota kabKota;
  final DetailUrlLauncher? urlLauncher;
  final CuacaService? cuacaService;

  const DetailScreen({
    super.key,
    required this.kabKota,
    this.urlLauncher,
    this.cuacaService,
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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(pesanGagal)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DetailScrollBody(
      kabKota: kabKota,
      cuacaService: cuacaService,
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
    );
  }
}

/// Konten gulir `SingleChildScrollView` (sesuai Jobsheet P8) dengan sticky AppBar
/// yang muncul otomatis ketika pengguna menggulir melewati foto hero (M4-09).
class _DetailScrollBody extends StatefulWidget {
  final KabKota kabKota;
  final CuacaService? cuacaService;
  final VoidCallback onLaunchWikipedia;
  final VoidCallback onLaunchTelepon;

  const _DetailScrollBody({
    required this.kabKota,
    required this.cuacaService,
    required this.onLaunchWikipedia,
    required this.onLaunchTelepon,
  });

  @override
  State<_DetailScrollBody> createState() => _DetailScrollBodyState();
}

class _DetailScrollBodyState extends State<_DetailScrollBody> {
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
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = viewportHeight < 700 ? 104.0 : 272.0;
    final shouldShow = _scrollController.offset > (heroHeight - 76);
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
    final isKota = kabKota.jenis.toLowerCase() == 'kota';
    final koordinat =
        '${kabKota.lat.toStringAsFixed(4)}, ${kabKota.lon.toStringAsFixed(4)}';
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final isCompactViewport = viewportHeight < 700;
    final heroHeight = isCompactViewport ? 104.0 : 272.0;

    return Scaffold(
      backgroundColor: AppColors.gading,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Foto hero destinasi autentik penuh + kredit fotografer
                SizedBox(
                  height: heroHeight,
                  width: double.infinity,
                  child: _DetailHeroPhoto(
                    kabKota: kabKota,
                    photoMeta: photoMeta,
                    showCredit: !isCompactViewport,
                  ),
                ),

                // Konten informasi wilayah di bawah foto hero
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 2. Kategori wilayah (KOTA / KABUPATEN) & label Provinsi Riau
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isKota
                                  ? AppColors.melayuMaroon.withValues(
                                      alpha: 0.12,
                                    )
                                  : AppColors.tealContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              kabKota.jenis.toUpperCase(),
                              style: AppTheme.overline(
                                color: isKota
                                    ? AppColors.melayuMaroon
                                    : AppColors.riauForest,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '· PROVINSI RIAU',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.overline(
                                color: AppColors.materialTeal,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // 3. Judul nama lengkap kabupaten/kota
                      Text(
                        kabKota.namaLengkap,
                        style: AppTheme.editorialTitle(
                          fontSize: 26,
                          height: 1.18,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 4. Kartu informasi wilayah (2 ListTile: Ibu Kota & Koordinat)
                      _EditorialCard(
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              leading: const _InfoIconBadge(
                                icon: Icons.place_outlined,
                              ),
                              title: const Text(
                                'Ibu Kota',
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 12,
                                  color: AppColors.secondaryInk,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  kabKota.ibukota,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.uiFontFamily,
                                    fontFamilyFallback: ['Roboto'],
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ),
                            ),
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.hairline,
                            ),
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              leading: const _InfoIconBadge(
                                icon: Icons.my_location,
                              ),
                              title: const Text(
                                'Koordinat',
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 12,
                                  color: AppColors.secondaryInk,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  koordinat,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.uiFontFamily,
                                    fontFamilyFallback: ['Roboto'],
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 5. Kartu cuaca terkini tepat di bawah Card info (P12 dipertahankan utuh)
                      CuacaCard(
                        lat: kabKota.lat,
                        lon: kabKota.lon,
                        cuacaService: widget.cuacaService,
                      ),
                      const SizedBox(height: 14),

                      // 6. Kartu deskripsi singkat kabupaten/kota (Tentang Wilayah)
                      _EditorialCard(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tentang Wilayah',
                                style: AppTheme.editorialTitle(fontSize: 18),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                kabKota.deskripsi,
                                style: const TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 14,
                                  height: 1.55,
                                  color: AppColors.secondaryInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 7. Pemisah budaya minimal (maks. 1 per layar)
                      const PucukRebungDivider(),
                      const SizedBox(height: 18),

                      // 8. Tombol fitur native P11: Baca di Wikipedia
                      FilledButton.icon(
                        key: const Key('detail_wikipedia_btn'),
                        onPressed: widget.onLaunchWikipedia,
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: const Text('Baca di Wikipedia'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: AppColors.materialTeal,
                          foregroundColor: AppColors.gading,
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 9. Tombol fitur native P11: Telepon (membuka dialer tanpa menelepon)
                      OutlinedButton.icon(
                        key: const Key('detail_telepon_btn'),
                        onPressed: widget.onLaunchTelepon,
                        icon: const Icon(Icons.phone_outlined, size: 18),
                        label: const Text('Telepon'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: AppColors.materialTeal,
                          side: const BorderSide(
                            color: AppColors.materialTeal,
                            width: 1.5,
                          ),
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Catatan fungsi native & atribusi fotografi autentik (M4-09)
                      const Text(
                        'Wikipedia membuka browser · Telepon membuka dialer contoh ($nomorContoh)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 11.5,
                          height: 1.4,
                          color: AppColors.secondaryInk,
                        ),
                      ),
                      if (photoMeta != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          photoMeta.namaDestinasi,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 11,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondaryInk,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          photoMeta.atribusiRingkas,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 10.5,
                            height: 1.35,
                            color: AppColors.secondaryInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Bilah atas melayang (M4-08) yang berubah menjadi Header / Detail Sticky AppBar (M4-09)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: _isStickyVisible
                  ? BoxDecoration(
                      color: AppColors.gading,
                      border: const Border(
                        bottom: BorderSide(color: AppColors.hairline),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.charcoal.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    )
                  : null,
              child: SafeArea(
                bottom: false,
                child: SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        _DetailTopActionButton(
                          isSticky: _isStickyVisible,
                          child: IconButton(
                            tooltip: 'Back',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.arrow_back,
                              size: 22,
                              color: AppColors.charcoal,
                            ),
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                        ),
                        Expanded(
                          child: _isStickyVisible
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    kabKota.nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.editorialTitle(
                                      fontSize: 20,
                                    ),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        _DetailTopActionButton(
                          isSticky: _isStickyVisible,
                          child: _DetailFavoritButton(kabKotaId: kabKota.id),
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

/// Tombol favorit terisolasi yang hanya berlangganan [FavoritProvider]
/// agar tap ikon hati tidak memicu rebuild [CuacaCard] maupun foto hero.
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
        ..showSnackBar(
          SnackBar(content: Text(pesanError)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorit = context.watch<FavoritProvider>();
    final isFav = favorit.isFavorit(kabKotaId);
    final isLoadingAwal = favorit.isLoading;
    final sedangDiproses = favorit.isSedangDiproses(kabKotaId);

    return IconButton(
      key: const Key('detail_favorit_btn'),
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      padding: EdgeInsets.zero,
      tooltip: isLoadingAwal
          ? 'Memuat status favorit...'
          : (isFav ? 'Hapus dari favorit' : 'Tambah ke favorit'),
      onPressed: (isLoadingAwal || sedangDiproses)
          ? null
          : () => _toggleFavorit(context),
      icon: isLoadingAwal
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.materialTeal,
              ),
            )
          : Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              size: 22,
              color: isFav ? AppColors.melayuMaroon : AppColors.secondaryInk,
            ),
    );
  }
}

/// Wadah tombol Back / Favorit (`48 × 48 dp`): lingkaran Gading solid di atas foto hero
/// dan menyatu tenang pada sticky AppBar (tanpa glassmorphism).
class _DetailTopActionButton extends StatelessWidget {
  final bool isSticky;
  final Widget child;

  const _DetailTopActionButton({
    required this.isSticky,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (isSticky) {
      return SizedBox(width: 48, height: 48, child: child);
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.cardSurface.withValues(alpha: 0.94),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.hairline.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Foto hero destinasi penuh pada bagian atas layar Detail disertai scrim keterbacaan
/// dan lengkungan kanvas Gading di tepi bawah (M4-08).
/// Memakai `DecorationImage(AssetImage)` agar foto lokal tampil penuh sekaligus menjaga
/// kompatibilitas selector `find.byType(Image)` untuk ikon cuaca pada test regresi P12.
class _DetailHeroPhoto extends StatelessWidget {
  final KabKota kabKota;
  final KabKotaPhotoMeta? photoMeta;
  final bool showCredit;

  const _DetailHeroPhoto({
    required this.kabKota,
    required this.photoMeta,
    required this.showCredit,
  });

  @override
  Widget build(BuildContext context) {
    final meta = photoMeta;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          key: const Key('detail_hero_photo'),
          decoration: BoxDecoration(
            color: AppColors.riauForest,
            image: meta != null
                ? DecorationImage(
                    image: AssetImage(meta.assetPath),
                    fit: BoxFit.cover,
                    alignment: meta.alignment,
                  )
                : null,
          ),
        ),
        // Scrim gelap transparan untuk keterbacaan tombol atas & caption 2 baris di bawah
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.charcoal.withValues(alpha: 0.32),
                Colors.transparent,
                AppColors.charcoal.withValues(alpha: 0.30),
                AppColors.charcoal.withValues(alpha: 0.86),
              ],
              stops: const [0.0, 0.40, 0.65, 1.0],
            ),
          ),
        ),
        if (meta != null && showCredit)
          Positioned(
            left: 18,
            right: 18,
            bottom: 30,
            child: Column(
              key: const Key('detail_photo_caption'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta.namaDestinasi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 12,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                    color: AppColors.gading,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta.atribusiRingkas,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: const ['Roboto'],
                    fontSize: 10.5,
                    height: 1.25,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.15,
                    color: AppColors.gading.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
        // Tutup lengkung Gading di dasar hero foto (transisi mulus ke konten)
        Positioned(
          left: 0,
          right: 0,
          bottom: -1,
          child: Container(
            height: 22,
            decoration: const BoxDecoration(
              color: AppColors.gading,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu editorial hangat dengan batas tipis `#DDD5C6` dan bayangan halus.
class _EditorialCard extends StatelessWidget {
  final Widget child;

  const _EditorialCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairline),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.06),
            blurRadius: 12,
            spreadRadius: -2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: child,
      ),
    );
  }
}

/// Lencana ikon persegi membulat di sisi kiri `ListTile` informasi wilayah.
class _InfoIconBadge extends StatelessWidget {
  final IconData icon;

  const _InfoIconBadge({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.tealContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        icon,
        size: 20,
        color: AppColors.materialTeal,
      ),
    );
  }
}
