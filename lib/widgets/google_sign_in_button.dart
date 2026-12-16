// lib/widgets/google_sign_in_button.dart
// Tombol autentikasi Google resmi V4 Concept B dengan logo Google "G" empat warna
// di atas tombol putih dengan border tipis (`#D4C5B1`).

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tombol autentikasi Google standar lintas platform (Android, Mobile Web, Tablet, Desktop).
///
/// Menggunakan aset logo resmi Google empat warna (`assets/images/google_g_logo.png`),
/// tidak pernah menggunakan ikon Chrome, browser, maupun huruf monokrom.
class GoogleSignInButton extends StatelessWidget {
  static const String officialLogoAsset = 'assets/images/google_g_logo.png';

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;

  const GoogleSignInButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.height = ConceptBMetrics.buttonHeight,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: ConceptBColors.cokelatArang,
          disabledBackgroundColor: ConceptBColors.ivoryBg,
          disabledForegroundColor: ConceptBColors.mutedBrownInkAA,
          elevation: 0,
          side: const BorderSide(
            color: ConceptBColors.hairlineRule,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: const TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ConceptBColors.hijauTua,
                ),
              )
            else
              Image.asset(
                officialLogoAsset,
                key: const Key('google_official_g_logo'),
                width: 20,
                height: 20,
                fit: BoxFit.contain,
                semanticLabel: 'Logo Google',
              ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
