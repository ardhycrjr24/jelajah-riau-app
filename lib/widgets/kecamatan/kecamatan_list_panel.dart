// lib/widgets/kecamatan/kecamatan_list_panel.dart
// Panel daftar kecamatan terkelompok berdasarkan 12 kabupaten/kota di Provinsi Riau:
// - Pencarian nama kecamatan / kode wilayah.
// - Filter kabupaten/kota dengan penghitung jumlah kecamatan setiap wilayah.
// - Filter opsional status verifikasi koordinat (Semua / Kantor Camat / Titik Poligon).
// - Sinkronisasi pilihan dua arah + auto-scroll ke item yang diklik pada peta.

import 'package:flutter/material.dart';

import '../../data/kab_kota_data.dart';
import '../../models/kab_kota.dart';
import '../../models/kecamatan.dart';
import '../../theme/app_theme.dart';

/// Panel daftar kecamatan yang mendukung pengelompokan kabupaten/kota, pencarian,
/// filter wilayah, dan sinkronisasi dua arah dengan peta.
class KecamatanListPanel extends StatelessWidget {
  final TextEditingController searchController;
  final ScrollController scrollController;
  final List<Kecamatan> allKecamatan;
  final List<Kecamatan> filteredKecamatan;
  final int? selectedKabKotaId;
  final StatusVerifikasiKoordinat? statusFilter;
  final String? selectedKecamatanId;
  final Map<String, GlobalKey> itemKeys;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<int?> onSelectKabKota;
  final ValueChanged<StatusVerifikasiKoordinat?> onSelectStatusFilter;
  final VoidCallback onResetAll;
  final ValueChanged<Kecamatan> onTapKecamatan;

  const KecamatanListPanel({
    super.key,
    required this.searchController,
    required this.scrollController,
    required this.allKecamatan,
    required this.filteredKecamatan,
    required this.selectedKabKotaId,
    required this.statusFilter,
    required this.selectedKecamatanId,
    required this.itemKeys,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onSelectKabKota,
    required this.onSelectStatusFilter,
    required this.onResetAll,
    required this.onTapKecamatan,
  });

  @override
  Widget build(BuildContext context) {
    final countsByKab = <int, int>{};
    for (final kec in allKecamatan) {
      countsByKab[kec.kabKotaId] = (countsByKab[kec.kabKotaId] ?? 0) + 1;
    }

    // Kelompokkan hasil tersaring mengikuti urutan 12 kabupaten/kota di daftarKabKota
    final grouped = <KabKota, List<Kecamatan>>{};
    for (final kab in daftarKabKota) {
      final list = filteredKecamatan
          .where((k) => k.kabKotaId == kab.id)
          .toList(growable: false);
      if (list.isNotEmpty) {
        grouped[kab] = list;
      }
    }

    final hasActiveFilter =
        searchController.text.trim().isNotEmpty ||
        selectedKabKotaId != null ||
        statusFilter != null;

    return ColoredBox(
      key: const Key('kecamatan_list_panel'),
      color: ConceptBColors.warmWhite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Area Pencarian & Filter Kabupaten/Kota
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: const BoxDecoration(
              color: ConceptBColors.warmWhite,
              border: Border(
                bottom: BorderSide(color: ConceptBColors.hairlineRule),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search Field
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: ConceptBColors.ivoryBg.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ConceptBColors.hairlineRule),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: ConceptBColors.hijauTua,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          key: const Key('kec_search_field'),
                          controller: searchController,
                          onChanged: onSearchChanged,
                          style: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 13.5,
                            color: ConceptBColors.cokelatArang,
                          ),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: 'Cari nama atau kode kecamatan...',
                            hintStyle: TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 13,
                              color: ConceptBColors.mutedBrownInkAA,
                            ),
                          ),
                        ),
                      ),
                      if (searchController.text.isNotEmpty)
                        IconButton(
                          key: const Key('kec_search_clear_btn'),
                          tooltip: 'Hapus pencarian',
                          onPressed: onClearSearch,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: ConceptBColors.mutedBrownInkAA,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Dropdown Filter Kabupaten/Kota (nyaman untuk mouse Desktop & sentuh Mobile)
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: ConceptBColors.ivoryBg.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ConceptBColors.hairlineRule),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      key: const Key('kec_kab_dropdown'),
                      isExpanded: true,
                      value: selectedKabKotaId,
                      dropdownColor: ConceptBColors.warmWhite,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 19,
                        color: ConceptBColors.hijauTua,
                      ),
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 12.8,
                        fontWeight: FontWeight.w700,
                        color: ConceptBColors.cokelatArang,
                      ),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(
                            'Semua Kabupaten/Kota (${allKecamatan.length} Kec.)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        for (final kab in daftarKabKota)
                          DropdownMenuItem<int?>(
                            value: kab.id,
                            child: Text(
                              '${kab.namaLengkap} (${countsByKab[kab.id] ?? 0} Kec.)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: onSelectKabKota,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Chip cepat horizontal Kabupaten/Kota
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipButton(
                        chipKey: const Key('kec_kab_filter_all'),
                        label: 'Semua (${allKecamatan.length})',
                        selected: selectedKabKotaId == null,
                        onTap: () => onSelectKabKota(null),
                      ),
                      for (final kab in daftarKabKota) ...[
                        const SizedBox(width: 6),
                        _FilterChipButton(
                          chipKey: Key('kec_kab_filter_${kab.id}'),
                          label: '${kab.nama} (${countsByKab[kab.id] ?? 0})',
                          selected: selectedKabKotaId == kab.id,
                          onTap: () => onSelectKabKota(
                            selectedKabKotaId == kab.id ? null : kab.id,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Ringkasan hasil + filter status koordinat
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Menampilkan ${filteredKecamatan.length} kecamatan'
                        '${grouped.length == 1 ? ' · ${grouped.keys.first.namaLengkap}' : ' · ${grouped.length} kab/kota'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: ConceptBColors.mutedBrownInkAA,
                        ),
                      ),
                    ),
                    if (hasActiveFilter)
                      TextButton(
                        key: const Key('kec_reset_filter_btn'),
                        onPressed: onResetAll,
                        style: TextButton.styleFrom(
                          foregroundColor: ConceptBColors.maroonMelayu,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _StatusMiniChip(
                      label: 'Semua Status',
                      selected: statusFilter == null,
                      onTap: () => onSelectStatusFilter(null),
                    ),
                    _StatusMiniChip(
                      label: 'Kantor Camat',
                      selected:
                          statusFilter ==
                          StatusVerifikasiKoordinat.terverifikasiKantorCamat,
                      onTap: () => onSelectStatusFilter(
                        statusFilter ==
                                StatusVerifikasiKoordinat
                                    .terverifikasiKantorCamat
                            ? null
                            : StatusVerifikasiKoordinat
                                  .terverifikasiKantorCamat,
                      ),
                    ),
                    _StatusMiniChip(
                      label: 'Titik Poligon BIG',
                      selected:
                          statusFilter ==
                          StatusVerifikasiKoordinat.titikWilayahPoligonBig,
                      onTap: () => onSelectStatusFilter(
                        statusFilter ==
                                StatusVerifikasiKoordinat.titikWilayahPoligonBig
                            ? null
                            : StatusVerifikasiKoordinat.titikWilayahPoligonBig,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Daftar Kecamatan Terkelompok per Kabupaten/Kota
          Expanded(
            child: grouped.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_off_outlined,
                            size: 36,
                            color: ConceptBColors.mutedBrownRef,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Kecamatan tidak ditemukan',
                            style: AppTheme.editorialTitle(
                              fontSize: 18,
                              color: ConceptBColors.cokelatArang,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Coba ubah kata kunci pencarian atau pilih kabupaten/kota lainnya.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 12.5,
                              color: ConceptBColors.mutedBrownInkAA,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton(
                            onPressed: onResetAll,
                            style: FilledButton.styleFrom(
                              backgroundColor: ConceptBColors.hijauTua,
                              foregroundColor: ConceptBColors.warmWhite,
                            ),
                            child: const Text('Reset filter'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
                    children: [
                      for (final entry in grouped.entries) ...[
                        _KabKotaGroupHeader(
                          kabKota: entry.key,
                          shownCount: entry.value.length,
                          totalCount: countsByKab[entry.key.id] ?? 0,
                        ),
                        const SizedBox(height: 6),
                        for (final kec in entry.value) ...[
                          _KecamatanListTile(
                            tileContainerKey: itemKeys.putIfAbsent(
                              kec.id,
                              () => GlobalKey(debugLabel: 'tile_${kec.id}'),
                            ),
                            kecamatan: kec,
                            selected: kec.id == selectedKecamatanId,
                            onTap: () => onTapKecamatan(kec),
                          ),
                          const SizedBox(height: 6),
                        ],
                        const SizedBox(height: 8),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _KabKotaGroupHeader extends StatelessWidget {
  final KabKota kabKota;
  final int shownCount;
  final int totalCount;

  const _KabKotaGroupHeader({
    required this.kabKota,
    required this.shownCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ConceptBColors.ivoryBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: ConceptBColors.hairlineRule.withValues(alpha: 0.8),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: ConceptBColors.hijauTua,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              kabKota.namaLengkap,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: ConceptBColors.hijauTua,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            shownCount == totalCount
                ? '$totalCount Kec.'
                : '$shownCount/$totalCount Kec.',
            style: const TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ConceptBColors.mutedBrownInkAA,
            ),
          ),
        ],
      ),
    );
  }
}

class _KecamatanListTile extends StatelessWidget {
  final GlobalKey tileContainerKey;
  final Kecamatan kecamatan;
  final bool selected;
  final VoidCallback onTap;

  const _KecamatanListTile({
    required this.tileContainerKey,
    required this.kecamatan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isKantor = kecamatan.isKantorCamatResmi;
    final isValid = kecamatan.memilikiKoordinatValid;

    return Container(
      key: tileContainerKey,
      child: Material(
        color: selected
            ? ConceptBColors.maroonTint.withValues(alpha: 0.65)
            : ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          key: Key('kec_list_item_${kecamatan.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          hoverColor: ConceptBColors.ivoryBg.withValues(alpha: 0.7),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? ConceptBColors.maroonMelayu
                    : ConceptBColors.hairlineRule.withValues(alpha: 0.8),
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                // Indikator warna status koordinat
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selected
                        ? ConceptBColors.maroonMelayu
                        : (!isValid
                              ? ConceptBColors.disabledSurface
                              : (isKantor
                                    ? ConceptBColors.hijauTint
                                    : const Color(0xFFFAF0DC))),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    !isValid
                        ? Icons.help_outline_rounded
                        : (isKantor
                              ? Icons.location_city_rounded
                              : Icons.crop_free_rounded),
                    size: 15,
                    color: selected
                        ? ConceptBColors.warmWhite
                        : (!isValid
                              ? ConceptBColors.disabledIcon
                              : (isKantor
                                    ? ConceptBColors.hijauTua
                                    : const Color(0xFF966310))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kecamatan.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: const ['Roboto'],
                          fontSize: 13.5,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w700,
                          color: selected
                              ? ConceptBColors.maroonMelayu
                              : ConceptBColors.cokelatArang,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${kecamatan.kodeWilayah} · ${kecamatan.namaKabKota}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 11.2,
                          color: ConceptBColors.mutedBrownInkAA,
                        ),
                      ),
                      if (!isKantor) ...[
                        const SizedBox(height: 3),
                        Text(
                          isValid
                              ? 'Titik Poligon BIG · Bukan kantor camat'
                              : 'Koordinat belum terverifikasi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: const ['Roboto'],
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: isValid
                                ? const Color(0xFF8C5B0B)
                                : ConceptBColors.semanticError,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: selected
                      ? ConceptBColors.maroonMelayu
                      : ConceptBColors.mutedBrownRef,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final Key chipKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: selected ? ConceptBColors.hijauTua : ConceptBColors.ivoryBg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          key: chipKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected
                    ? ConceptBColors.hijauTua
                    : ConceptBColors.hairlineRule,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: const ['Roboto'],
                fontSize: 11.8,
                fontWeight: FontWeight.w700,
                color: selected
                    ? ConceptBColors.warmWhite
                    : ConceptBColors.cokelatArang,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusMiniChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusMiniChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: selected
                ? ConceptBColors.maroonTint
                : ConceptBColors.warmWhite,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected
                  ? ConceptBColors.maroonMelayu.withValues(alpha: 0.45)
                  : ConceptBColors.hairlineRule,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: const ['Roboto'],
              fontSize: 10.8,
              fontWeight: FontWeight.w700,
              color: selected
                  ? ConceptBColors.maroonMelayu
                  : ConceptBColors.mutedBrownInkAA,
            ),
          ),
        ),
      ),
    );
  }
}
