// lib/widgets/editorial_destination_card.dart
// Kartu destinasi editorial vertikal khusus grid Desktop Web & Tablet
// (foto 16:10 dominan, hover elevation & zoom halus, keyboard focus, metadata koridor).

import 'package:flutter/material.dart';

import '../data/kab_kota_koridor.dart';
import '../data/kab_kota_photos.dart';
import '../models/kab_kota.dart';
import '../theme/app_theme.dart';

/// Kartu destinasi editorial untuk tata letak multi-kolom (Tablet 2 kolom,
/// Laptop/Desktop 3 kolom, Desktop besar 4 kolom) pada Homepage, hasil pencarian,
/// dan galeri Favorit.
///
/// Dirancang khusus untuk interaksi mouse & keyboard pada layar lebar — bukan
/// baris daftar mobile yang diperlebar.
class EditorialDestinationCard extends StatefulWidget {
  final KabKota kabKota;
  final VoidCallback onTap;
  final double imageHeight;
  final bool showFavoriteIndicator;
  final bool isFavorite;

  const EditorialDestinationCard({
    super.key,
    required this.kabKota,
    required this.onTap,
    this.imageHeight = 176,
    this.showFavoriteIndicator = false,
    this.isFavorite = false,
  });

  @override
  State<EditorialDestinationCard> createState() =>
      _EditorialDestinationCardState();
}

class _EditorialDestinationCardState extends State<EditorialDestinationCard> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final kabKota = widget.kabKota;
    final photoMeta = fotoUntukKabKota(kabKota.id);
    final koridor = koridorUntukKabKota(kabKota.id);
    final isKota = kabKota.jenis.toLowerCase() == 'kota';
    final badgeBg = isKota
        ? ConceptBColors.maroonMelayu
        : ConceptBColors.hijauTua;
    final ringkasan = photoMeta?.ringkasanSingkat ?? kabKota.deskripsi;
    final activeBorderColor = _isFocused
        ? ConceptBColors.emasSongket
        : (_isHovered
              ? ConceptBColors.pressedBorder
              : ConceptBColors.hairlineRule);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _isHovered ? -3.0 : 0.0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: ConceptBColors.cokelatArang.withValues(
                alpha: _isHovered ? 0.13 : 0.05,
              ),
              blurRadius: _isHovered ? 20 : 10,
              spreadRadius: -3,
              offset: Offset(0, _isHovered ? 10 : 4),
            ),
          ],
        ),
        child: Material(
          color: ConceptBColors.warmWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: activeBorderColor,
              width: _isFocused ? 2.0 : 1.0,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            onFocusChange: (focused) => setState(() => _isFocused = focused),
            splashColor: ConceptBColors.maroonTint,
            hoverColor: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Area foto destinasi dominan dengan zoom hover halus & lencana jenis
                SizedBox(
                  height: widget.imageHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _isHovered ? 1.04 : 1.0,
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOut,
                        child: photoMeta != null
                            ? Image.asset(
                                photoMeta.assetPath,
                                fit: BoxFit.cover,
                                alignment: photoMeta.alignment,
                                errorBuilder: (_, _, _) => const ColoredBox(
                                  color: ConceptBColors.hijauTua,
                                ),
                              )
                            : const ColoredBox(color: ConceptBColors.hijauTua),
                      ),
                      // Scrim lembut di atas dan bawah agar lencana selalu terbaca
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x55102921),
                              Color(0x00000000),
                              Color(0x66102921),
                            ],
                            stops: [0.0, 0.45, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            kabKota.jenis.toUpperCase(),
                            style: const TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: ['Roboto'],
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              color: ConceptBColors.warmWhite,
                            ),
                          ),
                        ),
                      ),
                      if (widget.showFavoriteIndicator && widget.isFavorite)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: ConceptBColors.warmWhite.withValues(
                                alpha: 0.92,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              size: 16,
                              color: ConceptBColors.maroonMelayu,
                            ),
                          ),
                        ),
                      Positioned(
                        bottom: 10,
                        left: 12,
                        right: 12,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${formatLintangSingkat(kabKota.lat)} · ${formatBujurSingkat(kabKota.lon)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                  color: ConceptBColors.warmWhite,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Konten editorial kartu
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KORIDOR ${koridor.kodeRomawi} · ${koridor.labelSingkat.toUpperCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            color: ConceptBColors.mutedBrownInkAA,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          kabKota.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.editorialTitle(
                            fontSize: 20,
                            height: 1.18,
                            color: ConceptBColors.cokelatArang,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ibu Kota: ${kabKota.ibukota}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppTheme.uiFontFamily,
                            fontFamilyFallback: ['Roboto'],
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: ConceptBColors.hijauTua,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Text(
                            ringkasan,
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
                        const Divider(
                          height: 16,
                          thickness: 1,
                          color: ConceptBColors.hairlineRule,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Lembar ${kabKota.id.toString().padLeft(2, '0')} / 12',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: ['Roboto'],
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: ConceptBColors.mutedBrownInkAA,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Buka atlas',
                                  style: TextStyle(
                                    fontFamily: AppTheme.uiFontFamily,
                                    fontFamilyFallback: const ['Roboto'],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _isHovered
                                        ? ConceptBColors.maroonPressed
                                        : ConceptBColors.maroonMelayu,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                AnimatedSlide(
                                  offset: _isHovered
                                      ? const Offset(0.18, 0)
                                      : Offset.zero,
                                  duration: const Duration(milliseconds: 160),
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: _isHovered
                                        ? ConceptBColors.maroonPressed
                                        : ConceptBColors.maroonMelayu,
                                  ),
                                ),
                              ],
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
      ),
    );
  }
}
