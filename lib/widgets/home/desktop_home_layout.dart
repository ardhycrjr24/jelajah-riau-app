// lib/widgets/home/desktop_home_layout.dart
// Pengalaman Homepage khusus Desktop Web (>= 1024 px: Laptop 1366, Desktop 1440,
// Desktop besar 1920) — komposisi majalah perjalanan editorial Melayu Lancang Kuning:
// 1) Hero editorial lebar 2 kolom (narasi + search terintegrasi + filter koridor inline | foto dominan Istana Siak).
// 2) Sorotan Budaya & Sungai dengan bento asimetris 2 kolom (Kuansing dominan kiri | Bengkalis & Pekanbaru kanan).
// 3) Direktori 12 kabupaten/kota dalam grid multi-kolom (3 kolom di 1366/1440, 4 kolom di 1920) berfoto editorial.
// 4) Footer website editorial horizontal terstruktur.

import 'package:flutter/material.dart';

import '../../data/kab_kota_data.dart';
import '../../data/kab_kota_koridor.dart';
import '../../data/kab_kota_photos.dart';
import '../../models/kab_kota.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive_layout.dart';
import '../editorial_destination_card.dart';
import '../jelajah_crest.dart';
import '../kecamatan/kecamatan_explorer_banner.dart';
import '../pucuk_rebung_divider.dart';

/// Tata letak beranda editorial khusus Desktop Web (`>= 1024 px`) yang berbagi
/// state pencarian, filter koridor, dan aksi navigasi dengan `DaftarScreen`.
class DesktopHomeLayout extends StatelessWidget {
  final ScrollController scrollController;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final String kataKunci;
  final KoridorRiau? koridorTerpilih;
  final List<KabKota> hasilPencarian;
  final KabKota siak;
  final KabKota kuansing;
  final KabKota bengkalis;
  final KabKota pekanbaru;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearchText;
  final ValueChanged<KoridorRiau?> onSelectKoridor;
  final VoidCallback onResetAll;
  final ValueChanged<KabKota> onOpenDetail;
  final VoidCallback? onOpenKecamatanExplorer;

  const DesktopHomeLayout({
    super.key,
    required this.scrollController,
    required this.searchController,
    required this.searchFocusNode,
    required this.kataKunci,
    required this.koridorTerpilih,
    required this.hasilPencarian,
    required this.siak,
    required this.kuansing,
    required this.bengkalis,
    required this.pekanbaru,
    required this.onSearchChanged,
    required this.onClearSearchText,
    required this.onSelectKoridor,
    required this.onResetAll,
    required this.onOpenDetail,
    this.onOpenKecamatanExplorer,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = ResponsiveLayout.contentMaxWidthFor(screenWidth);
    final hPad = ResponsiveLayout.horizontalPaddingFor(screenWidth);
    final isLarge = screenWidth >= ResponsiveLayout.largeDesktopBreakpoint;
    final isCompactLaptop = screenWidth < 1400;
    final sedangMencari = kataKunci.trim().isNotEmpty;
    final adaFilterKoridor = koridorTerpilih != null;
    final modeSaringAktif = sedangMencari || adaFilterKoridor;

    return ColoredBox(
      key: const Key('desktop_home_layout'),
      color: ConceptBColors.ivoryBg,
      child: CustomScrollView(
        controller: scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          // 1. Hero Editorial Lebar (atau Search/Filter Band ringkas saat menyaring)
          SliverToBoxAdapter(
            child: _DesktopEditorialHeroBand(
              maxWidth: maxWidth,
              horizontalPadding: hPad,
              isLargeDesktop: isLarge,
              isCompactLaptop: isCompactLaptop,
              modeSaringAktif: modeSaringAktif,
              siak: siak,
              jumlahHasil: hasilPencarian.length,
              searchController: searchController,
              searchFocusNode: searchFocusNode,
              adaTeks: kataKunci.isNotEmpty,
              koridorTerpilih: koridorTerpilih,
              onSearchChanged: onSearchChanged,
              onClearSearchText: onClearSearchText,
              onSelectKoridor: onSelectKoridor,
              onOpenSiak: () => onOpenDetail(siak),
              onOpenKecamatanExplorer: onOpenKecamatanExplorer,
            ),
          ),

          // 2. Konten Utama: Empty State / Grid Hasil Pencarian / Bento + Grid 12 Wilayah
          if (hasilPencarian.isEmpty)
            SliverToBoxAdapter(
              child: _DesktopEmptySearchPanel(
                maxWidth: maxWidth,
                horizontalPadding: hPad,
                kataKunci: kataKunci.trim(),
                koridorAktif: koridorTerpilih,
                onReset: onResetAll,
              ),
            )
          else if (modeSaringAktif) ...[
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 28, hPad, 18),
                    child: _DesktopFilteredToolbar(
                      jumlah: hasilPencarian.length,
                      kataKunci: kataKunci.trim(),
                      koridorAktif: koridorTerpilih,
                      onReset: onResetAll,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: _ResponsiveDestinationGrid(
                      items: hasilPencarian,
                      availableWidth: (screenWidth - hPad * 2).clamp(
                        600.0,
                        maxWidth,
                      ),
                      onOpenDetail: onOpenDetail,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 12),
                    child: const _DesktopSearchInfoBar(),
                  ),
                ),
              ),
            ),
          ] else ...[
            // Bento Asimetris: Sorotan Budaya & Sungai
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      hPad,
                      isCompactLaptop ? 30 : 40,
                      hPad,
                      isCompactLaptop ? 34 : 46,
                    ),
                    child: _DesktopCulturalBentoSection(
                      kuansing: kuansing,
                      bengkalis: bengkalis,
                      pekanbaru: pekanbaru,
                      isCompactLaptop: isCompactLaptop,
                      isLargeDesktop: isLarge,
                      onOpenDetail: onOpenDetail,
                    ),
                  ),
                ),
              ),
            ),

            // Pintu masuk Kecamatan Explorer (172 Kecamatan Riau)
            if (onOpenKecamatanExplorer != null)
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 28),
                      child: KecamatanExplorerBanner(
                        buttonKey: const Key('open_kecamatan_explorer_btn'),
                        onTap: onOpenKecamatanExplorer!,
                      ),
                    ),
                  ),
                ),
              ),

            // Tajuk Direktori 12 Wilayah + Filter Koridor Cepat
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
                    child: _DesktopDirectoryHeader(
                      koridorTerpilih: koridorTerpilih,
                      onSelectKoridor: onSelectKoridor,
                    ),
                  ),
                ),
              ),
            ),

            // 3 Koridor Geografis — masing-masing dengan grid kartu editorial 3/4 kolom
            for (final koridor in KoridorRiau.values)
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 34),
                      child: _DesktopCorridorGridSection(
                        koridor: koridor,
                        wilayah: wilayahDalamKoridor(daftarKabKota, koridor),
                        availableWidth: (screenWidth - hPad * 2).clamp(
                          600.0,
                          maxWidth,
                        ),
                        onOpenDetail: onOpenDetail,
                      ),
                    ),
                  ),
                ),
              ),
          ],

          // 3. Footer Editorial Desktop
          SliverToBoxAdapter(
            child: _DesktopEditorialFooter(
              maxWidth: maxWidth,
              horizontalPadding: hPad,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pita Hero editorial lebar penuh (#174C3C) dengan komposisi 2 kolom asimetris:
/// narasi + search bar proporsional + chip koridor di kiri, foto Istana Siak
/// dominan di kanan.
class _DesktopEditorialHeroBand extends StatelessWidget {
  final double maxWidth;
  final double horizontalPadding;
  final bool isLargeDesktop;
  final bool isCompactLaptop;
  final bool modeSaringAktif;
  final KabKota siak;
  final int jumlahHasil;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final bool adaTeks;
  final KoridorRiau? koridorTerpilih;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearchText;
  final ValueChanged<KoridorRiau?> onSelectKoridor;
  final VoidCallback onOpenSiak;
  final VoidCallback? onOpenKecamatanExplorer;

  const _DesktopEditorialHeroBand({
    required this.maxWidth,
    required this.horizontalPadding,
    required this.isLargeDesktop,
    required this.isCompactLaptop,
    required this.modeSaringAktif,
    required this.siak,
    required this.jumlahHasil,
    required this.searchController,
    required this.searchFocusNode,
    required this.adaTeks,
    required this.koridorTerpilih,
    required this.onSearchChanged,
    required this.onClearSearchText,
    required this.onSelectKoridor,
    required this.onOpenSiak,
    this.onOpenKecamatanExplorer,
  });

  @override
  Widget build(BuildContext context) {
    final searchRow = _DesktopSearchControl(
      searchController: searchController,
      searchFocusNode: searchFocusNode,
      adaTeks: adaTeks,
      jumlahHasil: jumlahHasil,
      onChanged: onSearchChanged,
      onClearText: onClearSearchText,
    );

    final corridorChips = _InlineCorridorFilterRow(
      koridorTerpilih: koridorTerpilih,
      onSelectKoridor: onSelectKoridor,
      darkBackground: true,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF134234),
                ConceptBColors.hijauTua,
                Color(0xFF1D5A47),
              ],
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: modeSaringAktif
                      ? 22
                      : (isCompactLaptop ? 28 : (isLargeDesktop ? 44 : 36)),
                ),
                child: modeSaringAktif
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 640,
                                  ),
                                  child: searchRow,
                                ),
                              ),
                              const SizedBox(width: 20),
                              _HeroAtlasStatPill(
                                icon: Icons.place_outlined,
                                label: '$jumlahHasil Wilayah Cocok',
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          corridorChips,
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Kolom Kiri (52%): Narasi Editorial + Search + Filter Koridor
                          Expanded(
                            flex: 52,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10362B),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: ConceptBColors.emasSongket
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      BintangSongketMark(size: 12),
                                      SizedBox(width: 7),
                                      Text(
                                        'ATLAS BUDAYA & PARIWISATA · PROVINSI RIAU',
                                        style: TextStyle(
                                          fontFamily: AppTheme.uiFontFamily,
                                          fontFamilyFallback: ['Roboto'],
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.3,
                                          color: Color(0xFFE6D4A7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: isCompactLaptop ? 14 : 18),
                                Text(
                                  'Jelajahi Pesona Bumi Lancang Kuning',
                                  style: AppTheme.editorialTitle(
                                    fontSize: isLargeDesktop
                                        ? 46
                                        : (isCompactLaptop ? 36 : 42),
                                    height: 1.12,
                                    letterSpacing: -0.4,
                                    color: ConceptBColors.warmWhite,
                                  ),
                                ),
                                SizedBox(height: isCompactLaptop ? 10 : 14),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 540,
                                  ),
                                  child: const Text(
                                    'Panduan 12 kabupaten dan kota Provinsi Riau — memadukan fotografi destinasi autentik, peta interaktif OpenStreetMap, dan informasi cuaca aktual lintas koridor geografis.',
                                    style: TextStyle(
                                      fontFamily: AppTheme.uiFontFamily,
                                      fontFamilyFallback: ['Roboto'],
                                      fontSize: 14.5,
                                      height: 1.55,
                                      color: Color(0xFFD5E4DD),
                                    ),
                                  ),
                                ),
                                SizedBox(height: isCompactLaptop ? 18 : 24),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 580,
                                  ),
                                  child: searchRow,
                                ),
                                const SizedBox(height: 14),
                                corridorChips,
                                SizedBox(height: isCompactLaptop ? 16 : 22),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 8,
                                  children: [
                                    const _HeroAtlasStatPill(
                                      icon: Icons.map_outlined,
                                      label: '12 Kabupaten & Kota',
                                    ),
                                    const _HeroAtlasStatPill(
                                      icon: Icons.layers_outlined,
                                      label: '3 Koridor Geografis',
                                    ),
                                    if (onOpenKecamatanExplorer != null)
                                      _HeroAtlasActionPill(
                                        pillKey: const Key(
                                          'hero_kecamatan_explorer_btn',
                                        ),
                                        icon: Icons.account_tree_outlined,
                                        label: '172 Kecamatan · Explorer →',
                                        onTap: onOpenKecamatanExplorer!,
                                      )
                                    else
                                      const _HeroAtlasStatPill(
                                        icon: Icons.wb_sunny_outlined,
                                        label: 'Peta OSM & Cuaca Aktual',
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: isLargeDesktop ? 48 : 34),

                          // Kolom Kanan (48%): Featured Destination Istana Siak Dominan
                          Expanded(
                            flex: 48,
                            child: _DesktopFeaturedSiakCard(
                              siak: siak,
                              height: isLargeDesktop
                                  ? 410
                                  : (isCompactLaptop ? 330 : 376),
                              onTap: onOpenSiak,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        const PucukRebungFrieze(height: 8),
      ],
    );
  }
}

class _DesktopSearchControl extends StatelessWidget {
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final bool adaTeks;
  final int jumlahHasil;
  final ValueChanged<String> onChanged;
  final VoidCallback onClearText;

  const _DesktopSearchControl({
    required this.searchController,
    required this.searchFocusNode,
    required this.adaTeks,
    required this.jumlahHasil,
    required this.onChanged,
    required this.onClearText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: searchFocusNode.hasFocus
              ? ConceptBColors.emasSongket
              : ConceptBColors.hairlineRule,
          width: searchFocusNode.hasFocus ? 2.0 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            Icons.search_rounded,
            size: 21,
            color: searchFocusNode.hasFocus
                ? ConceptBColors.maroonMelayu
                : ConceptBColors.hijauTua,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: searchController,
              focusNode: searchFocusNode,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 14,
                color: ConceptBColors.cokelatArang,
              ),
              decoration: const InputDecoration(
                hintText: 'Cari kabupaten atau kota...',
                hintStyle: TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 13.5,
                  color: ConceptBColors.mutedBrownInkAA,
                ),
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          if (adaTeks)
            IconButton(
              tooltip: 'Hapus pencarian',
              onPressed: onClearText,
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: ConceptBColors.cokelatArang,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: jumlahHasil == 0
                    ? ConceptBColors.cokelatArang
                    : ConceptBColors.hijauTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$jumlahHasil Wilayah',
                style: TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: const ['Roboto'],
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: jumlahHasil == 0
                      ? ConceptBColors.warmWhite
                      : ConceptBColors.hijauTua,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineCorridorFilterRow extends StatelessWidget {
  final KoridorRiau? koridorTerpilih;
  final ValueChanged<KoridorRiau?> onSelectKoridor;
  final bool darkBackground;

  const _InlineCorridorFilterRow({
    required this.koridorTerpilih,
    required this.onSelectKoridor,
    required this.darkBackground,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      key: darkBackground ? const Key('koridor_filter_btn') : null,
      spacing: 8,
      runSpacing: 8,
      children: [
        _CorridorChipButton(
          label: 'Semua (12)',
          selected: koridorTerpilih == null,
          darkBackground: darkBackground,
          onTap: () => onSelectKoridor(null),
        ),
        for (final k in KoridorRiau.values)
          _CorridorChipButton(
            label:
                '${k.kodeRomawi} · ${k.labelSingkat} (${wilayahDalamKoridor(daftarKabKota, k).length})',
            selected: koridorTerpilih == k,
            darkBackground: darkBackground,
            onTap: () => onSelectKoridor(koridorTerpilih == k ? null : k),
          ),
      ],
    );
  }
}

class _CorridorChipButton extends StatefulWidget {
  final String label;
  final bool selected;
  final bool darkBackground;
  final VoidCallback onTap;

  const _CorridorChipButton({
    required this.label,
    required this.selected,
    required this.darkBackground,
    required this.onTap,
  });

  @override
  State<_CorridorChipButton> createState() => _CorridorChipButtonState();
}

class _CorridorChipButtonState extends State<_CorridorChipButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color border;

    if (widget.darkBackground) {
      bg = widget.selected
          ? ConceptBColors.emasSongket
          : (_hovered
                ? Colors.white.withValues(alpha: 0.14)
                : const Color(0xFF103A2D));
      fg = widget.selected
          ? ConceptBColors.cokelatArang
          : const Color(0xFFE3EFE9);
      border = widget.selected
          ? ConceptBColors.emasSongket
          : const Color(0xFF2D6C58);
    } else {
      bg = widget.selected
          ? ConceptBColors.hijauTua
          : (_hovered ? ConceptBColors.hijauTint : ConceptBColors.warmWhite);
      fg = widget.selected
          ? ConceptBColors.warmWhite
          : ConceptBColors.hijauTua;
      border = widget.selected
          ? ConceptBColors.hijauTua
          : ConceptBColors.hairlineRule;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          hoverColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              widget.label,
              style: TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: const ['Roboto'],
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroAtlasStatPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroAtlasStatPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: ConceptBColors.emasSongket),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFE5EFEA),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAtlasActionPill extends StatefulWidget {
  final Key pillKey;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HeroAtlasActionPill({
    required this.pillKey,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_HeroAtlasActionPill> createState() => _HeroAtlasActionPillState();
}

class _HeroAtlasActionPillState extends State<_HeroAtlasActionPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: _hovered
            ? ConceptBColors.emasSongket.withValues(alpha: 0.24)
            : ConceptBColors.emasSongket.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          key: widget.pillKey,
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: ConceptBColors.emasSongket.withValues(
                  alpha: _hovered ? 0.95 : 0.65,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.icon, size: 14, color: ConceptBColors.emasSongket),
                const SizedBox(width: 6),
                Text(
                  widget.label,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF6E7BE),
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

/// Kartu Featured Destination Istana Siak dominan di sisi kanan Hero Desktop.
class _DesktopFeaturedSiakCard extends StatefulWidget {
  final KabKota siak;
  final double height;
  final VoidCallback onTap;

  const _DesktopFeaturedSiakCard({
    required this.siak,
    required this.height,
    required this.onTap,
  });

  @override
  State<_DesktopFeaturedSiakCard> createState() =>
      _DesktopFeaturedSiakCardState();
}

class _DesktopFeaturedSiakCardState extends State<_DesktopFeaturedSiakCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final photoMeta = fotoUntukKabKota(widget.siak.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(110),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(18),
          ),
          border: Border.all(color: ConceptBColors.emasSongket, width: 1.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _hovered ? 0.32 : 0.22),
              blurRadius: _hovered ? 28 : 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          key: const Key('hero_istana_siak_card'),
          color: const Color(0xFF103A2D),
          child: InkWell(
            onTap: widget.onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: _hovered ? 1.03 : 1.0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                  child: photoMeta != null
                      ? Image.asset(
                          photoMeta.assetPath,
                          fit: BoxFit.cover,
                          alignment: photoMeta.alignment,
                          errorBuilder: (_, _, _) =>
                              const ColoredBox(color: ConceptBColors.hijauTua),
                        )
                      : const ColoredBox(color: ConceptBColors.hijauTua),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x380E2720),
                        Color(0x000E2720),
                        Color(0xC90B211A),
                        Color(0xEB091C16),
                      ],
                      stops: [0.0, 0.36, 0.74, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC102F25),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: ConceptBColors.emasSongket.withValues(
                          alpha: 0.65,
                        ),
                      ),
                    ),
                    child: Text(
                      '${formatLintangSingkat(widget.siak.lat)} · ${formatBujurSingkat(widget.siak.lon)}',
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: ConceptBColors.warmWhite,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 22,
                  right: 22,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ConceptBColors.maroonMelayu,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'DESTINASI UNGGULAN · PUSAT KESULTANAN',
                          style: TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: ConceptBColors.warmWhite,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.siak.namaLengkap,
                                  style: AppTheme.editorialTitle(
                                    fontSize: 27,
                                    height: 1.12,
                                    color: ConceptBColors.warmWhite,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${photoMeta?.namaDestinasi ?? 'Istana Siak Sri Indrapura'} · Ibu Kota ${widget.siak.ibukota}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: AppTheme.uiFontFamily,
                                    fontFamilyFallback: ['Roboto'],
                                    fontSize: 12.5,
                                    color: Color(0xFFE0EAE4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          FilledButton.icon(
                            key: const Key('hero_buka_atlas_btn'),
                            onPressed: widget.onTap,
                            style: FilledButton.styleFrom(
                              backgroundColor: ConceptBColors.emasSongket,
                              foregroundColor: ConceptBColors.cokelatArang,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: const TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontFamilyFallback: ['Roboto'],
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                            ),
                            iconAlignment: IconAlignment.end,
                            label: const Text('Buka lembar atlas'),
                          ),
                        ],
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

/// Bento Asimetris Sorotan Budaya & Sungai khusus Desktop:
/// Kiri 54%: Kuantan Singingi (foto penuh) | Kanan 46%: Bengkalis + Pekanbaru.
class _DesktopCulturalBentoSection extends StatelessWidget {
  final KabKota kuansing;
  final KabKota bengkalis;
  final KabKota pekanbaru;
  final bool isCompactLaptop;
  final bool isLargeDesktop;
  final ValueChanged<KabKota> onOpenDetail;

  const _DesktopCulturalBentoSection({
    required this.kuansing,
    required this.bengkalis,
    required this.pekanbaru,
    required this.isCompactLaptop,
    required this.isLargeDesktop,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final bentoHeight = isLargeDesktop ? 410.0 : (isCompactLaptop ? 350.0 : 384.0);
    final kuansingPhoto = fotoUntukKabKota(kuansing.id);
    final bengkalisPhoto = fotoUntukKabKota(bengkalis.id);
    final pekanbaruPhoto = fotoUntukKabKota(pekanbaru.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SOROTAN BUDAYA & SUNGAI',
                    style: AppTheme.overline(
                      color: ConceptBColors.maroonMelayu,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Warisan Sungai, Pesisir Melayu & Jantung Provinsi',
                    style: AppTheme.editorialTitle(
                      fontSize: isLargeDesktop ? 30 : 26,
                      height: 1.18,
                      color: ConceptBColors.cokelatArang,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Text(
              'KORIDOR HULU · PESISIR · SUNGAI BESAR',
              style: AppTheme.overline(
                color: ConceptBColors.hijauTua,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        SizedBox(
          height: bentoHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kiri 53%: Kuantan Singingi Feature Photo Card
              Expanded(
                flex: 53,
                child: _BentoHoverCard(
                  cardKey: const Key('sorotan_kuansing_strip'),
                  onTap: () => onOpenDetail(kuansing),
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (kuansingPhoto != null)
                        Image.asset(
                          kuansingPhoto.assetPath,
                          fit: BoxFit.cover,
                          alignment: kuansingPhoto.alignment,
                          errorBuilder: (_, _, _) =>
                              const ColoredBox(color: ConceptBColors.hijauTua),
                        )
                      else
                        const ColoredBox(color: ConceptBColors.hijauTua),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x280E2720),
                              Color(0x100E2720),
                              Color(0xD80B2019),
                            ],
                            stops: [0.0, 0.42, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 6,
                          color: ConceptBColors.maroonMelayu,
                        ),
                      ),
                      Positioned(
                        left: 26,
                        right: 24,
                        bottom: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'SUNGAI KUANTAN · ${formatLintangSingkat(kuansing.lat)}',
                              style: AppTheme.overline(
                                color: const Color(0xFFE6D4A7),
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              kuansing.nama,
                              style: AppTheme.editorialTitle(
                                fontSize: isLargeDesktop ? 32 : 28,
                                height: 1.14,
                                color: ConceptBColors.warmWhite,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              kuansing.deskripsi,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: AppTheme.uiFontFamily,
                                fontFamilyFallback: ['Roboto'],
                                fontSize: 13.5,
                                height: 1.48,
                                color: Color(0xFFE0EBE5),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Jelajahi tradisi Pacu Jalur',
                                  style: TextStyle(
                                    fontFamily: AppTheme.uiFontFamily,
                                    fontFamilyFallback: ['Roboto'],
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: ConceptBColors.emasSongket,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 15,
                                  color: ConceptBColors.emasSongket,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),

              // Kanan 47%: 2 Kartu Editorial Bertumpuk Rapi (Bengkalis + Pekanbaru)
              Expanded(
                flex: 47,
                child: Column(
                  children: [
                    // Atas: Bengkalis Horizontal Editorial Card
                    Expanded(
                      child: _BentoHoverCard(
                        cardKey: const Key('sorotan_bengkalis_tile'),
                        onTap: () => onOpenDetail(bengkalis),
                        backgroundColor: ConceptBColors.warmWhite,
                        borderColor: ConceptBColors.hairlineRule,
                        borderRadius: BorderRadius.circular(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 46,
                              child: bengkalisPhoto != null
                                  ? Image.asset(
                                      bengkalisPhoto.assetPath,
                                      fit: BoxFit.cover,
                                      alignment: bengkalisPhoto.alignment,
                                      errorBuilder: (_, _, _) =>
                                          const ColoredBox(
                                            color: ConceptBColors.hijauTua,
                                          ),
                                    )
                                  : const ColoredBox(
                                      color: ConceptBColors.hijauTua,
                                    ),
                            ),
                            Expanded(
                              flex: 54,
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${formatLintangSingkat(bengkalis.lat)} · SELAT MALAKA',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.overline(
                                        color: ConceptBColors.hijauTua,
                                        letterSpacing: 0.9,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      bengkalis.namaLengkap,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.editorialTitle(
                                        fontSize: 21,
                                        height: 1.16,
                                        color: ConceptBColors.cokelatArang,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Expanded(
                                      child: Text(
                                        bengkalis.deskripsi,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: AppTheme.uiFontFamily,
                                          fontFamilyFallback: ['Roboto'],
                                          fontSize: 12.5,
                                          height: 1.45,
                                          color: ConceptBColors.mutedBrownInkAA,
                                        ),
                                      ),
                                    ),
                                    const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Buka lembar atlas',
                                          style: TextStyle(
                                            fontFamily: AppTheme.uiFontFamily,
                                            fontFamilyFallback: ['Roboto'],
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: ConceptBColors.maroonMelayu,
                                          ),
                                        ),
                                        SizedBox(width: 4),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 14,
                                          color: ConceptBColors.maroonMelayu,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Bawah: Kota Pekanbaru Maroon Feature Card + Foto Anjung Seni
                    Expanded(
                      child: _BentoHoverCard(
                        cardKey: const Key('sorotan_pekanbaru_tile'),
                        onTap: () => onOpenDetail(pekanbaru),
                        backgroundColor: ConceptBColors.maroonMelayu,
                        borderRadius: BorderRadius.circular(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 58,
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        const BintangSongketMark(size: 14),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: Text(
                                            '${formatLintangSingkat(pekanbaru.lat)} · IBU KOTA',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.overline(
                                              color: ConceptBColors.ivoryBg,
                                              letterSpacing: 0.9,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      pekanbaru.namaLengkap,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.editorialTitle(
                                        fontSize: 21,
                                        height: 1.16,
                                        color: ConceptBColors.warmWhite,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Expanded(
                                      child: Text(
                                        pekanbaru.deskripsi,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: AppTheme.uiFontFamily,
                                          fontFamilyFallback: ['Roboto'],
                                          fontSize: 12.5,
                                          height: 1.45,
                                          color: Color(0xFFF3E4E5),
                                        ),
                                      ),
                                    ),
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
                            Expanded(
                              flex: 42,
                              child: pekanbaruPhoto != null
                                  ? Image.asset(
                                      pekanbaruPhoto.assetPath,
                                      fit: BoxFit.cover,
                                      alignment: pekanbaruPhoto.alignment,
                                      errorBuilder: (_, _, _) =>
                                          const ColoredBox(
                                            color: ConceptBColors.maroonPressed,
                                          ),
                                    )
                                  : const ColoredBox(
                                      color: ConceptBColors.maroonPressed,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BentoHoverCard extends StatefulWidget {
  final Key cardKey;
  final VoidCallback onTap;
  final Widget child;
  final Color backgroundColor;
  final Color? borderColor;
  final BorderRadius borderRadius;

  const _BentoHoverCard({
    required this.cardKey,
    required this.onTap,
    required this.child,
    this.backgroundColor = ConceptBColors.hijauTua,
    this.borderColor,
    required this.borderRadius,
  });

  @override
  State<_BentoHoverCard> createState() => _BentoHoverCardState();
}

class _BentoHoverCardState extends State<_BentoHoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hovered ? -3.0 : 0.0, 0),
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          boxShadow: [
            BoxShadow(
              color: ConceptBColors.cokelatArang.withValues(
                alpha: _hovered ? 0.16 : 0.07,
              ),
              blurRadius: _hovered ? 22 : 12,
              offset: Offset(0, _hovered ? 10 : 4),
            ),
          ],
        ),
        child: Material(
          key: widget.cardKey,
          color: widget.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: widget.borderRadius,
            side: widget.borderColor != null
                ? BorderSide(color: widget.borderColor!)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            hoverColor: Colors.transparent,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _DesktopDirectoryHeader extends StatelessWidget {
  final KoridorRiau? koridorTerpilih;
  final ValueChanged<KoridorRiau?> onSelectKoridor;

  const _DesktopDirectoryHeader({
    required this.koridorTerpilih,
    required this.onSelectKoridor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(
          height: 1,
          thickness: 1,
          color: ConceptBColors.hairlineRule,
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 20,
          runSpacing: 14,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PETA RANTAU · 3 KORIDOR GEOGRAFIS RIAU',
                  style: AppTheme.overline(
                    color: ConceptBColors.maroonMelayu,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '12 Kabupaten & Kota menurut Bentang Alam',
                  style: AppTheme.editorialTitle(
                    fontSize: 28,
                    height: 1.18,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Pilih salah satu wilayah untuk membuka lembar atlas lengkap dengan peta OpenStreetMap dan cuaca aktual.',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 13,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
              ],
            ),
            _InlineCorridorFilterRow(
              koridorTerpilih: koridorTerpilih,
              onSelectKoridor: onSelectKoridor,
              darkBackground: false,
            ),
          ],
        ),
      ],
    );
  }
}

class _DesktopCorridorGridSection extends StatelessWidget {
  final KoridorRiau koridor;
  final List<KabKota> wilayah;
  final double availableWidth;
  final ValueChanged<KabKota> onOpenDetail;

  const _DesktopCorridorGridSection({
    required this.koridor,
    required this.wilayah,
    required this.availableWidth,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Baris tajuk koridor ramping & editorial
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            color: ConceptBColors.hijauTua,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: ConceptBColors.emasSongket,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'KORIDOR ${koridor.kodeRomawi}',
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  koridor.judul,
                  style: AppTheme.editorialTitle(
                    fontSize: 18,
                    height: 1.2,
                    color: ConceptBColors.warmWhite,
                  ),
                ),
              ),
              Text(
                '${wilayah.length} WILAYAH',
                style: AppTheme.overline(
                  color: const Color(0xFFE6D4A7),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _ResponsiveDestinationGrid(
          items: wilayah,
          availableWidth: availableWidth,
          onOpenDetail: onOpenDetail,
        ),
      ],
    );
  }
}

/// Grid multi-kolom adaptif (3 kolom pada 1366/1440, 4 kolom pada 1920)
/// dengan tinggi kartu konsisten dan jarak editorial proporsional.
class _ResponsiveDestinationGrid extends StatelessWidget {
  final List<KabKota> items;
  final double availableWidth;
  final ValueChanged<KabKota> onOpenDetail;

  const _ResponsiveDestinationGrid({
    required this.items,
    required this.availableWidth,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final columns = ResponsiveLayout.gridColumnsForWidth(availableWidth);
    final imageHeight = columns >= 4 ? 168.0 : 182.0;
    final cardExtent = columns >= 4 ? 336.0 : 352.0;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        mainAxisExtent: cardExtent,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return EditorialDestinationCard(
          key: Key('koridor_item_${item.id}'),
          kabKota: item,
          imageHeight: imageHeight,
          onTap: () => onOpenDetail(item),
        );
      },
    );
  }
}

class _DesktopFilteredToolbar extends StatelessWidget {
  final int jumlah;
  final String kataKunci;
  final KoridorRiau? koridorAktif;
  final VoidCallback onReset;

  const _DesktopFilteredToolbar({
    required this.jumlah,
    required this.kataKunci,
    required this.koridorAktif,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final String ringkasan;
    if (kataKunci.isNotEmpty && koridorAktif != null) {
      ringkasan =
          'Menampilkan $jumlah hasil "$kataKunci" · Koridor ${koridorAktif!.kodeRomawi}: ${koridorAktif!.judul}';
    } else if (kataKunci.isNotEmpty) {
      ringkasan = 'Menampilkan $jumlah hasil untuk "$kataKunci"';
    } else {
      ringkasan =
          'Koridor ${koridorAktif!.kodeRomawi}: ${koridorAktif!.judul} ($jumlah Wilayah)';
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            ringkasan,
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: ConceptBColors.cokelatArang,
            ),
          ),
        ),
        OutlinedButton.icon(
          key: const Key('search_meta_reset_btn'),
          onPressed: onReset,
          style: OutlinedButton.styleFrom(
            foregroundColor: ConceptBColors.maroonMelayu,
            side: const BorderSide(color: ConceptBColors.maroonMelayu),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Reset'),
        ),
      ],
    );
  }
}

class _DesktopSearchInfoBar extends StatelessWidget {
  const _DesktopSearchInfoBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ConceptBColors.warmSand,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ConceptBColors.hairlineRule),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: ConceptBColors.hijauTua,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pencarian menyaring 12 kabupaten/kota berdasarkan nama wilayah (case-insensitive) dan dapat dipadukan dengan filter 3 koridor geografis.',
              style: TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 12,
                color: ConceptBColors.mutedBrownInkAA,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopEmptySearchPanel extends StatelessWidget {
  final double maxWidth;
  final double horizontalPadding;
  final String kataKunci;
  final KoridorRiau? koridorAktif;
  final VoidCallback onReset;

  const _DesktopEmptySearchPanel({
    required this.maxWidth,
    required this.horizontalPadding,
    required this.kataKunci,
    required this.koridorAktif,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final deskripsi = koridorAktif != null && kataKunci.isNotEmpty
        ? 'Tidak ada kabupaten/kota "$kataKunci" pada koridor ${koridorAktif!.judul}.'
        : 'Tidak ada kabupaten atau kota dengan kata kunci "$kataKunci".';

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 56,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: ConceptBColors.warmWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: ConceptBColors.hairlineRule),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: const BoxDecoration(
                        color: ConceptBColors.hijauTint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.search_off_rounded,
                        size: 30,
                        color: ConceptBColors.hijauTua,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Wilayah tidak ditemukan',
                      style: AppTheme.editorialTitle(
                        fontSize: 22,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      deskripsi,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 13.5,
                        height: 1.5,
                        color: ConceptBColors.mutedBrownInkAA,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: onReset,
                      style: FilledButton.styleFrom(
                        backgroundColor: ConceptBColors.maroonMelayu,
                        foregroundColor: ConceptBColors.warmWhite,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Reset pencarian'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopEditorialFooter extends StatelessWidget {
  final double maxWidth;
  final double horizontalPadding;

  const _DesktopEditorialFooter({
    required this.maxWidth,
    required this.horizontalPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        color: ConceptBColors.warmWhite,
        border: Border(
          top: BorderSide(color: ConceptBColors.hairlineRule),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 22,
            ),
            child: Row(
              children: [
                const JelajahCrest(size: 28),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    '12 Kabupaten & Kota di Riau · Atlas Budaya Provinsi Riau',
                    style: TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: ['Roboto'],
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ConceptBColors.hijauTua,
                    ),
                  ),
                ),
                const Text(
                  'Foto Dokumentasi · Wikimedia Commons',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 11.5,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
                const SizedBox(width: 20),
                const Text(
                  '© 2026 · @ardhycrjr24 · Anak Terubuk Dev',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 11,
                    color: AppColors.developerCreditInk,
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
