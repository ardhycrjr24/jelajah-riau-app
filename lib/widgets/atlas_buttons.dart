// lib/widgets/atlas_buttons.dart
// Sistem tombol dan kontrol interaksi terpadu Jelajah Riau V4 Concept B
// (Button & Interaction Refinement Halaman 5): radius 10dp, inner radius 6dp,
// tinggi standar 48dp, dan area sentuh minimal 48 x 48 dp.

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tombol utama Concept B berwarna Merah Marun Melayu (`#8B2028`), tinggi `48 dp`,
/// radius `10 dp`, serta state `default`, `pressed`, `focused`, `loading`, dan `disabled`.
class AtlasPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? trailingIcon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? loadingLabel;

  const AtlasPrimaryButton({
    super.key,
    required this.label,
    this.trailingIcon,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    return FilledButton(
      onPressed: effectiveOnPressed,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(ConceptBMetrics.minTouchTarget, ConceptBMetrics.buttonHeight),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStateProperty.resolveWith((states) {
          final isFocused = states.contains(WidgetState.focused);
          return RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
            side: isFocused
                ? const BorderSide(color: ConceptBColors.hijauTua, width: 2)
                : BorderSide.none,
          );
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (isLoading) return ConceptBColors.maroonLoading;
          if (states.contains(WidgetState.disabled)) {
            return ConceptBColors.disabledFill;
          }
          if (states.contains(WidgetState.pressed)) {
            return ConceptBColors.maroonPressed;
          }
          return ConceptBColors.maroonMelayu;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (!isLoading && states.contains(WidgetState.disabled)) {
            return ConceptBColors.mutedBrownInkAA;
          }
          return ConceptBColors.warmWhite;
        }),
        overlayColor: WidgetStatePropertyAll(
          ConceptBColors.maroonPressed.withValues(alpha: 0.25),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.25,
          ),
        ),
      ),
      child: isLoading
          ? Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ConceptBColors.warmWhite,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    loadingLabel ?? 'Memproses…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 6),
                  Icon(trailingIcon, size: 17),
                ],
              ],
            ),
    );
  }
}

/// Tombol sekunder Concept B ber-outline Hijau Tua Melayu (`#174C3C`), tinggi `48 dp`,
/// radius `10 dp` (identik dengan [AtlasPrimaryButton]) dan tegas agar tidak tampak nonaktif.
class AtlasSecondaryButton extends StatelessWidget {
  final String label;
  final IconData? leadingIcon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? loadingLabel;

  const AtlasSecondaryButton({
    super.key,
    required this.label,
    this.leadingIcon,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    return OutlinedButton(
      onPressed: effectiveOnPressed,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(ConceptBMetrics.minTouchTarget, ConceptBMetrics.buttonHeight),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ConceptBMetrics.controlRadius),
          ),
        ),
        side: WidgetStateProperty.resolveWith((states) {
          if (!isLoading && states.contains(WidgetState.disabled)) {
            return const BorderSide(
              color: ConceptBColors.disabledBorder,
              width: 1,
            );
          }
          if (states.contains(WidgetState.focused)) {
            return const BorderSide(
              color: ConceptBColors.maroonMelayu,
              width: 2,
            );
          }
          return const BorderSide(
            color: ConceptBColors.hijauTua,
            width: 1.5,
          );
        }),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (isLoading) return ConceptBColors.hijauPressed;
          if (states.contains(WidgetState.disabled)) {
            return ConceptBColors.disabledSurface;
          }
          if (states.contains(WidgetState.pressed)) {
            return ConceptBColors.hijauPressed;
          }
          return ConceptBColors.warmWhite;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (!isLoading && states.contains(WidgetState.disabled)) {
            return ConceptBColors.mutedBrownInkAA;
          }
          return ConceptBColors.hijauTua;
        }),
        overlayColor: WidgetStatePropertyAll(
          ConceptBColors.hijauPressed.withValues(alpha: 0.7),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontFamilyFallback: ['Roboto'],
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.25,
          ),
        ),
      ),
      child: isLoading
          ? Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ConceptBColors.hijauTua,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    loadingLabel ?? 'Memproses…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  Icon(leadingIcon, size: 17),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );
  }
}

/// Tombol aksi ringan (tertiary) tanpa container berat, dengan garis bawah halus
/// dan ikon panah sebagai affordance interaksi yang jelas (`minHeight: 48 dp`).
class AtlasTertiaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color foregroundColor;
  final Color underlineColor;

  const AtlasTertiaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.foregroundColor = ConceptBColors.maroonMelayu,
    this.underlineColor = ConceptBColors.maroonUnderline,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(ConceptBMetrics.minTouchTarget, ConceptBMetrics.minTouchTarget),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        ),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: WidgetStateProperty.resolveWith((states) {
          final isFocused = states.contains(WidgetState.focused);
          return RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              ConceptBMetrics.controlInnerRadius,
            ),
            side: isFocused
                ? const BorderSide(color: ConceptBColors.hijauTua, width: 1.5)
                : BorderSide.none,
          );
        }),
        overlayColor: const WidgetStatePropertyAll(ConceptBColors.maroonWash),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return ConceptBColors.mutedBrownInkAA;
          }
          if (states.contains(WidgetState.pressed)) {
            return ConceptBColors.maroonPressed;
          }
          return foregroundColor;
        }),
      ),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: const ['Roboto'],
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: enabled
                          ? foregroundColor
                          : ConceptBColors.mutedBrownInkAA,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: enabled
                      ? foregroundColor
                      : ConceptBColors.mutedBrownInkAA,
                ),
              ],
            ),
            if (enabled) ...[
              const SizedBox(height: 3),
              Container(
                height: 1.2,
                color: underlineColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tombol ikon Concept B tepat `48 × 48 dp` dengan radius `10 dp` yang tetap
/// membungkus widget [IconButton] Material 3 (kompatibel dengan seluruh test P11).
class AtlasIconButton extends StatelessWidget {
  final Key? buttonKey;
  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isSelected;
  final bool isLoading;

  const AtlasIconButton({
    super.key,
    this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isSelected = false,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null && !isLoading;

    final Color bgColor;
    final Color borderColor;
    final double borderWidth;

    if (isLoading) {
      bgColor = ConceptBColors.warmSand;
      borderColor = ConceptBColors.hairlineRule;
      borderWidth = 1.0;
    } else if (isDisabled) {
      bgColor = ConceptBColors.disabledSurface;
      borderColor = ConceptBColors.hairlineRule;
      borderWidth = 1.0;
    } else if (isSelected) {
      bgColor = ConceptBColors.maroonTint;
      borderColor = ConceptBColors.maroonMelayu;
      borderWidth = 1.5;
    } else {
      bgColor = ConceptBColors.warmWhite;
      borderColor = ConceptBColors.hairlineRule;
      borderWidth = 1.0;
    }

    return SizedBox(
      width: ConceptBMetrics.minTouchTarget,
      height: ConceptBMetrics.minTouchTarget,
      child: IconButton(
        key: buttonKey,
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(
          minWidth: ConceptBMetrics.minTouchTarget,
          minHeight: ConceptBMetrics.minTouchTarget,
        ),
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed) && !isSelected) {
              return ConceptBColors.warmSand;
            }
            return bgColor;
          }),
          shape: WidgetStateProperty.resolveWith((states) {
            final isFocused = states.contains(WidgetState.focused);
            return RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                ConceptBMetrics.controlRadius,
              ),
              side: BorderSide(
                color: isFocused ? ConceptBColors.hijauTua : borderColor,
                width: isFocused ? 2.0 : borderWidth,
              ),
            );
          }),
          overlayColor: WidgetStatePropertyAll(
            isSelected
                ? ConceptBColors.maroonMelayu.withValues(alpha: 0.12)
                : ConceptBColors.warmSand.withValues(alpha: 0.7),
          ),
        ),
        icon: icon,
      ),
    );
  }
}
