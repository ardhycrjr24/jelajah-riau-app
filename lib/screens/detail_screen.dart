// lib/screens/detail_screen.dart
// Layar detail satu kabupaten/kota di Provinsi Riau (P8 + integrasi favorit & fitur native P11).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/kontak.dart';
import '../models/kab_kota.dart';
import '../providers/favorit_provider.dart';
import '../services/cuaca_service.dart';
import '../widgets/cuaca_card.dart';

/// Fungsi opsional peluncur URL untuk kebutuhan pengujian di Dart VM.
/// Pada aplikasi nyata, `DetailScreen` langsung memanggil `launchUrl` dari `url_launcher`.
typedef DetailUrlLauncher = Future<bool> Function(Uri uri, LaunchMode mode);

/// Menampilkan detail lengkap satu kabupaten/kota:
/// 1) AppBar dengan tombol favorit (ikon hati) terhubung ke [FavoritProvider].
/// 2) Header banner dengan ikon lokasi kota & nama lengkap wilayah.
/// 3) Kartu informasi berisi dua `ListTile` (Ibu Kota dan Koordinat).
/// 4) Kartu cuaca terkini ([CuacaCard]) tepat di bawah kartu informasi (P12).
/// 5) Kartu deskripsi singkat wilayah.
/// 6) Tombol fitur native "Baca di Wikipedia" dan "Telepon" via `url_launcher`.
class DetailScreen extends StatelessWidget {
  final KabKota kabKota;
  final DetailUrlLauncher? urlLauncher;
  final CuacaService? cuacaService;

  const DetailScreen({
    super.key,
    required this.kabKota,
    this.urlLauncher,
    this.cuacaService,
  });

  /// Menyusun URI halaman Wikipedia Bahasa Indonesia berdasarkan `namaLengkap`.
  static Uri buildWikipediaUri(KabKota kabKota) {
    final slug = kabKota.namaLengkap.replaceAll(' ', '_');
    return Uri.https('id.wikipedia.org', '/wiki/$slug');
  }

  /// Menyusun URI dialer telepon menggunakan konstanta [nomorContoh].
  static Uri buildTeleponUri() {
    return Uri(scheme: 'tel', path: nomorContoh);
  }

  Future<void> _toggleFavorit(BuildContext context) async {
    final provider = context.read<FavoritProvider>();
    final berhasil = await provider.toggle(kabKota.id);
    if (!context.mounted) return;
    final pesanError = provider.toggleError;
    if (!berhasil && pesanError != null) {
      provider.clearToggleError();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(pesanError)),
        );
    }
  }

  Future<void> _luncurkanEksternal(
    BuildContext context, {
    required Uri uri,
    required String pesanGagal,
  }) async {
    bool berhasil = false;
    try {
      final peluncur = urlLauncher;
      berhasil = peluncur != null
          ? await peluncur(uri, LaunchMode.externalApplication)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      berhasil = false;
    }

    if (!context.mounted) return;
    if (!berhasil) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(pesanGagal)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final favorit = context.watch<FavoritProvider>();
    final isFav = favorit.isFavorit(kabKota.id);
    final isLoadingAwal = favorit.isLoading;
    final sedangDiproses = favorit.isSedangDiproses(kabKota.id);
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
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              key: const Key('detail_favorit_btn'),
              tooltip: isLoadingAwal
                  ? 'Memuat status favorit...'
                  : (isFav ? 'Hapus dari favorit' : 'Tambah ke favorit'),
              onPressed: (isLoadingAwal || sedangDiproses)
                  ? null
                  : () => _toggleFavorit(context),
              icon: isLoadingAwal
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colorScheme.primary,
                      ),
                    )
                  : Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav
                          ? colorScheme.error
                          : colorScheme.onSurfaceVariant,
                    ),
            ),
          ),
        ],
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
                    leading: const _InfoIconBadge(icon: Icons.place_outlined),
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
                    leading: const _InfoIconBadge(icon: Icons.my_location),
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

            // 3. Kartu cuaca terkini tepat di bawah Card info (P12)
            CuacaCard(
              lat: kabKota.lat,
              lon: kabKota.lon,
              cuacaService: cuacaService,
            ),
            const SizedBox(height: 14),

            // 4. Kartu deskripsi singkat kabupaten/kota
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
            const SizedBox(height: 18),

            // 4. Tombol fitur native: Baca di Wikipedia
            FilledButton.icon(
              key: const Key('detail_wikipedia_btn'),
              onPressed: () => _luncurkanEksternal(
                context,
                uri: buildWikipediaUri(kabKota),
                pesanGagal: 'Tidak bisa membuka halaman Wikipedia',
              ),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('Baca di Wikipedia'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
                textStyle: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 5. Tombol fitur native: Telepon (membuka dialer)
            OutlinedButton.icon(
              key: const Key('detail_telepon_btn'),
              onPressed: () => _luncurkanEksternal(
                context,
                uri: buildTeleponUri(),
                pesanGagal: 'Tidak bisa membuka aplikasi telepon',
              ),
              icon: const Icon(Icons.phone_outlined, size: 18),
              label: const Text('Telepon'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: colorScheme.primary,
                side: BorderSide(color: colorScheme.primary),
                shape: const StadiumBorder(),
                textStyle: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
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
