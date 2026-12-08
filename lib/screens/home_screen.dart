// lib/screens/home_screen.dart
// Wadah utama 3 tab (Jelajah, Favorit, Profil) menggunakan NavigationBar M3 & IndexedStack (P10).

import 'package:flutter/material.dart';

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
    final colorScheme = Theme.of(context).colorScheme;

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
          Divider(
            height: 1,
            thickness: 1,
            color: colorScheme.outlineVariant,
          ),
          NavigationBar(
            selectedIndex: _selectedIndex,
            backgroundColor: colorScheme.surfaceContainer,
            indicatorColor: colorScheme.secondaryContainer,
            surfaceTintColor: Colors.transparent,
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
        ],
      ),
    );
  }
}
