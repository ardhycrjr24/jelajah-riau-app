// lib/widgets/kab_kota_card.dart
// Kartu destinasi reusable Jelajah Riau V2.1 (Premium Tourism Editorial — Melayu Lancang Kuning).
// Mendukung varian Wide (foto kiri/kanan) dan Compact (2 kolom) dengan foto dokumentasi asli,
// tanpa menambahkan fitur opsional seperti ikon favorit di dalam kartu.

import 'package:flutter/material.dart';

import '../data/kab_kota_koridor.dart';
import '../data/kab_kota_photos.dart';
import '../models/kab_kota.dart';
import '../theme/app_theme.dart';

/// Varian tata letak editorial untuk [KabKotaCard].
enum KabKotaCardVariant {
  /// Kartu horizontal penuh dengan foto di sisi kiri (default untuk hasil cari & Favorit).
  wideLeft,

  /// Kartu horizontal penuh dengan foto di sisi kanan dan permukaan hangat `#FBF7EE`.
  wideRight,

  /// Kartu vertikal ringkas untuk pasangan 2 kolom.
  compact,

  /// Baris direktori koridor Concept B (foto lengkung kiri, judul serif, ibu kota, & chevron Marun).
  atlasRow,
}

/// Kartu kabupaten/kota editorial berbasis Material 3 (`Material` + `InkWell`).
/// Tetap mempertahankan parameter wajib [kabKota] dan [onTap] agar 100% kompatibel
/// dengan pemakaian ulang pada `DaftarScreen` (P8) dan `FavoritScreen` (P11).
class KabKotaCard extends StatelessWidget {
  final KabKota kabKota;
  final VoidCallback onTap;
  final KabKotaCardVariant variant;
  final double? compactImageHeight;
  final double? wideHeight;
  final bool isLastInGroup;

  const KabKotaCard({
    super.key,
    required this.kabKota,
    required this.onTap,
    this.variant = KabKotaCardVariant.wideLeft,
    this.compactImageHeight,
    this.wideHeight,
    this.isLastInGroup = false,
  });

  @override
  Widget build(BuildContext context) {
    final photoMeta = fotoUntukKabKota(kabKota.id);
    if (variant == KabKotaCardVariant.atlasRow) {
      return _buildAtlasRow(photoMeta);
    }

    final isKota = kabKota.jenis.toLowerCase() == 'kota';
    final overlineColor = isKota
        ? ConceptBColors.maroonMelayu
        : ConceptBColors.hijauTua;
    final surfaceColor = variant == KabKotaCardVariant.wideRight
        ? AppColors.cardAltSurface
        : ConceptBColors.warmWhite;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
        boxShadow: [
          BoxShadow(
            color: ConceptBColors.cokelatArang.withValues(alpha: 0.06),
            blurRadius: 10,
            spreadRadius: -2,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
          side: const BorderSide(color: ConceptBColors.hairlineRule),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: ConceptBColors.maroonTint,
          highlightColor: ConceptBColors.warmSand.withValues(alpha: 0.5),
          child: variant == KabKotaCardVariant.compact
              ? _buildCompactContent(photoMeta, overlineColor)
              : _buildWideContent(photoMeta, overlineColor),
        ),
      ),
    );
  }

  /// Baris direktori koridor Concept B (*Modern Cultural Atlas*):
  /// latar `#FFFCF6`, foto berlengkung kiri `[16, 2, 2, 2]`, nama serif,
  /// metadata `Ibu Kota: ...` + lintang geografis, dan chevron Marun.
  Widget _buildAtlasRow(KabKotaPhotoMeta? photoMeta) {
    final bottomRadius = isLastInGroup
        ? const Radius.circular(ConceptBMetrics.controlRadius)
        : Radius.zero;

    return Material(
      color: ConceptBColors.warmWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: bottomRadius,
          bottomRight: bottomRadius,
        ),
        side: const BorderSide(color: ConceptBColors.hairlineRule),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: ConceptBColors.maroonTint,
        highlightColor: ConceptBColors.warmSand.withValues(alpha: 0.45),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: ConceptBMetrics.minTouchTarget + 24,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(2),
                    bottomRight: Radius.circular(2),
                    bottomLeft: Radius.circular(2),
                  ),
                  child: SizedBox(
                    width: 56,
                    height: 50,
                    child: _FotoDestinasi(
                      kabKota: kabKota,
                      photoMeta: photoMeta,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kabKota.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.editorialTitle(
                          fontSize: 16,
                          height: 1.2,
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
                          fontSize: 12,
                          height: 1.32,
                          fontWeight: FontWeight.w600,
                          color: ConceptBColors.hijauTua,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${kabKota.jenis} · ${formatLintangSingkat(kabKota.lat)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 11,
                          height: 1.32,
                          color: ConceptBColors.mutedBrownInkAA,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: ConceptBColors.maroonMelayu,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWideContent(
    KabKotaPhotoMeta? photoMeta,
    Color overlineColor,
  ) {
    final isRight = variant == KabKotaCardVariant.wideRight;
    final minCardHeight = wideHeight ?? 108.0;
    final compactPadding = minCardHeight < 104 ? 8.0 : 10.0;
    final overlineText = photoMeta?.overlineWide ?? kabKota.jenis.toUpperCase();
    final ringkasan = photoMeta?.ringkasanSingkat ?? kabKota.deskripsi;

    final photoWidget = SizedBox(
      width: 110,
      child: _FotoDestinasi(
        kabKota: kabKota,
        photoMeta: photoMeta,
      ),
    );

    final textWidget = Expanded(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isRight ? 14 : 13,
          compactPadding,
          isRight ? 12 : 10,
          compactPadding,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    overlineText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.overline(
                      color: overlineColor,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    kabKota.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.editorialTitle(
                      fontSize: 17,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Ibu Kota: ${kabKota.ibukota}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: ['Roboto'],
                      fontSize: 11.5,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: AppColors.materialTeal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ringkasan,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: ['Roboto'],
                      fontSize: 11,
                      height: 1.35,
                      fontWeight: FontWeight.w400,
                      color: AppColors.secondaryInk,
                    ),
                  ),
                ],
              ),
            ),
            if (!isRight) ...[
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.materialTeal,
              ),
            ],
          ],
        ),
      ),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minCardHeight),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: isRight
              ? [textWidget, photoWidget]
              : [photoWidget, textWidget],
        ),
      ),
    );
  }

  Widget _buildCompactContent(
    KabKotaPhotoMeta? photoMeta,
    Color overlineColor,
  ) {
    final imageHeight = compactImageHeight ?? 102.0;
    final ringkasan = photoMeta?.ringkasanSingkat ?? kabKota.deskripsi;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: imageHeight,
          width: double.infinity,
          child: _FotoDestinasi(
            kabKota: kabKota,
            photoMeta: photoMeta,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kabKota.jenis.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.overline(
                  color: overlineColor,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                kabKota.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.editorialTitle(
                  fontSize: 16,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Ibu Kota: ${kabKota.ibukota}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontSize: 11.5,
                  height: 1.35,
                  fontWeight: FontWeight.w400,
                  color: AppColors.secondaryInk,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                ringkasan,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontSize: 11.5,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: AppColors.materialTeal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Menampilkan foto aset autentik dengan fallback monogram Riau Forest yang aman.
class _FotoDestinasi extends StatelessWidget {
  final KabKota kabKota;
  final KabKotaPhotoMeta? photoMeta;

  const _FotoDestinasi({
    required this.kabKota,
    required this.photoMeta,
  });

  @override
  Widget build(BuildContext context) {
    final meta = photoMeta;
    if (meta == null) {
      return _MonogramFallback(nama: kabKota.nama);
    }

    return Image.asset(
      meta.assetPath,
      fit: BoxFit.cover,
      alignment: meta.alignment,
      errorBuilder: (_, _, _) => _MonogramFallback(nama: kabKota.nama),
    );
  }
}

class _MonogramFallback extends StatelessWidget {
  final String nama;

  const _MonogramFallback({required this.nama});

  @override
  Widget build(BuildContext context) {
    final inisial = nama.length >= 2
        ? nama.substring(0, 2).toUpperCase()
        : (nama.isNotEmpty ? nama[0].toUpperCase() : '?');

    return ColoredBox(
      color: AppColors.riauForest,
      child: Center(
        child: Text(
          inisial,
          style: AppTheme.editorialTitle(
            fontSize: 22,
            color: AppColors.gading,
          ),
        ),
      ),
    );
  }
}
