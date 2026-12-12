// lib/screens/home_screen.dart
// Wadah utama 3 tab (Jelajah, Favorit, Profil) menggunakan NavigationBar M3 & IndexedStack (P10).

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'daftar_screen.dart';
import 'favorit_screen.dart';
import 'profil_screen.dart';

/// Layar utama setelah login yang menampilkan menu bawah Material 3 (`NavigationBar`)
/// dengan 3 tab: Jelajah (`DaftarScreen`), Favorit (`FavoritScreen`), dan Profil (`ProfilScreen`).
/// Isi tab dibungkus `IndexedStack` agar state pencarian dan profil tidak hilang saat berpindah tab.
class HomeScreen extends StatefulWidget {
  final String email;

  const HomeScreen({
    super.key,
    required this.email,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const DaftarScreen(),
          const FavoritScreen(),
          ProfilScreen(email: widget.email),
        ],
      ),
      bottomNavigationBar: Column(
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
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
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
      ),
    );
  }
}
