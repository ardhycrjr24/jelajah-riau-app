// lib/screens/favorit_screen.dart
// Tab Favorit pada HomeScreen (P11: membaca FavoritProvider & menampilkan KabKotaCard).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/kab_kota_data.dart';
import '../models/kab_kota.dart';
import '../providers/favorit_provider.dart';
import '../widgets/kab_kota_card.dart';
import 'detail_screen.dart';

/// Layar tab Favorit yang membaca daftar ID favorit dari [FavoritProvider],
/// menyaring data lengkap dari [daftarKabKota], serta menangani kondisi
/// memuat awal, gagal memuat, kosong, dan terisi.
class FavoritScreen extends StatelessWidget {
  const FavoritScreen({super.key});

  void _bukaDetail(BuildContext context, KabKota item) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(kabKota: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final favorit = context.watch<FavoritProvider>();
    final daftarFavorit = daftarKabKota
        .where((item) => favorit.isFavorit(item.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Favorit',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ),
      body: _buildBody(
        context: context,
        favorit: favorit,
        daftarFavorit: daftarFavorit,
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required FavoritProvider favorit,
    required List<KabKota> daftarFavorit,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (favorit.isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colorScheme.primary),
            const SizedBox(height: 14),
            Text(
              'Memuat daftar favorit...',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (favorit.loadError != null && daftarFavorit.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 34,
                  color: colorScheme.onErrorContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Gagal memuat favorit',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                favorit.loadError!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                key: const Key('favorit_coba_lagi_btn'),
                onPressed: () => context.read<FavoritProvider>().muat(),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Coba lagi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.primary,
                  side: BorderSide(color: colorScheme.primary),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (daftarFavorit.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.favorite_border,
                  size: 34,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Belum ada favorit',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Daftar kabupaten dan kota favorit Anda akan tampil di sini.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Text(
            'Wilayah Riau yang Anda simpan di perangkat',
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: daftarFavorit.length,
            itemBuilder: (context, index) {
              final item = daftarFavorit[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: KabKotaCard(
                  kabKota: item,
                  onTap: () => _bukaDetail(context, item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
