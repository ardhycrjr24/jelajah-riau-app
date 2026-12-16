// lib/widgets/navigation/tablet_navigation.dart
// Navigasi samping adaptif khusus Tablet (600–1023 px) berbasis NavigationRail.

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../utils/responsive_layout.dart';
import '../jelajah_crest.dart';

/// NavigationRail kiri khusus pengalaman Tablet Jelajah Riau.
class TabletNavigation extends StatelessWidget {
  final int selectedIndex;
  final int favoritCount;
  final ValueChanged<int> onSelectTab;

  const TabletNavigation({
    super.key,
    required this.selectedIndex,
    required this.favoritCount,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('tablet_nav_rail'),
      width: ResponsiveLayout.navigationRailWidth,
      child: NavigationRail(
        backgroundColor: ConceptBColors.warmWhite,
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelectTab,
        labelType: NavigationRailLabelType.all,
        indicatorColor: ConceptBColors.maroonTint,
        selectedIconTheme: const IconThemeData(
          color: ConceptBColors.maroonMelayu,
          size: 22,
        ),
        unselectedIconTheme: const IconThemeData(
          color: ConceptBColors.hijauNavInactive,
          size: 22,
        ),
        selectedLabelTextStyle: const TextStyle(
          fontFamily: AppTheme.uiFontFamily,
          fontFamilyFallback: ['Roboto'],
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: ConceptBColors.maroonMelayu,
        ),
        unselectedLabelTextStyle: const TextStyle(
          fontFamily: AppTheme.uiFontFamily,
          fontFamilyFallback: ['Roboto'],
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: ConceptBColors.hijauNavInactive,
        ),
        leading: Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 18),
          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: ConceptBColors.hijauTua,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: ConceptBColors.emasSongket),
                ),
                child: const JelajahCrest(size: 34),
              ),
              const SizedBox(height: 12),
              Container(
                width: 32,
                height: 2,
                color: ConceptBColors.emasSongket,
              ),
            ],
          ),
        ),
        destinations: [
          const NavigationRailDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: Text('Jelajah'),
          ),
          NavigationRailDestination(
            icon: Badge(
              isLabelVisible: favoritCount > 0,
              backgroundColor: ConceptBColors.maroonMelayu,
              label: Text('$favoritCount'),
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: Badge(
              isLabelVisible: favoritCount > 0,
              backgroundColor: ConceptBColors.maroonMelayu,
              label: Text('$favoritCount'),
              child: const Icon(Icons.favorite),
            ),
            label: const Text('Favorit'),
          ),
          const NavigationRailDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: Text('Profil'),
          ),
        ],
      ),
    );
  }
}
