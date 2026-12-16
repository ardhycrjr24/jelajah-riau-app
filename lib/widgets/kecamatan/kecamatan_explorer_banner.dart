// lib/widgets/kecamatan/kecamatan_explorer_banner.dart
// Kartu pemicu editorial untuk membuka Kecamatan Explorer dari Homepage maupun Detail Kab/Kota.

import 'package:flutter/material.dart';

import '../../data/kecamatan_data.dart';
import '../../models/kab_kota.dart';
import '../../theme/app_theme.dart';

/// Kartu pemicu editorial yang membuka `KecamatanExplorerScreen`, baik untuk seluruh
/// 172 kecamatan Provinsi Riau (dari Homepage) maupun terfilter per [kabKota] (dari Detail).
class KecamatanExplorerBanner extends StatelessWidget {
  final Key? buttonKey;
  final KabKota? kabKota;
  final VoidCallback onTap;
  final bool compact;

  const KecamatanExplorerBanner({
    super.key,
    this.buttonKey,
    this.kabKota,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final parent = kabKota;
    final jumlahKec = parent != null
        ? kecamatanUntukKabKota(parent.id).length
        : daftarKecamatanRiau.length;
    final eyebrow = parent != null
        ? 'KECAMATAN EXPLORER · DATA RESMI BIG'
        : 'FITUR INTERAKTIF · DATA RESMI BIG';
    final title = parent != null
        ? 'Jelajahi $jumlahKec Kecamatan di ${parent.namaLengkap}'
        : 'Kecamatan Explorer · $jumlahKec Kecamatan Riau';
    final subtitle = parent != null
        ? 'Lihat daftar lengkap kecamatan dan sebaran marker peta interaktif OpenStreetMap.'
        : 'Telusuri daftar seluruh 172 kecamatan di 12 kabupaten/kota lengkap dengan peta interaktif & sinkronisasi marker.';
    final ctaLabel = parent != null ? 'Buka Peta Kecamatan' : 'Buka Explorer';

    return Container(
      decoration: BoxDecoration(
        color: ConceptBColors.warmWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ConceptBColors.hairlineRule),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A172722),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(
            left: BorderSide(color: ConceptBColors.emasSongket, width: 4),
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 20,
          vertical: compact ? 14 : 16,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final useRow = !compact && constraints.maxWidth >= 520;
            final textBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    color: ConceptBColors.hijauTua,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: AppTheme.editorialTitle(
                    fontSize: compact ? 17 : 19,
                    height: 1.2,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 12.2,
                    height: 1.45,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
              ],
            );

            final actionButton = FilledButton.icon(
              key: buttonKey,
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: ConceptBColors.hijauTua,
                foregroundColor: ConceptBColors.warmWhite,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.map_outlined, size: 17),
              label: Text(
                ctaLabel,
                style: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );

            if (useRow) {
              return Row(
                children: [
                  Expanded(child: textBlock),
                  const SizedBox(width: 20),
                  actionButton,
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                textBlock,
                const SizedBox(height: 12),
                actionButton,
              ],
            );
          },
        ),
      ),
    );
  }
}
