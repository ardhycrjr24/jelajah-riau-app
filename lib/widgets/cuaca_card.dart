// lib/widgets/cuaca_card.dart
// Kartu cuaca terkini berbasis FutureBuilder untuk DetailScreen (P12).

import 'package:flutter/material.dart';

import '../models/cuaca.dart';
import '../services/cuaca_service.dart';

/// Kartu cuaca stateful yang menyimpan `Future<Cuaca>` di `initState` sehingga
/// rebuild dari parent (seperti perubahan `FavoritProvider`) tidak memicu
/// pemanggilan ulang API cuaca.
class CuacaCard extends StatefulWidget {
  final double lat;
  final double lon;
  final CuacaService? cuacaService;

  const CuacaCard({
    super.key,
    required this.lat,
    required this.lon,
    this.cuacaService,
  });

  @override
  State<CuacaCard> createState() => _CuacaCardState();
}

class _CuacaCardState extends State<CuacaCard> {
  late CuacaService _service;
  late Future<Cuaca> _futureCuaca;

  @override
  void initState() {
    super.initState();
    _service = widget.cuacaService ?? const CuacaService();
    _futureCuaca = _service.ambilCuaca(widget.lat, widget.lon);
  }

  @override
  void didUpdateWidget(covariant CuacaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final koordinatBerubah =
        oldWidget.lat != widget.lat || oldWidget.lon != widget.lon;
    final serviceBerubah = oldWidget.cuacaService != widget.cuacaService;
    if (serviceBerubah) {
      _service = widget.cuacaService ?? const CuacaService();
    }
    if (koordinatBerubah || serviceBerubah) {
      _futureCuaca = _service.ambilCuaca(widget.lat, widget.lon);
    }
  }

  /// Memuat ulang data cuaca dengan mengganti Future di dalam `setState`.
  void _muatUlang() {
    setState(() {
      _futureCuaca = _service.ambilCuaca(widget.lat, widget.lon);
    });
  }

  /// Menghapus prefiks teknis `'Exception: '` agar pesan error tampil ramah.
  String _formatPesanError(Object? error) {
    final raw = error?.toString() ?? 'Gagal memuat data cuaca.';
    const prefix = 'Exception: ';
    if (raw.startsWith(prefix)) {
      return raw.substring(prefix.length);
    }
    return raw;
  }

  /// Mengubah huruf awal deskripsi cuaca menjadi kapital.
  String _kapitalAwal(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Cuaca>(
      future: _futureCuaca,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingCard(context);
        }
        if (snapshot.hasError) {
          return _buildErrorCard(context, snapshot.error);
        }
        if (snapshot.hasData) {
          return _buildSuccessCard(context, snapshot.data!);
        }
        return _buildErrorCard(context, 'Data cuaca tidak tersedia.');
      },
    );
  }

  Widget _buildLoadingCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      key: const Key('cuaca_card_loading'),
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
              'CUACA SAAT INI',
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  'Memuat data cuaca terkini...',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, Object? error) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final pesan = _formatPesanError(error);

    return Card(
      key: const Key('cuaca_card_error'),
      margin: EdgeInsets.zero,
      elevation: 0.5,
      color: colorScheme.errorContainer.withValues(alpha: 0.25),
      shadowColor: colorScheme.shadow.withValues(alpha: 0.06),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.errorContainer),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.wifi_off_rounded,
                    size: 22,
                    color: colorScheme.error,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gagal memuat cuaca',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pesan,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          height: 1.4,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              key: const Key('cuaca_coba_lagi_btn'),
              onPressed: _muatUlang,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba lagi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.primary,
                side: BorderSide(color: colorScheme.primary),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessCard(BuildContext context, Cuaca cuaca) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      key: const Key('cuaca_card_success'),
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
              'CUACA SAAT INI',
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer.withValues(
                      alpha: 0.6,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Image.network(
                    cuaca.iconUrl,
                    width: 46,
                    height: 46,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.cloud_outlined,
                      size: 30,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${cuaca.suhu.round()}°C',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        _kapitalAwal(cuaca.deskripsi),
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _CuacaMetricPill(
                    icon: Icons.water_drop_outlined,
                    label: 'Kelembapan ${cuaca.kelembapan}%',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CuacaMetricPill(
                    icon: Icons.air,
                    label:
                        'Angin ${cuaca.kecepatanAngin.toStringAsFixed(1)} m/s',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Lencana metrik kecil (kelembapan / kecepatan angin) di bagian bawah [CuacaCard].
class _CuacaMetricPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _CuacaMetricPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
