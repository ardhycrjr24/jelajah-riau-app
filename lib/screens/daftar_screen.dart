// lib/screens/daftar_screen.dart
// Layar Jelajah 12 kabupaten/kota Provinsi Riau — Jelajah Riau V4 Concept B
// (*Modern Cultural Atlas* Halaman 3 + *Button & Interaction Refinement* Halaman 5).
// Mempertahankan `setState`, pencarian case-insensitive pada field `nama`,
// filter 3 koridor geografis-editorial, `ListView.builder`, dan navigasi Detail.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/kab_kota_data.dart';
import '../data/kab_kota_koridor.dart';
import '../data/kab_kota_photos.dart';
import '../models/kab_kota.dart';
import '../theme/app_theme.dart';
import '../utils/responsive_layout.dart';
import '../widgets/atlas_buttons.dart';
import '../widgets/home/desktop_home_layout.dart';
import '../widgets/home/tablet_home_layout.dart';
import '../widgets/kab_kota_card.dart';
import '../widgets/kecamatan/kecamatan_explorer_banner.dart';
import '../widgets/pucuk_rebung_divider.dart';
import 'detail_screen.dart';
import 'kecamatan_explorer_screen.dart';

/// Layar utama Jelajah (P8) dengan struktur Concept B (*Modern Cultural Atlas*):
/// 1) Kanopi Hijau Tua `#174C3C` ber-frieze *Pucuk Rebung* emas `#D6A84B`,
///    identitas Jelajah Riau, jumlah wilayah, dan Search Bar terintegrasi filter 3 Koridor.
/// 2) Hero *Lengkung Serambi* Istana Siak (`id: 4` dari `daftarKabKota`) + tertiary CTA.
/// 3) Sorotan Budaya & Sungai (Kuantan Singingi `id: 9`, Bengkalis `id: 3`, Pekanbaru `id: 1`).
/// 4) Direktori 12 kabupaten/kota dalam 3 koridor geografis-editorial dengan `Key('koridor_item_${id}')`.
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
  KoridorRiau? _koridorTerpilih;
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

  /// Menyaring daftar wilayah secara ketat pada field `nama` (*case-insensitive*)
  /// dan mengombinasikannya dengan filter koridor geografis jika aktif.
  List<KabKota> get _hasilPencarian {
    final query = _kataKunci.trim().toLowerCase();
    return daftarKabKota.where((item) {
      final cocokKoridor =
          _koridorTerpilih == null ||
          koridorUntukKabKota(item.id) == _koridorTerpilih;
      final cocokNama =
          query.isEmpty || item.nama.toLowerCase().contains(query);
      return cocokKoridor && cocokNama;
    }).toList();
  }

  /// Menghapus kata kunci pencarian, mengatur ulang filter koridor, dan melepaskan fokus
  /// agar Hero *Lengkung Serambi* kembali tampil penuh.
  void _resetPencarianDanFilter() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _kataKunci = '';
      _koridorTerpilih = null;
      _isSearchFocused = false;
    });
  }

  /// Menghapus hanya teks pencarian (dipakai tombol `×` pada kolom cari).
  void _hapusTeksPencarian() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _kataKunci = '';
      _isSearchFocused = false;
    });
  }

  /// Membuka lembar pilihan filter 3 koridor geografis-editorial berbasis `setState`.
  Future<void> _bukaPemilihKoridor() async {
    _searchFocusNode.unfocus();
    final pilihan = await showModalBottomSheet<({KoridorRiau? koridor})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ConceptBColors.warmWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return _KoridorFilterSheet(koridorAktif: _koridorTerpilih);
      },
    );

    if (!mounted || pilihan == null) return;
    setState(() {
      _koridorTerpilih = pilihan.koridor;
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

  void _bukaKecamatanExplorer() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const KecamatanExplorerScreen(),
      ),
    );
  }

  KabKota _ambilWilayah(int id) {
    return daftarKabKota.firstWhere(
      (item) => item.id == id,
      orElse: () => daftarKabKota.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasilPencarian;
    final sedangMencari = _kataKunci.trim().isNotEmpty;
    final adaFilterKoridor = _koridorTerpilih != null;
    final modeSaringAktif = sedangMencari || adaFilterKoridor;
    final tampilkanHero = !_isSearchFocused && !modeSaringAktif;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final viewportClass = ResponsiveLayout.of(context);
    final isCompactViewport = viewportHeight < 700;

    if (viewportClass == ViewportClass.desktop) {
      return Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: DesktopHomeLayout(
          scrollController: _scrollController,
          searchController: _searchController,
          searchFocusNode: _searchFocusNode,
          kataKunci: _kataKunci,
          koridorTerpilih: _koridorTerpilih,
          hasilPencarian: hasil,
          siak: _ambilWilayah(4),
          kuansing: _ambilWilayah(9),
          bengkalis: _ambilWilayah(3),
          pekanbaru: _ambilWilayah(1),
          onSearchChanged: (value) {
            setState(() {
              _kataKunci = value;
            });
          },
          onClearSearchText: _hapusTeksPencarian,
          onSelectKoridor: (koridor) {
            setState(() {
              _koridorTerpilih = koridor;
            });
          },
          onResetAll: _resetPencarianDanFilter,
          onOpenDetail: _bukaDetail,
          onOpenKecamatanExplorer: _bukaKecamatanExplorer,
        ),
      );
    }

    if (viewportClass == ViewportClass.tablet) {
      return Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: TabletHomeLayout(
          scrollController: _scrollController,
          searchController: _searchController,
          searchFocusNode: _searchFocusNode,
          kataKunci: _kataKunci,
          koridorTerpilih: _koridorTerpilih,
          hasilPencarian: hasil,
          siak: _ambilWilayah(4),
          kuansing: _ambilWilayah(9),
          bengkalis: _ambilWilayah(3),
          pekanbaru: _ambilWilayah(1),
          onSearchChanged: (value) {
            setState(() {
              _kataKunci = value;
            });
          },
          onClearSearchText: _hapusTeksPencarian,
          onSelectKoridor: (koridor) {
            setState(() {
              _koridorTerpilih = koridor;
            });
          },
          onResetAll: _resetPencarianDanFilter,
          onOpenDetail: _bukaDetail,
          onOpenKecamatanExplorer: _bukaKecamatanExplorer,
        ),
      );
    }

    // Mobile (< 600 px): pertahankan persis pengalaman mobile-first Concept B.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: ConceptBColors.ivoryBg,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kanopi Hijau Tua Concept B + Frieze Pucuk Rebung + Search & Filter 3 Koridor
            _AtlasCanopyHeader(
              jumlahWilayah: hasil.length,
              isScrolled: _isScrolled && !modeSaringAktif,
              isCompactViewport: isCompactViewport,
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              adaTeks: _kataKunci.isNotEmpty,
              koridorAktif: _koridorTerpilih,
              onChanged: (value) {
                setState(() {
                  _kataKunci = value;
                });
              },
              onClearText: _hapusTeksPencarian,
              onOpenKoridorFilter: _bukaPemilihKoridor,
            ),

            // Konten direktori atlas atau hasil pencarian/filter atau empty state
            Expanded(
              child: hasil.isEmpty
                  ? _EmptySearchState(
                      kataKunci: _kataKunci.trim(),
                      koridorAktif: _koridorTerpilih,
                      onReset: _resetPencarianDanFilter,
                    )
                  : modeSaringAktif
                      ? _buildFilteredResultsList(
                          hasil: hasil,
                          sedangMencari: sedangMencari,
                          koridorAktif: _koridorTerpilih,
                          isCompactViewport: isCompactViewport,
                        )
                      : _buildCulturalAtlasDirectory(
                          tampilkanHero: tampilkanHero,
                          isCompactViewport: isCompactViewport,
                        ),
            ),
          ],
        ),
      ),
    );
  }

  /// Membangun daftar hasil ketika pencarian teks dan/atau filter koridor aktif.
  Widget _buildFilteredResultsList({
    required List<KabKota> hasil,
    required bool sedangMencari,
    required KoridorRiau? koridorAktif,
    required bool isCompactViewport,
  }) {
    final totalItems = hasil.length + 2;
    final String ringkasanHasil;
    if (sedangMencari && koridorAktif != null) {
      ringkasanHasil =
          'Menampilkan ${hasil.length} hasil "${_kataKunci.trim()}" · ${koridorAktif.judul}';
    } else if (sedangMencari) {
      ringkasanHasil =
          'Menampilkan ${hasil.length} hasil untuk "${_kataKunci.trim()}"';
    } else {
      ringkasanHasil =
          'Koridor ${koridorAktif!.kodeRomawi}: ${koridorAktif.judul} (${hasil.length} Wilayah)';
    }

    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        20,
        isCompactViewport ? 12 : 16,
        20,
        (isCompactViewport ? 20 : 28) + bottomSafe,
      ),
      itemCount: totalItems,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    ringkasanHasil,
                    style: const TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: ['Roboto'],
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ConceptBColors.mutedBrownInkAA,
                    ),
                  ),
                ),
                TextButton(
                  key: const Key('search_meta_reset_btn'),
                  onPressed: _resetPencarianDanFilter,
                  style: TextButton.styleFrom(
                    foregroundColor: ConceptBColors.maroonMelayu,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: ['Roboto'],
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
              key: Key('koridor_item_${item.id}'),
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
                '(case-insensitive) dan dapat dipadukan dengan filter 3 koridor geografis.',
          ),
        );
      },
    );
  }

  /// Membangun beranda utama Concept B (*Modern Cultural Atlas*):
  /// Hero *Lengkung Serambi* Siak → Sorotan Budaya & Sungai → Direktori 3 Koridor → Footer.
  Widget _buildCulturalAtlasDirectory({
    required bool tampilkanHero,
    required bool isCompactViewport,
  }) {
    final siak = _ambilWilayah(4);
    final kuansing = _ambilWilayah(9);
    final bengkalis = _ambilWilayah(3);
    final pekanbaru = _ambilWilayah(1);

    final sections = <Widget>[
      if (tampilkanHero) ...[
        _SerambiArchSiakHero(
          siak: siak,
          isCompactViewport: isCompactViewport,
          onTap: () => _bukaDetail(siak),
        ),
        SizedBox(height: isCompactViewport ? 16 : 26),
        _AtlasHighlightsSection(
          kuansing: kuansing,
          bengkalis: bengkalis,
          pekanbaru: pekanbaru,
          onOpenDetail: _bukaDetail,
        ),
        SizedBox(height: isCompactViewport ? 18 : 30),
      ] else
        const Padding(
          padding: EdgeInsets.only(bottom: 18),
          child: _InfoSearchNote(
            pesan:
                'Ketik nama wilayah (tidak peka huruf besar/kecil) — '
                'mis. siak, ro, kam — atau pilih salah satu dari 3 koridor.',
          ),
        ),

      // Tajuk Direktori 3 Koridor Geografis
      Padding(
        padding: EdgeInsets.only(bottom: isCompactViewport ? 12 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PETA RANTAU · 3 KORIDOR GEOGRAFIS RIAU',
              style: AppTheme.overline(
                color: ConceptBColors.maroonMelayu,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '12 Kabupaten & Kota menurut Bentang Alam',
              style: AppTheme.editorialTitle(
                fontSize: isCompactViewport ? 18 : 21,
                height: 1.22,
                color: ConceptBColors.cokelatArang,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Pengelompokan geografis-editorial UI untuk penjelajahan wilayah Riau.',
              style: TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 11.5,
                height: 1.4,
                color: ConceptBColors.mutedBrownInkAA,
              ),
            ),
          ],
        ),
      ),

      // Tiga grup koridor geografis yang memuat tepat seluruh 12 wilayah
      for (final koridor in KoridorRiau.values)
        Padding(
          padding: EdgeInsets.only(bottom: isCompactViewport ? 14 : 22),
          child: _CorridorDirectoryGroup(
            koridor: koridor,
            wilayah: wilayahDalamKoridor(daftarKabKota, koridor),
            onOpenDetail: _bukaDetail,
          ),
        ),

      // Pintu masuk Kecamatan Explorer (di akhir direktori agar posisi koridor_item_1 mobile tetap utuh)
      Padding(
        padding: EdgeInsets.only(bottom: isCompactViewport ? 14 : 20),
        child: KecamatanExplorerBanner(
          buttonKey: const Key('open_kecamatan_explorer_btn'),
          compact: true,
          onTap: _bukaKecamatanExplorer,
        ),
      ),

      // Footer 3 baris konsisten
      const _DirectoryEndFooter(),
    ];

    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        20,
        isCompactViewport ? 12 : 22,
        20,
        (isCompactViewport ? 22 : 30) + bottomSafe,
      ),
      itemCount: sections.length,
      itemBuilder: (context, index) => sections[index],
    );
  }
}

/// Kanopi Hijau Tua Melayu (`#174C3C`) dengan frieze *Pucuk Rebung* Emas Songket,
/// identitas Jelajah Riau, lencana jumlah wilayah, dan Search Bar + Filter `"3 Koridor"`.
class _AtlasCanopyHeader extends StatelessWidget {
  final int jumlahWilayah;
  final bool isScrolled;
  final bool isCompactViewport;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final bool adaTeks;
  final KoridorRiau? koridorAktif;
  final ValueChanged<String> onChanged;
  final VoidCallback onClearText;
  final VoidCallback onOpenKoridorFilter;

  const _AtlasCanopyHeader({
    required this.jumlahWilayah,
    required this.isScrolled,
    required this.isCompactViewport,
    required this.searchController,
    required this.searchFocusNode,
    required this.adaTeks,
    required this.koridorAktif,
    required this.onChanged,
    required this.onClearText,
    required this.onOpenKoridorFilter,
  });

  @override
  Widget build(BuildContext context) {
    final isKosong = jumlahWilayah == 0;
    final adaFilter = koridorAktif != null;
    final labelFilter = adaFilter ? koridorAktif!.labelSingkat : '3 Koridor';

    return ColoredBox(
      color: ConceptBColors.hijauTua,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                isScrolled ? 10 : (isCompactViewport ? 8 : 14),
                20,
                isScrolled ? 12 : (isCompactViewport ? 10 : 16),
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
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  'ATLAS BUDAYA · PROVINSI RIAU',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTheme.overline(
                                    color: ConceptBColors.warmSand,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              ),
                            Text(
                              'Jelajah Riau',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.editorialTitle(
                                fontSize: isScrolled
                                    ? 21
                                    : (isCompactViewport ? 22 : 28),
                                height: 1.15,
                                letterSpacing: -0.3,
                                color: ConceptBColors.warmWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isKosong
                              ? ConceptBColors.cokelatArang
                              : ConceptBColors.maroonMelayu,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const BintangSongketMark(size: 13),
                            const SizedBox(width: 6),
                            Text(
                              '$jumlahWilayah Wilayah',
                              style: const TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontFamilyFallback: ['Roboto'],
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: ConceptBColors.warmWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isCompactViewport ? 10 : 16),

                  // Search Bar terpadu (H 48dp, R 10dp) dengan kontrol filter "3 Koridor" (R 6dp)
                  Container(
                    constraints: const BoxConstraints(
                      minHeight: ConceptBMetrics.buttonHeight,
                    ),
                    decoration: BoxDecoration(
                      color: ConceptBColors.warmWhite,
                      borderRadius: BorderRadius.circular(
                        ConceptBMetrics.controlRadius,
                      ),
                      border: Border.all(
                        color: searchFocusNode.hasFocus
                            ? ConceptBColors.emasSongket
                            : ConceptBColors.hairlineRule,
                        width: searchFocusNode.hasFocus ? 1.8 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: searchFocusNode.hasFocus
                              ? ConceptBColors.maroonMelayu
                              : ConceptBColors.hijauTua,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            focusNode: searchFocusNode,
                            textInputAction: TextInputAction.search,
                            onChanged: onChanged,
                            style: const TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 13.5,
                              color: ConceptBColors.cokelatArang,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Cari kabupaten atau kota...',
                              hintStyle: TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontFamilyFallback: ['Roboto'],
                                fontSize: 13,
                                color: ConceptBColors.mutedBrownInkAA,
                              ),
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 13,
                              ),
                            ),
                          ),
                        ),
                        if (adaTeks)
                          SizedBox(
                            width: 40,
                            height: 44,
                            child: IconButton(
                              tooltip: 'Hapus pencarian',
                              padding: EdgeInsets.zero,
                              onPressed: onClearText,
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: ConceptBColors.cokelatArang,
                              ),
                            ),
                          ),
                        Container(
                          width: 1,
                          height: 24,
                          color: ConceptBColors.hairlineRule,
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const Key('koridor_filter_btn'),
                            onTap: onOpenKoridorFilter,
                            borderRadius: BorderRadius.circular(
                              ConceptBMetrics.controlRadius,
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: ConceptBMetrics.minTouchTarget,
                                minWidth: ConceptBMetrics.minTouchTarget,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 5,
                                ),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 38,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: adaFilter
                                        ? ConceptBColors.maroonTint
                                        : ConceptBColors.hijauTint,
                                    borderRadius: BorderRadius.circular(
                                      ConceptBMetrics.controlInnerRadius,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.tune_rounded,
                                        size: 15,
                                        color: adaFilter
                                            ? ConceptBColors.maroonMelayu
                                            : ConceptBColors.hijauTua,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        labelFilter,
                                        style: TextStyle(
                                          fontFamily: AppTheme.uiFontFamily,
                                          fontFamilyFallback: const ['Roboto'],
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: adaFilter
                                              ? ConceptBColors.maroonMelayu
                                              : ConceptBColors.hijauTua,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 16,
                                        color: adaFilter
                                            ? ConceptBColors.maroonMelayu
                                            : ConceptBColors.hijauTua,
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
                  ),
                ],
              ),
            ),
            const PucukRebungFrieze(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Pembuka unggulan Concept B: foto Istana Siak dalam bingkai *Lengkung Serambi*
/// (`[86, 86, 6, 6]`, keyline Emas Songket `1.5dp`) berdampingan dengan kolom
/// koordinat dan aksi tersier `"Buka lembar atlas"`. Adaptif untuk layar sempit.
class _SerambiArchSiakHero extends StatelessWidget {
  final KabKota siak;
  final bool isCompactViewport;
  final VoidCallback onTap;

  const _SerambiArchSiakHero({
    required this.siak,
    required this.isCompactViewport,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final photoMeta = fotoUntukKabKota(siak.id);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < 312 || textScale > 1.35;
        final archWidth = stackVertically
            ? double.infinity
            : (constraints.maxWidth * 0.45).clamp(132.0, 172.0);
        final archHeight = stackVertically
            ? 172.0
            : (isCompactViewport ? 168.0 : 210.0);

        final archPhoto = Container(
          width: archWidth,
          height: archHeight,
          decoration: BoxDecoration(
            color: ConceptBColors.hijauTua,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(86),
              topRight: Radius.circular(86),
              bottomLeft: Radius.circular(6),
              bottomRight: Radius.circular(6),
            ),
            border: Border.all(
              color: ConceptBColors.emasSongket,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: photoMeta != null
              ? Image.asset(
                  photoMeta.assetPath,
                  fit: BoxFit.cover,
                  alignment: photoMeta.alignment,
                  errorBuilder: (_, _, _) =>
                      const ColoredBox(color: ConceptBColors.hijauTua),
                )
              : const ColoredBox(color: ConceptBColors.hijauTua),
        );

        final specColumn = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${formatLintangSingkat(siak.lat)} · ${formatBujurSingkat(siak.lon)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.overline(
                color: ConceptBColors.hijauTua,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: ConceptBColors.maroonMelayu,
                borderRadius: BorderRadius.circular(
                  ConceptBMetrics.controlInnerRadius,
                ),
              ),
              child: Text(
                'PUSAT KESULTANAN',
                style: AppTheme.overline(
                  color: ConceptBColors.warmWhite,
                  letterSpacing: 0.9,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              siak.namaLengkap,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.editorialTitle(
                fontSize: isCompactViewport ? 19 : 22,
                height: 1.18,
                color: ConceptBColors.cokelatArang,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              photoMeta?.namaDestinasi ?? 'Istana Siak Sri Indrapura',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ConceptBColors.hijauTua,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Ibu Kota ${siak.ibukota}. ${siak.deskripsi}',
              maxLines: isCompactViewport ? 2 : 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 12,
                height: 1.45,
                color: ConceptBColors.mutedBrownInkAA,
              ),
            ),
            const SizedBox(height: 6),
            AtlasTertiaryButton(
              key: const Key('hero_buka_atlas_btn'),
              label: 'Buka lembar atlas',
              onPressed: onTap,
            ),
          ],
        );

        return Material(
          key: const Key('hero_istana_siak_card'),
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
            splashColor: ConceptBColors.maroonTint,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: stackVertically
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        archPhoto,
                        const SizedBox(height: 16),
                        specColumn,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        archPhoto,
                        const SizedBox(width: 18),
                        Expanded(child: specColumn),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// Sorotan Budaya & Sungai Concept B (multi-format, tanpa grid kartu seragam):
/// 1) Strip panorama sungai ber-spine Marun 6dp (Kuantan Singingi — Pacu Jalur).
/// 2) Belahan asimetris 58%/42% (foto setengah lengkung Bengkalis + blok budaya Marun Pekanbaru).
class _AtlasHighlightsSection extends StatelessWidget {
  final KabKota kuansing;
  final KabKota bengkalis;
  final KabKota pekanbaru;
  final ValueChanged<KabKota> onOpenDetail;

  const _AtlasHighlightsSection({
    required this.kuansing,
    required this.bengkalis,
    required this.pekanbaru,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final kuansingPhoto = fotoUntukKabKota(kuansing.id);
    final bengkalisPhoto = fotoUntukKabKota(bengkalis.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'SOROTAN BUDAYA & SUNGAI',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.overline(
                  color: ConceptBColors.hijauTua,
                  letterSpacing: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'KORIDOR HULU',
              style: AppTheme.overline(
                color: ConceptBColors.maroonMelayu,
                letterSpacing: 0.9,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 1. Strip Panorama Sungai — Kuantan Singingi (spine Marun 6dp)
        Material(
          key: const Key('sorotan_kuansing_strip'),
          color: ConceptBColors.warmWhite,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            side: BorderSide(color: ConceptBColors.hairlineRule),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onOpenDetail(kuansing),
            splashColor: ConceptBColors.maroonTint,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final photoW = (constraints.maxWidth * 0.38).clamp(108.0, 146.0);
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 6,
                        color: ConceptBColors.maroonMelayu,
                      ),
                      SizedBox(
                        width: photoW,
                        child: kuansingPhoto != null
                            ? Image.asset(
                                kuansingPhoto.assetPath,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const ColoredBox(
                                  color: ConceptBColors.hijauTua,
                                ),
                              )
                            : const ColoredBox(color: ConceptBColors.hijauTua),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'SUNGAI KUANTAN · ${formatLintangSingkat(kuansing.lat)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.overline(
                                  color: ConceptBColors.hijauTua,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                kuansing.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.editorialTitle(
                                  fontSize: 17,
                                  height: 1.2,
                                  color: ConceptBColors.cokelatArang,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                kuansing.deskripsi,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 12,
                                  height: 1.42,
                                  color: ConceptBColors.mutedBrownInkAA,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 2. Belahan Asimetris 58% / 42% (Bengkalis setengah lengkung + Pekanbaru Marun)
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1.0);
            final stackNarrow = constraints.maxWidth < 312 || textScale > 1.35;

            final bengkalisTile = Material(
              key: const Key('sorotan_bengkalis_tile'),
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onOpenDetail(bengkalis),
                borderRadius: BorderRadius.circular(
                  ConceptBMetrics.controlRadius,
                ),
                splashColor: ConceptBColors.maroonTint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(44),
                        topRight: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                        bottomLeft: Radius.circular(4),
                      ),
                      child: SizedBox(
                        height: 124,
                        width: double.infinity,
                        child: bengkalisPhoto != null
                            ? Image.asset(
                                bengkalisPhoto.assetPath,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const ColoredBox(
                                  color: ConceptBColors.hijauTua,
                                ),
                              )
                            : const ColoredBox(color: ConceptBColors.hijauTua),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${formatLintangSingkat(bengkalis.lat)} · SELAT MALAKA',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.overline(
                        color: ConceptBColors.hijauTua,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bengkalis.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.editorialTitle(
                        fontSize: 17,
                        height: 1.2,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                  ],
                ),
              ),
            );

            final pekanbaruTile = Material(
              key: const Key('sorotan_pekanbaru_tile'),
              color: ConceptBColors.maroonMelayu,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(22),
                bottomRight: Radius.circular(4),
                bottomLeft: Radius.circular(4),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onOpenDetail(pekanbaru),
                splashColor: ConceptBColors.maroonPressed,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const BintangSongketMark(size: 16),
                      const SizedBox(height: 10),
                      Text(
                        '${formatLintangSingkat(pekanbaru.lat)} · IBU KOTA',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.overline(
                          color: ConceptBColors.ivoryBg,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        pekanbaru.namaLengkap,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.editorialTitle(
                          fontSize: 18,
                          height: 1.2,
                          color: ConceptBColors.warmWhite,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pekanbaru.deskripsi,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 11.5,
                          height: 1.44,
                          color: ConceptBColors.ivoryBg,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Buka',
                            style: TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: ConceptBColors.warmWhite,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: ConceptBColors.warmWhite,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );

            if (stackNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  bengkalisTile,
                  const SizedBox(height: 16),
                  pekanbaruTile,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 56, child: bengkalisTile),
                const SizedBox(width: 14),
                Expanded(flex: 44, child: pekanbaruTile),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Satu grup direktori koridor geografis (pita tajuk Hijau Tua + baris wilayah).
class _CorridorDirectoryGroup extends StatelessWidget {
  final KoridorRiau koridor;
  final List<KabKota> wilayah;
  final ValueChanged<KabKota> onOpenDetail;

  const _CorridorDirectoryGroup({
    required this.koridor,
    required this.wilayah,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: Key('koridor_header_${koridor.name}'),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: const BoxDecoration(
            color: ConceptBColors.hijauTua,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  koridor.judulKapital,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.overline(
                    color: ConceptBColors.warmWhite,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${wilayah.length} WILAYAH',
                style: AppTheme.overline(
                  color: ConceptBColors.ivoryBg,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
        for (var i = 0; i < wilayah.length; i++)
          KabKotaCard(
            key: Key('koridor_item_${wilayah[i].id}'),
            kabKota: wilayah[i],
            variant: KabKotaCardVariant.atlasRow,
            isLastInGroup: i == wilayah.length - 1,
            onTap: () => onOpenDetail(wilayah[i]),
          ),
      ],
    );
  }
}

/// Lembar modal pemilih filter 3 koridor geografis-editorial (state lokal `setState`).
class _KoridorFilterSheet extends StatelessWidget {
  final KoridorRiau? koridorAktif;

  const _KoridorFilterSheet({required this.koridorAktif});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: ConceptBColors.hairlineRule,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'FILTER KORIDOR GEOGRAFIS',
              style: AppTheme.overline(
                color: ConceptBColors.maroonMelayu,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Jelajahi menurut Bentang Alam',
              style: AppTheme.editorialTitle(
                fontSize: 20,
                color: ConceptBColors.cokelatArang,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pengelompokan geografis-editorial UI (bukan pembagian administratif resmi).',
              style: TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 12,
                color: ConceptBColors.mutedBrownInkAA,
              ),
            ),
            const SizedBox(height: 14),
            _KoridorOptionTile(
              tileKey: const Key('koridor_opt_semua'),
              judul: 'Semua Koridor',
              subjudul: 'Tampilkan seluruh 12 kabupaten & kota di Provinsi Riau',
              jumlah: daftarKabKota.length,
              terpilih: koridorAktif == null,
              onTap: () => Navigator.pop(context, (koridor: null)),
            ),
            const SizedBox(height: 8),
            for (final koridor in KoridorRiau.values) ...[
              _KoridorOptionTile(
                tileKey: Key('koridor_opt_${koridor.name}'),
                judul: '${koridor.kodeRomawi} · ${koridor.judul}',
                subjudul: koridor.deskripsi,
                jumlah: wilayahDalamKoridor(daftarKabKota, koridor).length,
                terpilih: koridorAktif == koridor,
                onTap: () => Navigator.pop(context, (koridor: koridor)),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _KoridorOptionTile extends StatelessWidget {
  final Key tileKey;
  final String judul;
  final String subjudul;
  final int jumlah;
  final bool terpilih;
  final VoidCallback onTap;

  const _KoridorOptionTile({
    required this.tileKey,
    required this.judul,
    required this.subjudul,
    required this.jumlah,
    required this.terpilih,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: terpilih ? ConceptBColors.maroonTint : ConceptBColors.ivoryBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
        side: BorderSide(
          color: terpilih
              ? ConceptBColors.maroonMelayu
              : ConceptBColors.hairlineRule,
          width: terpilih ? 1.5 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: tileKey,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: ConceptBMetrics.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        judul,
                        style: TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: const ['Roboto'],
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: terpilih
                              ? ConceptBColors.maroonMelayu
                              : ConceptBColors.cokelatArang,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subjudul,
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
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: terpilih
                        ? ConceptBColors.maroonMelayu
                        : ConceptBColors.hijauTua,
                    borderRadius: BorderRadius.circular(
                      ConceptBMetrics.controlInnerRadius,
                    ),
                  ),
                  child: Text(
                    '$jumlah',
                    style: const TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: ['Roboto'],
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: ConceptBColors.warmWhite,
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

/// Strip catatan pencarian tenang.
class _InfoSearchNote extends StatelessWidget {
  final String pesan;

  const _InfoSearchNote({required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: ConceptBColors.warmSand,
        borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      child: Text(
        pesan,
        style: const TextStyle(
          fontFamily: AppTheme.uiFontFamily,
          fontFamilyFallback: ['Roboto'],
          fontSize: 12.5,
          height: 1.45,
          color: ConceptBColors.mutedBrownInkAA,
        ),
      ),
    );
  }
}

/// Footer akhir direktori 12 wilayah (3 baris selalu tampil, tanpa divider).
class _DirectoryEndFooter extends StatelessWidget {
  const _DirectoryEndFooter();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 12, bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '12 Kabupaten & Kota di Riau',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11.5,
              height: 1.35,
              fontWeight: FontWeight.w700,
              color: ConceptBColors.cokelatArang,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Foto Dokumentasi · Wikimedia Commons',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11,
              height: 1.35,
              fontWeight: FontWeight.w400,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '© 2026 · @ardhycrjr24 · Anak Terubuk Dev',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 10.5,
              height: 1.35,
              fontWeight: FontWeight.w400,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan kosong aman saat pencarian / filter tidak menemukan kecocokan.
class _EmptySearchState extends StatelessWidget {
  final String kataKunci;
  final KoridorRiau? koridorAktif;
  final VoidCallback onReset;

  const _EmptySearchState({
    required this.kataKunci,
    required this.koridorAktif,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final konteksKoridor = koridorAktif != null
        ? ' pada Koridor ${koridorAktif!.judul}'
        : '';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: ConceptBColors.warmWhite,
            borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
            border: Border.all(color: ConceptBColors.hairlineRule),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: ConceptBColors.hijauTint,
                  borderRadius: BorderRadius.circular(
                    ConceptBMetrics.controlRadius,
                  ),
                  border: Border.all(color: ConceptBColors.hairlineRule),
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  size: 28,
                  color: ConceptBColors.hijauTua,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Tidak ditemukan',
                textAlign: TextAlign.center,
                style: AppTheme.editorialTitle(
                  fontSize: 22,
                  color: ConceptBColors.cokelatArang,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tidak ada kabupaten atau kota yang cocok dengan pencarian '
                '"$kataKunci"$konteksKoridor. Coba kata kunci lain seperti Siak, Rokan, atau Kampar.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 13,
                  height: 1.5,
                  color: ConceptBColors.mutedBrownInkAA,
                ),
              ),
              const SizedBox(height: 20),
              AtlasSecondaryButton(
                label: 'Reset pencarian',
                leadingIcon: Icons.refresh_rounded,
                onPressed: onReset,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
