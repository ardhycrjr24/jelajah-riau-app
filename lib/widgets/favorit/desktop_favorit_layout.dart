// lib/widgets/favorit/desktop_favorit_layout.dart
// Galeri Favorit khusus Desktop Web (3–4 kolom) & Tablet (2 kolom) menggunakan
// kartu destinasi berfoto editorial (EditorialDestinationCard), bukan daftar mobile diperlebar.

import 'package:flutter/material.dart';

import '../../data/kab_kota_data.dart';
import '../../models/kab_kota.dart';
import '../../theme/app_theme.dart';
import '../../utils/responsive_layout.dart';
import '../editorial_destination_card.dart';

/// Galeri kartu destinasi favorit khusus Desktop (`>= 1024 px`) dan Tablet (`600–1023 px`).
class DesktopFavoritLayout extends StatelessWidget {
  final List<KabKota> daftarFavorit;
  final bool isDesktop;
  final ValueChanged<KabKota> onOpenDetail;

  const DesktopFavoritLayout({
    super.key,
    required this.daftarFavorit,
    required this.isDesktop,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = ResponsiveLayout.contentMaxWidthFor(screenWidth);
    final hPad = ResponsiveLayout.horizontalPaddingFor(screenWidth);
    final availableGridWidth = isDesktop
        ? (screenWidth - hPad * 2).clamp(600.0, maxWidth)
        : (screenWidth - ResponsiveLayout.navigationRailWidth - hPad * 2).clamp(
            480.0,
            maxWidth,
          );
    final columns = isDesktop
        ? ResponsiveLayout.gridColumnsForWidth(availableGridWidth)
        : 2;
    final imageHeight = columns >= 4 ? 170.0 : (isDesktop ? 186.0 : 164.0);
    final cardExtent = columns >= 4 ? 338.0 : (isDesktop ? 356.0 : 332.0);

    return ColoredBox(
      key: const Key('desktop_favorit_gallery'),
      color: ConceptBColors.ivoryBg,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  hPad,
                  isDesktop ? 34 : 22,
                  hPad,
                  40,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'KOLEKSI TERSIMPAN · LOKAL & SINKRONISASI',
                                    style: TextStyle(
                                      fontFamily: AppTheme.uiFontFamily,
                                      fontFamilyFallback: ['Roboto'],
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5,
                                      color: ConceptBColors.hijauTua,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Wilayah Favorit Anda',
                                    style: AppTheme.editorialTitle(
                                      fontSize: isDesktop ? 34 : 26,
                                      height: 1.15,
                                      color: ConceptBColors.cokelatArang,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Wilayah Riau yang Anda simpan di perangkat (${daftarFavorit.length} dari ${daftarKabKota.length} wilayah).',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.uiFontFamily,
                                      fontFamilyFallback: ['Roboto'],
                                      fontSize: 13.5,
                                      color: ConceptBColors.mutedBrownInkAA,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: ConceptBColors.maroonTint,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: ConceptBColors.maroonMelayu.withValues(
                                    alpha: 0.25,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.favorite_rounded,
                                    size: 16,
                                    color: ConceptBColors.maroonMelayu,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${daftarFavorit.length} / ${daftarKabKota.length} Tersimpan',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.uiFontFamily,
                                      fontFamilyFallback: ['Roboto'],
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: ConceptBColors.maroonMelayu,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 20,
                        mainAxisExtent: cardExtent,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = daftarFavorit[index];
                          return EditorialDestinationCard(
                            kabKota: item,
                            imageHeight: imageHeight,
                            showFavoriteIndicator: true,
                            isFavorite: true,
                            onTap: () => onOpenDetail(item),
                          );
                        },
                        childCount: daftarFavorit.length,
                      ),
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
