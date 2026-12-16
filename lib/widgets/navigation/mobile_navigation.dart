// lib/widgets/navigation/mobile_navigation.dart
// Bottom NavigationBar Material 3 khusus pengalaman Mobile (< 600 px) —
// mempertahankan persis perilaku Android Concept B yang sudah lolos seluruh audit.

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Bilah navigasi bawah Material 3 khusus ponsel Android & Mobile Web.
class MobileNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelectTab;

  const MobileNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(
          height: 1,
          thickness: 1,
          color: ConceptBColors.hairlineRule,
        ),
        NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 68,
            backgroundColor: ConceptBColors.warmWhite,
            surfaceTintColor: Colors.transparent,
            indicatorColor: ConceptBColors.maroonTint,
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                ConceptBMetrics.controlRadius,
              ),
            ),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return IconThemeData(
                size: 22,
                color: isSelected
                    ? ConceptBColors.maroonMelayu
                    : ConceptBColors.hijauNavInactive,
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: const ['Roboto'],
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? ConceptBColors.maroonMelayu
                    : ConceptBColors.hijauNavInactive,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Jelajah',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: 'Favorit',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
