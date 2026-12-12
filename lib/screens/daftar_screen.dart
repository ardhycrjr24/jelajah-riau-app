// lib/screens/daftar_screen.dart
// Layar daftar 12 kabupaten/kota di Provinsi Riau — Jelajah Riau V2.1 (P8).
// Mempertahankan `setState`, pencarian case-insensitive pada field `nama`,
// `ListView.builder`, serta menerapkan desain editorial M1/M2/M4 rev4.

import 'package:flutter/material.dart';

import '../data/kab_kota_data.dart';
import '../data/kab_kota_photos.dart';
import '../models/kab_kota.dart';
import '../theme/app_theme.dart';
import '../widgets/kab_kota_card.dart';
import '../widgets/pucuk_rebung_divider.dart';
import 'detail_screen.dart';

/// Layar utama P8 yang menampilkan 12 kabupaten/kota di Provinsi Riau.
/// Menggunakan `setState` untuk pencarian real-time berdasarkan `nama`
/// secara *case-insensitive*, *Hero Search Recovery*, serta navigasi ke [DetailScreen].
class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  String _kataKunci = '';
  bool _isSearchFocused = false;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChanged);
    _scrollController.addListener(_onScrollChanged);
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_onFocusChanged);
    _scrollController.removeListener(_onScrollChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    final focused = _searchFocusNode.hasFocus;
    if (focused != _isSearchFocused) {
      setState(() {
        _isSearchFocused = focused;
      });
    }
  }

  void _onScrollChanged() {
    if (!_scrollController.hasClients) return;
    final scrolled = _scrollController.offset > 36;
    if (scrolled != _isScrolled) {
      setState(() {
        _isScrolled = scrolled;
      });
    }
  }

  /// Menyaring daftar wilayah secara ketat pada field `nama` (*case-insensitive*).
  List<KabKota> get _hasilPencarian {
    final query = _kataKunci.trim().toLowerCase();
    if (query.isEmpty) {
      return daftarKabKota;
    }
    return daftarKabKota
        .where((item) => item.nama.toLowerCase().contains(query))
        .toList();
  }

  /// Menghapus kata kunci pencarian dan melepaskan fokus agar Hero kembali tampil
  /// sesuai aturan *Hero Search Recovery* M4.
  void _resetPencarian() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _kataKunci = '';
      _isSearchFocused = false;
    });
  }

  /// Membuka halaman detail untuk kabupaten/kota yang dipilih.
  void _bukaDetail(KabKota item) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(kabKota: item),
      ),
    );
  }

  /// Menemukan entri Kabupaten Siak (id: 4) dari dataset resmi untuk Hero Card.
  KabKota get _kabupatenSiak {
    return daftarKabKota.firstWhere(
      (item) => item.id == 4,
      orElse: () => daftarKabKota.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasilPencarian;
    final sedangMencari = _kataKunci.trim().isNotEmpty;
    final tampilkanHero = !_isSearchFocused && !sedangMencari;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final isCompactViewport = viewportHeight < 700;

    return Scaffold(
      backgroundColor: AppColors.gading,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Masthead + Search Bar menempel (sticky) saat digulir
            _JelajahStickyHeader(
              jumlahWilayah: hasil.length,
              sedangMencari: sedangMencari,
              isScrolled: _isScrolled && !sedangMencari,
              isCompactViewport: isCompactViewport,
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              adaTeks: _kataKunci.isNotEmpty,
              onChanged: (value) {
                setState(() {
                  _kataKunci = value;
                });
              },
              onReset: _resetPencarian,
            ),

            // Area daftar wilayah atau empty state
            Expanded(
              child: hasil.isEmpty
                  ? _EmptySearchState(
                      kataKunci: _kataKunci.trim(),
                      onReset: _resetPencarian,
                    )
                  : sedangMencari
                      ? _buildSearchResultsList(hasil, isCompactViewport)
                      : _buildEditorialDirectoryList(
                          tampilkanHero: tampilkanHero,
                          isCompactViewport: isCompactViewport,
                        ),
            ),
          ],
        ),
      ),
    );
  }

  /// Membangun daftar hasil pencarian aktif dengan kartu lebar penuh (`ListView.builder`).
  Widget _buildSearchResultsList(List<KabKota> hasil, bool isCompactViewport) {
    // Item 0: meta hasil + tombol Reset; item 1..N: kartu hasil; item N+1: info singkat
    final totalItems = hasil.length + 2;

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Menampilkan ${hasil.length} hasil untuk "${_kataKunci.trim()}"',
                    style: const TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontSize: 13,
                      color: AppColors.secondaryInk,
                    ),
                  ),
                ),
                TextButton(
                  key: const Key('search_meta_reset_btn'),
                  onPressed: _resetPencarian,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.materialTeal,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text('Reset'),
                ),
              ],
            ),
          );
        }

        if (index <= hasil.length) {
          final item = hasil[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: KabKotaCard(
              kabKota: item,
              variant: KabKotaCardVariant.wideLeft,
              wideHeight: isCompactViewport ? 94 : 112,
              onTap: () => _bukaDetail(item),
            ),
          );
        }

        return const Padding(
          padding: EdgeInsets.only(top: 6),
          child: _InfoSearchNote(
            pesan:
                'Pencarian menyaring 12 kabupaten/kota berdasarkan nama wilayah '
                '(case-insensitive). Kata kunci tetap tersimpan saat membuka '
                'Detail atau berpindah tab.',
          ),
        );
      },
    );
  }

  /// Membangun direktori editorial 12 wilayah dengan ritme non-monoton (`ListView.builder`).
  Widget _buildEditorialDirectoryList({
    required bool tampilkanHero,
    required bool isCompactViewport,
  }) {
    final bands = _susunBandEditorial(daftarKabKota);
    // 0: Hero + PucukRebung (atau strip panduan fokus), 1: Tajuk Bagian,
    // 2..(bands.length + 1): Band kartu 12 wilayah, terakhir: Footer 3 baris M4 rev4
    final totalItems = bands.length + 3;

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        18,
        isCompactViewport ? 4 : 8,
        18,
        isCompactViewport ? 18 : 28,
      ),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (index == 0) {
          if (tampilkanHero) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroIstanaSiakCard(
                  siak: _kabupatenSiak,
                  height: isCompactViewport ? 88 : 206,
                  onTap: () => _bukaDetail(_kabupatenSiak),
                ),
                SizedBox(height: isCompactViewport ? 6 : 14),
                const PucukRebungDivider(),
                SizedBox(height: isCompactViewport ? 4 : 12),
              ],
            );
          }
          return const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: _InfoSearchNote(
              pesan:
                  'Ketik nama wilayah (tidak peka huruf besar/kecil) — '
                  'mis. siak, ro, kam.',
            ),
          );
        }

        if (index == 1) {
          return Padding(
            padding: EdgeInsets.only(bottom: isCompactViewport ? 8 : 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    'Jelajahi Wilayah',
                    style: AppTheme.editorialTitle(
                      fontSize: isCompactViewport ? 16.5 : 18.5,
                    ),
                  ),
                ),
                const Text(
                  '12 Kabupaten & Kota',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontSize: 12,
                    color: AppColors.secondaryInk,
                  ),
                ),
              ],
            ),
          );
        }

        final bandIndex = index - 2;
        if (bandIndex < bands.length) {
          final band = bands[bandIndex];
          return Padding(
            padding: EdgeInsets.only(bottom: isCompactViewport ? 8 : 12),
            child: _renderBand(band, isCompactViewport),
          );
        }

        return const _DirectoryEndFooter();
      },
    );
  }

  /// Menyusun daftar 12 wilayah ke dalam pola ritme editorial bergantian:
  /// Wide Kiri → Pasangan 2 Kolom → Wide Kanan → Pasangan 2 Kolom.
  List<_EditorialBand> _susunBandEditorial(List<KabKota> items) {
    final bands = <_EditorialBand>[];
    var i = 0;
    var wideCount = 0;

    while (i < items.length) {
      // Setiap grup 3 item: 1 kartu lebar + 2 kartu kompak berdampingan
      final variant = wideCount.isEven
          ? KabKotaCardVariant.wideLeft
          : KabKotaCardVariant.wideRight;
      bands.add(_EditorialBand.single(items[i], variant));
      wideCount++;
      i++;

      if (i < items.length) {
        if (i + 1 < items.length) {
          bands.add(_EditorialBand.pair(items[i], items[i + 1]));
          i += 2;
        } else {
          bands.add(
            _EditorialBand.single(items[i], KabKotaCardVariant.wideLeft),
          );
          i++;
        }
      }
    }
    return bands;
  }

  Widget _renderBand(_EditorialBand band, bool isCompactViewport) {
    if (band.second == null) {
      return KabKotaCard(
        kabKota: band.first,
        variant: band.singleVariant,
        wideHeight: isCompactViewport ? 96 : 108,
        onTap: () => _bukaDetail(band.first),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: KabKotaCard(
            kabKota: band.first,
            variant: KabKotaCardVariant.compact,
            compactImageHeight: isCompactViewport ? 48 : 102,
            onTap: () => _bukaDetail(band.first),
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: KabKotaCard(
            kabKota: band.second!,
            variant: KabKotaCardVariant.compact,
            compactImageHeight: isCompactViewport ? 48 : 102,
            onTap: () => _bukaDetail(band.second!),
          ),
        ),
      ],
    );
  }
}

/// Representasi satu baris ritme editorial (kartu tunggal lebar atau pasangan 2 kolom).
class _EditorialBand {
  final KabKota first;
  final KabKota? second;
  final KabKotaCardVariant singleVariant;

  const _EditorialBand.single(this.first, this.singleVariant) : second = null;

  const _EditorialBand.pair(this.first, this.second)
    : singleVariant = KabKotaCardVariant.compact;
}

/// Header masthead editorial + bilah pencarian yang berubah ringkas saat daftar digulir.
class _JelajahStickyHeader extends StatelessWidget {
  final int jumlahWilayah;
  final bool sedangMencari;
  final bool isScrolled;
  final bool isCompactViewport;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final bool adaTeks;
  final ValueChanged<String> onChanged;
  final VoidCallback onReset;

  const _JelajahStickyHeader({
    required this.jumlahWilayah,
    required this.sedangMencari,
    required this.isScrolled,
    required this.isCompactViewport,
    required this.searchController,
    required this.searchFocusNode,
    required this.adaTeks,
    required this.onChanged,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final isKosong = jumlahWilayah == 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.gading,
        border: isScrolled
            ? const Border(bottom: BorderSide(color: AppColors.hairline))
            : null,
        boxShadow: isScrolled
            ? [
                BoxShadow(
                  color: AppColors.charcoal.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      padding: EdgeInsets.fromLTRB(
        18,
        isScrolled ? 8 : (isCompactViewport ? 6 : 12),
        18,
        isScrolled ? 10 : (isCompactViewport ? 8 : 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isScrolled && !isCompactViewport)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          'PROVINSI RIAU',
                          style: AppTheme.overline(
                            color: AppColors.materialTeal,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                    Text(
                      'Jelajah Riau',
                      style: AppTheme.editorialTitle(
                        fontSize: isScrolled
                            ? 20
                            : (isCompactViewport ? 22 : 28),
                        height: 1.15,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isKosong
                      ? AppColors.emptyPillSurface
                      : AppColors.tealContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$jumlahWilayah Wilayah',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isKosong
                        ? AppColors.secondaryInk
                        : AppColors.onTealContainer,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isCompactViewport ? 8 : 12),
          // Bilah pencarian editorial Material 3 (tinggi >= 48 dp)
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.charcoal.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: searchController,
              focusNode: searchFocusNode,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontSize: 14,
                color: AppColors.charcoal,
              ),
              decoration: InputDecoration(
                hintText: 'Cari kabupaten atau kota...',
                hintStyle: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontSize: 14,
                  color: AppColors.secondaryInk,
                ),
                filled: true,
                fillColor: AppColors.cardSurface,
                constraints: const BoxConstraints(minHeight: 50),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 22,
                  color: AppColors.materialTeal,
                ),
                suffixIcon: adaTeks
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onPressed: onReset,
                        icon: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.emptyPillSurface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: AppColors.charcoal,
                          ),
                        ),
                      )
                    : null,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AppColors.hairline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(
                    color: AppColors.materialTeal,
                    width: 2,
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

/// Kartu Hero destinasi unggulan **Istana Siak Sri Indrapura** dengan foto asli terverifikasi.
class _HeroIstanaSiakCard extends StatelessWidget {
  final KabKota siak;
  final double height;
  final VoidCallback onTap;

  const _HeroIstanaSiakCard({
    required this.siak,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final photoMeta = fotoUntukKabKota(siak.id);
    final isCompact = height < 140;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.14),
            blurRadius: 22,
            spreadRadius: -4,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        key: const Key('hero_istana_siak_card'),
        color: AppColors.riauForest,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photoMeta != null)
                  Image.asset(
                    photoMeta.assetPath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: AppColors.riauForest),
                  ),
                // Scrim tunggal berbasis Riau Forest demi keterbacaan teks AAA
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.charcoal.withValues(alpha: 0.08),
                        AppColors.riauForest.withValues(alpha: 0.20),
                        AppColors.charcoal.withValues(alpha: 0.86),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
                // Tag solid Melayu Maroon (tanpa glassmorphism)
                if (!isCompact)
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.melayuMaroon,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'WARISAN SIAK',
                        style: AppTheme.overline(
                          color: AppColors.gading,
                          letterSpacing: 1.3,
                        ),
                      ),
                    ),
                  ),
                // Judul editorial, keterangan lokasi faktual, dan tombol CTA bulat
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: isCompact ? 10 : 14,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Istana Siak Sri Indrapura',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.editorialTitle(
                                fontSize: isCompact ? 17 : 21,
                                color: AppColors.gading,
                                height: 1.2,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${siak.namaLengkap} · Ibu Kota ${siak.ibukota}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontSize: 12,
                                color: AppColors.gading.withValues(alpha: 0.90),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.cardSurface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_right,
                          size: 22,
                          color: AppColors.materialTeal,
                        ),
                      ),
                    ],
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

/// Strip catatan pencarian tenang (M4-04 / M4-05).
class _InfoSearchNote extends StatelessWidget {
  final String pesan;

  const _InfoSearchNote({required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.navBarSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Text(
        pesan,
        style: const TextStyle(
          fontFamily: AppTheme.uiFontFamily,
          fontSize: 12.5,
          height: 1.45,
          color: AppColors.secondaryInk,
        ),
      ),
    );
  }
}

/// Footer akhir direktori 12 wilayah sesuai revisi final M4 `rev4`.
/// Tepat 3 baris, selalu tampil, tanpa divider dan tanpa expand/collapse.
class _DirectoryEndFooter extends StatelessWidget {
  const _DirectoryEndFooter();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 18, bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '12 Kabupaten & Kota di Riau',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontSize: 11.5,
              height: 1.35,
              fontWeight: FontWeight.w700,
              color: AppColors.secondaryInk,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Foto Dokumentasi · Wikimedia Commons',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontSize: 10,
              height: 1.35,
              fontWeight: FontWeight.w400,
              color: AppColors.secondaryInk,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '© 2026 · @ardhycrjr24 · Anak Terubuk Dev',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontSize: 9,
              height: 1.35,
              fontWeight: FontWeight.w400,
              color: AppColors.developerCreditInk,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan kosong aman saat pencarian tidak menemukan kecocokan (M4-06).
class _EmptySearchState extends StatelessWidget {
  final String kataKunci;
  final VoidCallback onReset;

  const _EmptySearchState({
    required this.kataKunci,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.tealContainer.withValues(alpha: 0.65),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.materialTeal.withValues(alpha: 0.20),
                ),
              ),
              child: const Icon(
                Icons.search,
                size: 32,
                color: AppColors.materialTeal,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Tidak ditemukan',
              textAlign: TextAlign.center,
              style: AppTheme.editorialTitle(fontSize: 22),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada kabupaten atau kota yang cocok dengan pencarian '
              '"$kataKunci". Coba kata kunci lain seperti Siak, Rokan, atau Kampar.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontSize: 13.5,
                height: 1.5,
                color: AppColors.secondaryInk,
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton(
              onPressed: onReset,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(168, 48),
                foregroundColor: AppColors.materialTeal,
                side: const BorderSide(
                  color: AppColors.materialTeal,
                  width: 1.5,
                ),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                textStyle: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Reset pencarian'),
            ),
          ],
        ),
      ),
    );
  }
}
