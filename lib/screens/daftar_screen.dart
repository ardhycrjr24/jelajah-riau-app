// lib/screens/daftar_screen.dart
// Layar daftar 12 kabupaten/kota di Provinsi Riau dengan pencarian real-time (P8).

import 'package:flutter/material.dart';

import '../data/kab_kota_data.dart';
import '../models/kab_kota.dart';
import '../widgets/kab_kota_card.dart';
import 'detail_screen.dart';

/// Layar utama P8 yang menampilkan daftar 12 kabupaten/kota Riau.
/// Mendukung pencarian berdasarkan `nama` secara case-insensitive menggunakan `setState`.
class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _kataKunci = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Menyaring daftar wilayah berdasarkan `nama` secara case-insensitive.
  List<KabKota> get _hasilPencarian {
    final query = _kataKunci.trim().toLowerCase();
    if (query.isEmpty) {
      return daftarKabKota;
    }
    return daftarKabKota
        .where((item) => item.nama.toLowerCase().contains(query))
        .toList();
  }

  /// Menghapus isi kotak pencarian dan menampilkan kembali seluruh 12 wilayah.
  void _resetPencarian() {
    _searchController.clear();
    setState(() {
      _kataKunci = '';
    });
  }

  /// Membuka halaman detail untuk kabupaten/kota yang dipilih.
  void _bukaDetail(KabKota item) {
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
    final hasil = _hasilPencarian;
    final sedangMencari = _kataKunci.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Jelajah Riau',
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: hasil.isEmpty
                    ? colorScheme.surfaceContainerHigh
                    : colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Text(
                '${hasil.length} Wilayah',
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: hasil.isEmpty
                      ? colorScheme.onSurfaceVariant
                      : colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kotak pencarian berbentuk pil sesuai sistem desain Material 3
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                setState(() {
                  _kataKunci = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari kabupaten atau kota...',
                hintStyle: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.outline,
                ),
                filled: true,
                fillColor: colorScheme.surfaceContainerLowest,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: sedangMencari
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                suffixIcon: _kataKunci.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: Icon(
                          Icons.close,
                          size: 20,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        onPressed: _resetPencarian,
                      )
                    : null,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(
                    color: colorScheme.primary,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),

          // Keterangan singkat jumlah hasil saat pencarian aktif dan ada hasil
          if (sedangMencari && hasil.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Text(
                'Menampilkan ${hasil.length} hasil untuk "${_kataKunci.trim()}"',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),

          // Daftar wilayah atau tampilan kosong saat tidak ada kecocokan
          Expanded(
            child: hasil.isEmpty
                ? _EmptySearchState(
                    kataKunci: _kataKunci.trim(),
                    onReset: _resetPencarian,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: hasil.length,
                    itemBuilder: (context, index) {
                      final item = hasil[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: KabKotaCard(
                          kabKota: item,
                          onTap: () => _bukaDetail(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan saat hasil pencarian kosong ("Tidak ditemukan").
class _EmptySearchState extends StatelessWidget {
  final String kataKunci;
  final VoidCallback onReset;

  const _EmptySearchState({
    required this.kataKunci,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search,
                size: 32,
                color: colorScheme.secondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ditemukan',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada kabupaten atau kota yang cocok dengan pencarian "$kataKunci". Coba kata kunci lain.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: onReset,
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.primary,
                side: BorderSide(color: colorScheme.primary),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              child: const Text('Reset pencarian'),
            ),
          ],
        ),
      ),
    );
  }
}
