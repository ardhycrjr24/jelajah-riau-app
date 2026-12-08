// lib/screens/detail_screen.dart
// Layar detail satu kabupaten/kota di Provinsi Riau (tahap P8).

import 'package:flutter/material.dart';

import '../models/kab_kota.dart';

/// Menampilkan detail lengkap satu kabupaten/kota:
/// 1) Header banner dengan ikon lokasi kota & nama lengkap wilayah.
/// 2) Kartu informasi berisi dua `ListTile` (Ibu Kota dan Koordinat).
/// 3) Kartu deskripsi singkat wilayah.
class DetailScreen extends StatelessWidget {
  final KabKota kabKota;

  const DetailScreen({
    super.key,
    required this.kabKota,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final koordinat =
        '${kabKota.lat.toStringAsFixed(4)}, ${kabKota.lon.toStringAsFixed(4)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          kabKota.nama,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header banner berwarna primaryContainer
            _HeaderWilayah(kabKota: kabKota),
            const SizedBox(height: 14),

            // 2. Kartu info dengan dua ListTile: Ibu Kota dan Koordinat
            Card(
              margin: EdgeInsets.zero,
              elevation: 0.5,
              color: colorScheme.surfaceContainerLowest,
              shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
              surfaceTintColor: Colors.transparent,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: _InfoIconBadge(icon: Icons.place_outlined),
                    title: Text(
                      'Ibu Kota',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    subtitle: Text(
                      kabKota.ibukota,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: colorScheme.surfaceContainerHigh,
                  ),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: _InfoIconBadge(icon: Icons.my_location),
                    title: Text(
                      'Koordinat',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    subtitle: Text(
                      koordinat,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. Kartu deskripsi singkat kabupaten/kota
            Card(
              margin: EdgeInsets.zero,
              elevation: 0.5,
              color: colorScheme.surfaceContainerLowest,
              shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tentang Wilayah',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      kabKota.deskripsi,
                      style: textTheme.bodyMedium?.copyWith(
                        height: 1.5,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner atas halaman detail berwarna `primaryContainer` dengan ikon kota
/// dan `namaLengkap` wilayah.
class _HeaderWilayah extends StatelessWidget {
  final KabKota kabKota;

  const _HeaderWilayah({required this.kabKota});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.location_city,
              size: 28,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROVINSI RIAU · ${kabKota.jenis.toUpperCase()}',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  kabKota.namaLengkap,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lencana ikon persegi membulat di sisi kiri `ListTile` informasi detail.
class _InfoIconBadge extends StatelessWidget {
  final IconData icon;

  const _InfoIconBadge({required this.icon});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        size: 20,
        color: colorScheme.primary,
      ),
    );
  }
}
