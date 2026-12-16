// lib/widgets/home/tablet_home_layout.dart
// Tata letak Homepage adaptif khusus Tablet (600–1023 px):
// - Kanopi pencarian ringkas (karena navigasi utama berada di NavigationRail kiri).
// - Hero Siak 2 kolom proporsional.
// - Grid 2 kolom kartu editorial destinasi (EditorialDestinationCard) pada 3 koridor & hasil pencarian.

import 'package:flutter/material.dart';

import '../../data/kab_kota_data.dart';
import '../../data/kab_kota_koridor.dart';
import '../../data/kab_kota_photos.dart';
import '../../models/kab_kota.dart';
import '../../theme/app_theme.dart';
import '../atlas_buttons.dart';
import '../editorial_destination_card.dart';
import '../kecamatan/kecamatan_explorer_banner.dart';
import '../pucuk_rebung_divider.dart';

/// Tata letak Homepage adaptif khusus Tablet (`600–1023 px`).
class TabletHomeLayout extends StatelessWidget {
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

  const TabletHomeLayout({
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
    final sedangMencari = kataKunci.trim().isNotEmpty;
    final adaFilterKoridor = koridorTerpilih != null;
    final modeSaringAktif = sedangMencari || adaFilterKoridor;

    return ColoredBox(
      key: const Key('tablet_home_layout'),
      color: ConceptBColors.ivoryBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Kanopi Tablet + Search + Chip Koridor inline
          Container(
            color: ConceptBColors.hijauTua,
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ATLAS BUDAYA · PROVINSI RIAU',
                                    style: AppTheme.overline(
                                      color: ConceptBColors.warmSand,
                                      letterSpacing: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Jelajah Riau',
                                    style: AppTheme.editorialTitle(
                                      fontSize: 28,
                                      height: 1.12,
                                      color: ConceptBColors.warmWhite,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: hasilPencarian.isEmpty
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
                                    '${hasilPencarian.length} Wilayah',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.uiFontFamily,
                                      fontFamilyFallback: ['Roboto'],
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: ConceptBColors.warmWhite,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: ConceptBColors.warmWhite,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: searchFocusNode.hasFocus
                                  ? ConceptBColors.emasSongket
                                  : ConceptBColors.hairlineRule,
                            ),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 12),
                              const Icon(
                                Icons.search_rounded,
                                size: 20,
                                color: ConceptBColors.hijauTua,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: searchController,
                                  focusNode: searchFocusNode,
                                  textInputAction: TextInputAction.search,
                                  onChanged: onSearchChanged,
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
                                  ),
                                ),
                              ),
                              if (kataKunci.isNotEmpty)
                                IconButton(
                                  tooltip: 'Hapus pencarian',
                                  onPressed: onClearSearchText,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: ConceptBColors.cokelatArang,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          key: const Key('koridor_filter_btn'),
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _TabletKoridorPill(
                              label: 'Semua (12)',
                              selected: koridorTerpilih == null,
                              onTap: () => onSelectKoridor(null),
                            ),
                            for (final k in KoridorRiau.values)
                              _TabletKoridorPill(
                                label: '${k.kodeRomawi} · ${k.labelSingkat}',
                                selected: koridorTerpilih == k,
                                onTap: () => onSelectKoridor(
                                  koridorTerpilih == k ? null : k,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const PucukRebungFrieze(height: 8),
                ],
              ),
            ),
          ),

          // Konten Utama 2 Kolom Tablet
          Expanded(
            child: hasilPencarian.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 38,
                            color: ConceptBColors.hijauTua,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Wilayah tidak ditemukan',
                            style: AppTheme.editorialTitle(
                              fontSize: 20,
                              color: ConceptBColors.cokelatArang,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: onResetAll,
                            style: FilledButton.styleFrom(
                              backgroundColor: ConceptBColors.maroonMelayu,
                              foregroundColor: ConceptBColors.warmWhite,
                            ),
                            child: const Text('Reset pencarian'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    controller: scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
                    children: [
                      if (modeSaringAktif) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                sedangMencari
                                    ? 'Menampilkan ${hasilPencarian.length} hasil untuk "${kataKunci.trim()}"'
                                    : 'Koridor ${koridorTerpilih!.kodeRomawi}: ${koridorTerpilih!.judul} (${hasilPencarian.length} Wilayah)',
                                style: const TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: ConceptBColors.cokelatArang,
                                ),
                              ),
                            ),
                            TextButton(
                              key: const Key('search_meta_reset_btn'),
                              onPressed: onResetAll,
                              style: TextButton.styleFrom(
                                foregroundColor: ConceptBColors.maroonMelayu,
                              ),
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _TabletTwoColumnGrid(
                          items: hasilPencarian,
                          onOpenDetail: onOpenDetail,
                        ),
                      ] else ...[
                        // Hero Istana Siak 2 Kolom Tablet
                        _TabletSiakHero(
                          siak: siak,
                          onTap: () => onOpenDetail(siak),
                        ),
                        const SizedBox(height: 26),

                        // Sorotan 2 Kolom Adaptif Tablet
                        Text(
                          'SOROTAN BUDAYA & SUNGAI',
                          style: AppTheme.overline(
                            color: ConceptBColors.hijauTua,
                            letterSpacing: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 300,
                                child: EditorialDestinationCard(
                                  key: const Key('sorotan_kuansing_strip'),
                                  kabKota: kuansing,
                                  imageHeight: 148,
                                  onTap: () => onOpenDetail(kuansing),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SizedBox(
                                height: 300,
                                child: EditorialDestinationCard(
                                  key: const Key('sorotan_pekanbaru_tile'),
                                  kabKota: pekanbaru,
                                  imageHeight: 148,
                                  onTap: () => onOpenDetail(pekanbaru),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        if (onOpenKecamatanExplorer != null) ...[
                          KecamatanExplorerBanner(
                            buttonKey: const Key('open_kecamatan_explorer_btn'),
                            onTap: onOpenKecamatanExplorer!,
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Direktori 12 Wilayah dalam Grid 2 Kolom per Koridor
                        Text(
                          'PETA RANTAU · 3 KORIDOR GEOGRAFIS RIAU',
                          style: AppTheme.overline(
                            color: ConceptBColors.maroonMelayu,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '12 Kabupaten & Kota menurut Bentang Alam',
                          style: AppTheme.editorialTitle(
                            fontSize: 22,
                            color: ConceptBColors.cokelatArang,
                          ),
                        ),
                        const SizedBox(height: 18),

                        for (final koridor in KoridorRiau.values) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: ConceptBColors.hijauTua,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${koridor.kodeRomawi} · ${koridor.judul.toUpperCase()}',
                                    style: AppTheme.overline(
                                      color: ConceptBColors.warmWhite,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${wilayahDalamKoridor(daftarKabKota, koridor).length} WILAYAH',
                                  style: AppTheme.overline(
                                    color: ConceptBColors.warmSand,
                                    letterSpacing: 0.9,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          _TabletTwoColumnGrid(
                            items: wilayahDalamKoridor(daftarKabKota, koridor),
                            onOpenDetail: onOpenDetail,
                          ),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _TabletKoridorPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabletKoridorPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ConceptBColors.emasSongket : const Color(0xFF103A2D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected
              ? ConceptBColors.emasSongket
              : const Color(0xFF2D6C58),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: const ['Roboto'],
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected
                  ? ConceptBColors.cokelatArang
                  : ConceptBColors.warmWhite,
            ),
          ),
        ),
      ),
    );
  }
}

class _TabletSiakHero extends StatelessWidget {
  final KabKota siak;
  final VoidCallback onTap;

  const _TabletSiakHero({required this.siak, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final photoMeta = fotoUntukKabKota(siak.id);

    return Material(
      key: const Key('hero_istana_siak_card'),
      color: ConceptBColors.warmWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ConceptBColors.hairlineRule),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 224,
                height: 224,
                decoration: BoxDecoration(
                  color: ConceptBColors.hijauTua,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(96),
                    topRight: Radius.circular(96),
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10),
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
                      )
                    : const ColoredBox(color: ConceptBColors.hijauTua),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${formatLintangSingkat(siak.lat)} · ${formatBujurSingkat(siak.lon)}',
                      style: AppTheme.overline(
                        color: ConceptBColors.hijauTua,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ConceptBColors.maroonMelayu,
                        borderRadius: BorderRadius.circular(6),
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
                      style: AppTheme.editorialTitle(
                        fontSize: 25,
                        height: 1.15,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      photoMeta?.namaDestinasi ?? 'Istana Siak Sri Indrapura',
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ConceptBColors.hijauTua,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ibu Kota ${siak.ibukota}. ${siak.deskripsi}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 12.5,
                        height: 1.48,
                        color: ConceptBColors.mutedBrownInkAA,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AtlasTertiaryButton(
                      key: const Key('hero_buka_atlas_btn'),
                      label: 'Buka lembar atlas',
                      onPressed: onTap,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabletTwoColumnGrid extends StatelessWidget {
  final List<KabKota> items;
  final ValueChanged<KabKota> onOpenDetail;

  const _TabletTwoColumnGrid({
    required this.items,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 332,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return EditorialDestinationCard(
          key: Key('koridor_item_${item.id}'),
          kabKota: item,
          imageHeight: 164,
          onTap: () => onOpenDetail(item),
        );
      },
    );
  }
}
