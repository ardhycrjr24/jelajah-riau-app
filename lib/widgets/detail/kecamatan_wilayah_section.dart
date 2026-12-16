// lib/widgets/detail/kecamatan_wilayah_section.dart
// Section hierarki administratif pada Detail Kabupaten/Kota:
// daftar seluruh kecamatan di wilayah tersebut, lengkap dengan pencarian lokal,
// jumlah kecamatan, status koordinat, dan navigasi ke detail kecamatan.
//
// Layout responsif mengikuti lebar area konten (bukan lebar layar):
// - < 560 px  : satu kolom (daftar vertikal nyaman)
// - 560–839 px: dua kolom
// - >= 840 px : tiga kolom
// Dataset tunggal: `daftarKecamatanRiau` (172 kecamatan BIG), tanpa duplikasi.

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../data/kecamatan_data.dart';
import '../../models/kab_kota.dart';
import '../../models/kecamatan.dart';
import '../../screens/kecamatan_detail_screen.dart';
import '../../theme/app_theme.dart';
import '../pucuk_rebung_divider.dart';

/// Section "Kecamatan di Wilayah Ini" untuk halaman Detail Kabupaten/Kota.
class KecamatanWilayahSection extends StatefulWidget {
  final KabKota kabKota;

  /// Opsional: injeksi TileProvider peta untuk pengujian offline.
  final TileProvider? tileProvider;

  const KecamatanWilayahSection({
    super.key,
    required this.kabKota,
    this.tileProvider,
  });

  @override
  State<KecamatanWilayahSection> createState() =>
      _KecamatanWilayahSectionState();
}

class _KecamatanWilayahSectionState extends State<KecamatanWilayahSection> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Kecamatan> get _semua => kecamatanUntukKabKota(widget.kabKota.id);

  List<Kecamatan> get _terfilter {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _semua;
    return _semua
        .where(
          (item) =>
              item.nama.toLowerCase().contains(q) ||
              item.kodeWilayah.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  void _resetPencarian() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _bukaDetail(Kecamatan kecamatan) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KecamatanDetailScreen(
          kecamatan: kecamatan,
          tileProvider: widget.tileProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final semua = _semua;
    final hasil = _terfilter;

    return Column(
      key: const Key('kecamatan_wilayah_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const BintangSongketMark(size: 12),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'KECAMATAN DI WILAYAH INI',
                style: AppTheme.overline(
                  color: ConceptBColors.hijauTua,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            Container(
              key: const Key('kecamatan_wilayah_count'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: ConceptBColors.maroonTint,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: ConceptBColors.maroonMelayu.withValues(alpha: 0.22),
                ),
              ),
              child: Text(
                '${semua.length} KECAMATAN',
                style: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: ConceptBColors.maroonMelayu,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Kecamatan di Wilayah Ini',
          style: AppTheme.editorialTitle(
            fontSize: 26,
            height: 1.12,
            color: ConceptBColors.cokelatArang,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${semua.length} kecamatan administratif · ${widget.kabKota.namaLengkap}',
          style: const TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 12.5,
            height: 1.4,
            color: ConceptBColors.mutedBrownInkAA,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('kecamatan_wilayah_search'),
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          textInputAction: TextInputAction.search,
          style: const TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 14,
            color: ConceptBColors.cokelatArang,
          ),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Cari kecamatan di ${widget.kabKota.nama}...',
            hintStyle: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: const ['Roboto'],
              fontSize: 13.5,
              color: ConceptBColors.mutedBrownInkAA.withValues(alpha: 0.85),
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              size: 20,
              color: ConceptBColors.hijauTua,
            ),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    key: const Key('kecamatan_wilayah_clear'),
                    tooltip: 'Hapus pencarian kecamatan',
                    onPressed: _resetPencarian,
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: ConceptBColors.cokelatArang,
                    ),
                  ),
            filled: true,
            fillColor: ConceptBColors.warmWhite,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: ConceptBColors.hairlineRule),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: ConceptBColors.hijauTua,
                width: 1.4,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (hasil.isEmpty)
          Container(
            key: const Key('kecamatan_wilayah_empty'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: ConceptBColors.warmWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ConceptBColors.hairlineRule),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.search_off_rounded,
                  size: 26,
                  color: ConceptBColors.hijauTua,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tidak ada kecamatan yang cocok',
                  textAlign: TextAlign.center,
                  style: AppTheme.editorialTitle(
                    fontSize: 17,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tidak ditemukan kecamatan dengan kata kunci "${_query.trim()}" di ${widget.kabKota.namaLengkap}.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 12,
                    height: 1.45,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: _resetPencarian,
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: const Text('Reset pencarian'),
                  style: TextButton.styleFrom(
                    foregroundColor: ConceptBColors.hijauTua,
                  ),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final lebar = constraints.maxWidth;
              final kolom = lebar >= 840
                  ? 3
                  : lebar >= 560
                  ? 2
                  : 1;
              final lebarKartu = (lebar - gap * (kolom - 1)) / kolom;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final item in hasil)
                    SizedBox(
                      width: lebarKartu,
                      child: _KecamatanCard(
                        kecamatan: item,
                        onTap: () => _bukaDetail(item),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

/// Kartu ringkas satu kecamatan pada section Detail Kabupaten/Kota.
class _KecamatanCard extends StatelessWidget {
  final Kecamatan kecamatan;
  final VoidCallback onTap;

  const _KecamatanCard({required this.kecamatan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final luas = kecamatan.luasKm2;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('kecamatan_card_${kecamatan.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            color: ConceptBColors.warmWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ConceptBColors.hairlineRule),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                kecamatan.kodeWilayah,
                style: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: ConceptBColors.hijauTua,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      kecamatan.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.editorialTitle(
                        fontSize: 17,
                        height: 1.15,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: ConceptBColors.maroonMelayu,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 5,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusBadge(kecamatan: kecamatan),
                  if (luas != null && luas > 0)
                    Text(
                      '${luas.toStringAsFixed(2)} km²',
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 11,
                        color: ConceptBColors.mutedBrownInkAA,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lencana status koordinat yang membedakan kantor camat, titik poligon, dan belum terverifikasi.
class _StatusBadge extends StatelessWidget {
  final Kecamatan kecamatan;

  const _StatusBadge({required this.kecamatan});

  @override
  Widget build(BuildContext context) {
    late final Color warna;
    late final Color latar;
    switch (kecamatan.statusVerifikasi) {
      case StatusVerifikasiKoordinat.terverifikasiKantorCamat:
        warna = ConceptBColors.hijauTua;
        latar = const Color(0xFFE3EDE7);
      case StatusVerifikasiKoordinat.titikWilayahPoligonBig:
        warna = const Color(0xFF7A5A14);
        latar = const Color(0xFFF4E9CF);
      case StatusVerifikasiKoordinat.belumTerverifikasi:
        warna = ConceptBColors.mutedBrownInkAA;
        latar = const Color(0xFFEFE9DF);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        kecamatan.labelStatusSingkat,
        style: TextStyle(
          fontFamily: AppTheme.uiFontFamily,
          fontFamilyFallback: const ['Roboto'],
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: warna,
        ),
      ),
    );
  }
}
