// lib/widgets/navigation/desktop_navigation.dart
// Bilah navigasi global bergaya editorial portal khusus Desktop Web (>= 1024 px):
// - Tinggi 84 px (2.5 px pita tipis Emas Songket di tepi atas + 80.5 px masthead
//   Warm White #FFFCF6 + 1 px hairline & bayangan halus).
// - Kiri: Medali melingkar Lancang Kuning + wordmark editorial Playfair Display
//   "Jelajah Riau" & subtitle "ATLAS BUDAYA · PROVINSI RIAU".
// - Tengah: Navigasi horizontal editorial (Jelajah, Favorit dengan counter subtil,
//   Profil) tanpa tombol kapsul — memakai bottom indicator Maroon Melayu & hover halus.
// - Kanan: Utility tipografis "12 Wilayah", pemisah hairline vertikal, dan pemicu
//   dropdown akun borderless dengan avatar, identitas, dan menu akun lengkap.

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../utils/responsive_layout.dart';
import '../jelajah_crest.dart';

/// Top global navigation bar bergaya portal wisata editorial khusus Desktop Web (`>= 1024 px`).
class DesktopNavigation extends StatelessWidget {
  /// Tinggi total masthead Desktop (berada dalam rentang 80–88 px).
  static const double navbarHeight = 84.0;
  static const double _topGoldTrimHeight = 2.5;
  static const double _bottomHairlineHeight = 1.0;

  final int selectedIndex;
  final int favoritCount;
  final String email;
  final String? displayName;
  final ValueChanged<int> onSelectTab;

  const DesktopNavigation({
    super.key,
    required this.selectedIndex,
    required this.favoritCount,
    required this.email,
    this.displayName,
    required this.onSelectTab,
  });

  String _formatDisplayHandle(String rawEmail) {
    final custom = displayName?.trim() ?? '';
    if (custom.isNotEmpty) return custom;
    final trimmed = rawEmail.trim();
    if (trimmed.isEmpty) return 'Penjelajah';
    final local = trimmed.split('@').first.trim();
    if (local.isEmpty) return 'Penjelajah';
    final parts = local
        .split(RegExp(r'[._\-]+'))
        .where((segment) => segment.isNotEmpty)
        .map(
          (segment) =>
              segment[0].toUpperCase() +
              (segment.length > 1 ? segment.substring(1) : ''),
        )
        .toList();
    return parts.isEmpty ? local : parts.join(' ');
  }

  String _formatInitials(String rawEmail) {
    final custom = displayName?.trim() ?? '';
    if (custom.isNotEmpty) {
      final words = custom
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .toList();
      if (words.length >= 2) {
        return '${words[0][0]}${words[1][0]}'.toUpperCase();
      }
      return custom.substring(0, custom.length >= 2 ? 2 : 1).toUpperCase();
    }
    final trimmed = rawEmail.trim();
    if (trimmed.isEmpty) return 'JR';
    final local = trimmed.split('@').first.trim();
    if (local.isEmpty) return 'JR';
    return local.substring(0, local.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isLargeDesktop =
        screenWidth >= ResponsiveLayout.largeDesktopBreakpoint;
    final isCompactDesktop = screenWidth < 1200;
    final maxWidth = ResponsiveLayout.contentMaxWidthFor(screenWidth);
    final horizontalPad = ResponsiveLayout.horizontalPaddingFor(screenWidth);
    final navSpacing = isLargeDesktop ? 42.0 : (isCompactDesktop ? 22.0 : 34.0);
    final innerBarHeight =
        navbarHeight - _topGoldTrimHeight - _bottomHairlineHeight;

    final displayName = _formatDisplayHandle(email);
    final initials = _formatInitials(email);

    return DecoratedBox(
      key: const Key('desktop_canopy_nav'),
      decoration: const BoxDecoration(
        color: ConceptBColors.warmWhite,
        boxShadow: [
          BoxShadow(
            color: Color(0x0E172722),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Aksen garis tipis Emas Songket di tepi atas masthead editorial
          Container(
            height: _topGoldTrimHeight,
            width: double.infinity,
            color: ConceptBColors.emasSongket,
          ),
          // Konten Masthead Editorial (80.5 px) — padding horizontal di dalam
          // ConstrainedBox agar tepi kiri Brand & tepi kanan Akun sejajar persis
          // dengan grid konten Homepage, Favorit, dan Profil di 1366, 1440, & 1920 px.
          SizedBox(
            height: innerBarHeight,
            width: double.infinity,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // 1. Area Kiri — Brand Editorial (Medali Lancang Kuning + Wordmark)
                      _EditorialBrandMark(
                        isLargeDesktop: isLargeDesktop,
                        onTap: () => onSelectTab(0),
                      ),

                      // 2. Area Tengah — Primary Horizontal Navigation (tanpa kapsul)
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _EditorialNavItem(
                                  linkKey: const Key('desktop_nav_jelajah'),
                                  barHeight: innerBarHeight,
                                  icon: Icons.explore_outlined,
                                  selectedIcon: Icons.explore_rounded,
                                  label: 'Jelajah',
                                  selected: selectedIndex == 0,
                                  onTap: () => onSelectTab(0),
                                ),
                                SizedBox(width: navSpacing),
                                _EditorialNavItem(
                                  linkKey: const Key('desktop_nav_favorit'),
                                  barHeight: innerBarHeight,
                                  icon: Icons.favorite_border_rounded,
                                  selectedIcon: Icons.favorite_rounded,
                                  label: 'Favorit',
                                  badgeCount: favoritCount,
                                  selected: selectedIndex == 1,
                                  onTap: () => onSelectTab(1),
                                ),
                                SizedBox(width: navSpacing),
                                _EditorialNavItem(
                                  linkKey: const Key('desktop_nav_profil'),
                                  barHeight: innerBarHeight,
                                  icon: Icons.person_outline_rounded,
                                  selectedIcon: Icons.person_rounded,
                                  label: 'Profil',
                                  selected: selectedIndex == 2,
                                  onTap: () => onSelectTab(2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // 3. Area Kanan — Utility Subtil & Account Dropdown
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isCompactDesktop) ...[
                            const _RegionsUtilityCue(),
                            SizedBox(width: isLargeDesktop ? 22 : 16),
                            Container(
                              width: 1,
                              height: 26,
                              color: ConceptBColors.hairlineRule,
                            ),
                            SizedBox(width: isLargeDesktop ? 18 : 14),
                          ],
                          _DesktopAccountDropdown(
                            initials: initials,
                            displayName: displayName,
                            email: email,
                            selectedIndex: selectedIndex,
                            favoritCount: favoritCount,
                            showEmailSubtitle: !isCompactDesktop,
                            onSelectTab: onSelectTab,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Hairline arsitektural tipis di tepi bawah masthead
          Container(
            height: _bottomHairlineHeight,
            width: double.infinity,
            color: ConceptBColors.hairlineRule,
          ),
        ],
      ),
    );
  }
}

/// Identitas brand editorial kiri: medali melingkar Lancang Kuning + wordmark Playfair Display.
class _EditorialBrandMark extends StatefulWidget {
  final bool isLargeDesktop;
  final VoidCallback onTap;

  const _EditorialBrandMark({
    required this.isLargeDesktop,
    required this.onTap,
  });

  @override
  State<_EditorialBrandMark> createState() => _EditorialBrandMarkState();
}

class _EditorialBrandMarkState extends State<_EditorialBrandMark> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final sealSize = widget.isLargeDesktop ? 46.0 : 44.0;
    final titleSize = widget.isLargeDesktop ? 24.0 : 22.5;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: _hovered ? 0.88 : 1.0,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Medali bundar Hijau Tua + cincin tipis Emas Songket
                Container(
                  width: sealSize,
                  height: sealSize,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ConceptBColors.hijauTua,
                    border: Border.all(
                      color: ConceptBColors.emasSongket,
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x16174C3C),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const JelajahCrest(size: 30),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Jelajah Riau',
                      style: AppTheme.editorialTitle(
                        fontSize: titleSize,
                        height: 1.08,
                        letterSpacing: -0.25,
                        color: ConceptBColors.hijauTua,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'ATLAS BUDAYA · PROVINSI RIAU',
                      style: TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 9.8,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.65,
                        color: ConceptBColors.mutedBrownInkAA,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tautan navigasi horizontal bergaya portal editorial: tanpa kapsul, memakai
/// indikator garis bawah Maroon Melayu pada state aktif dan hover halus.
class _EditorialNavItem extends StatefulWidget {
  final Key linkKey;
  final double barHeight;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int? badgeCount;
  final bool selected;
  final VoidCallback onTap;

  const _EditorialNavItem({
    required this.linkKey,
    required this.barHeight,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  @override
  State<_EditorialNavItem> createState() => _EditorialNavItemState();
}

class _EditorialNavItemState extends State<_EditorialNavItem> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected;
    final highlighted = active || _hovered || _focused;
    final count = widget.badgeCount ?? 0;

    final textColor = active
        ? ConceptBColors.hijauTua
        : (highlighted
              ? ConceptBColors.hijauTua
              : ConceptBColors.mutedBrownInkAA);
    final iconColor = active
        ? ConceptBColors.maroonMelayu
        : (highlighted
              ? ConceptBColors.hijauTua
              : ConceptBColors.mutedBrownRef);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Focus(
        onFocusChange: (value) => setState(() => _focused = value),
        child: Semantics(
          button: true,
          selected: active,
          label: count > 0 ? '${widget.label} ($count)' : widget.label,
          child: InkWell(
            key: widget.linkKey,
            onTap: widget.onTap,
            splashColor: ConceptBColors.hijauTua.withValues(alpha: 0.06),
            hoverColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: SizedBox(
              height: widget.barHeight,
              child: IntrinsicWidth(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Label + ikon subtil + counter koleksi subtil
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            active ? widget.selectedIcon : widget.icon,
                            size: 17,
                            color: iconColor,
                          ),
                          const SizedBox(width: 8),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 160),
                            style: TextStyle(
                              fontFamily: AppTheme.uiFontFamily,
                              fontFamilyFallback: const ['Roboto'],
                              fontSize: 14.5,
                              letterSpacing: 0.2,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: textColor,
                            ),
                            child: Text(widget.label),
                          ),
                          if (count > 0) ...[
                            const SizedBox(width: 7),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6.5,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? ConceptBColors.maroonTint
                                    : ConceptBColors.ivoryBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: active
                                      ? ConceptBColors.maroonUnderline
                                            .withValues(alpha: 0.65)
                                      : ConceptBColors.hairlineRule,
                                  width: 0.9,
                                ),
                              ),
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFontFamily,
                                  fontFamilyFallback: const ['Roboto'],
                                  fontSize: 11,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? ConceptBColors.maroonMelayu
                                      : ConceptBColors.mutedBrownInkAA,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Indikator bawah editorial: Maroon Melayu saat aktif, Emas Songket tipis saat hover/focus
                    Positioned(
                      left: 2,
                      right: 2,
                      bottom: 0,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        height: active ? 2.8 : (_hovered || _focused ? 2.0 : 0),
                        decoration: BoxDecoration(
                          color: active
                              ? ConceptBColors.maroonMelayu
                              : ConceptBColors.emasSongket.withValues(
                                  alpha: 0.85,
                                ),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(2),
                          ),
                        ),
                      ),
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

/// Elemen utility tipografis halus "12 Wilayah" tanpa border chip tebal.
class _RegionsUtilityCue extends StatelessWidget {
  const _RegionsUtilityCue();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Cakupan direktori resmi 12 kabupaten & kota Provinsi Riau',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: ConceptBColors.emasSongket,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            '12 Wilayah',
            style: TextStyle(
              fontFamily: AppTheme.uiFontFamily,
              fontFamilyFallback: ['Roboto'],
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.25,
              color: ConceptBColors.hijauNavInactive,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pemicu dropdown akun editorial (borderless saat diam, hover wash lembut Warm Ivory).
class _DesktopAccountDropdown extends StatefulWidget {
  final String initials;
  final String displayName;
  final String email;
  final int selectedIndex;
  final int favoritCount;
  final bool showEmailSubtitle;
  final ValueChanged<int> onSelectTab;

  const _DesktopAccountDropdown({
    required this.initials,
    required this.displayName,
    required this.email,
    required this.selectedIndex,
    required this.favoritCount,
    required this.showEmailSubtitle,
    required this.onSelectTab,
  });

  @override
  State<_DesktopAccountDropdown> createState() =>
      _DesktopAccountDropdownState();
}

class _DesktopAccountDropdownState extends State<_DesktopAccountDropdown> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: PopupMenuButton<int>(
        key: const Key('desktop_account_menu_btn'),
        tooltip: 'Menu akun',
        offset: const Offset(0, 56),
        constraints: const BoxConstraints(minWidth: 256, maxWidth: 304),
        color: ConceptBColors.warmWhite,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: const Color(0x22172722),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: ConceptBColors.hairlineRule),
        ),
        onSelected: widget.onSelectTab,
        itemBuilder: (_) => [
          PopupMenuItem<int>(
            enabled: false,
            height: 54,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: ConceptBColors.cokelatArang,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 11.5,
                    color: ConceptBColors.mutedBrownInkAA,
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(height: 8),
          PopupMenuItem<int>(
            value: 0,
            child: Row(
              children: [
                const Icon(
                  Icons.explore_outlined,
                  size: 18,
                  color: ConceptBColors.hijauTua,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Jelajah 12 Wilayah',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: const ['Roboto'],
                      fontWeight: widget.selectedIndex == 0
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: ConceptBColors.cokelatArang,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuItem<int>(
            value: 1,
            child: Row(
              children: [
                const Icon(
                  Icons.favorite_outline_rounded,
                  size: 18,
                  color: ConceptBColors.maroonMelayu,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Wilayah Favorit (${widget.favoritCount})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: const ['Roboto'],
                      fontWeight: widget.selectedIndex == 1
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: ConceptBColors.cokelatArang,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(height: 8),
          PopupMenuItem<int>(
            value: 2,
            child: Row(
              children: [
                const Icon(
                  Icons.manage_accounts_outlined,
                  size: 18,
                  color: ConceptBColors.hijauTua,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Profil & Pengaturan Akun',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.uiFontFamily,
                      fontFamilyFallback: const ['Roboto'],
                      fontWeight: widget.selectedIndex == 2
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: ConceptBColors.cokelatArang,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(6, 6, 10, 6),
          decoration: BoxDecoration(
            color: _hovered
                ? ConceptBColors.ivoryBg
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar bundar Hijau Tua dengan aksen tipis Emas Songket
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ConceptBColors.hijauTua,
                  border: Border.all(
                    color: ConceptBColors.emasSongket.withValues(alpha: 0.85),
                    width: 1.3,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.initials,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: ConceptBColors.warmWhite,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 168),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 13,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        color: ConceptBColors.cokelatArang,
                      ),
                    ),
                    if (widget.showEmailSubtitle) ...[
                      const SizedBox(height: 1.5),
                      Text(
                        widget.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 11,
                          height: 1.15,
                          color: ConceptBColors.mutedBrownInkAA,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: _hovered
                    ? ConceptBColors.hijauTua
                    : ConceptBColors.mutedBrownInkAA,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
