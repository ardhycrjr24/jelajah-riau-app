// lib/widgets/cuaca_card.dart
// Pita instrumen cuaca kontekstual berbasis FutureBuilder untuk DetailScreen
// Jelajah Riau V4 Concept B (Modern Cultural Atlas — P12 dipertahankan utuh).

import 'package:flutter/material.dart';

import '../models/cuaca.dart';
import '../services/cuaca_service.dart';
import '../theme/app_theme.dart';

/// Kartu cuaca stateful bergaya pita instrumen Hijau Tua Melayu (`#174C3C`)
/// dengan garis kunci Emas Songket (`#D6A84B`) di tepi atas.
///
/// Menyimpan `Future<Cuaca>` di `initState` sehingga rebuild dari parent
/// (seperti perubahan `FavoritProvider`) tidak memicu pemanggilan ulang API.
/// Tidak pernah memakai data cuaca statis — seluruh nilai berasal dari
/// [CuacaService] (OpenWeather REST API) secara runtime.
class CuacaCard extends StatefulWidget {
  final double lat;
  final double lon;
  final String? namaLokasi;
  final CuacaService? cuacaService;

  const CuacaCard({
    super.key,
    required this.lat,
    required this.lon,
    this.namaLokasi,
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
          return _buildLoadingRibbon(context);
        }
        if (snapshot.hasError) {
          return _buildErrorRibbon(context, snapshot.error);
        }
        if (snapshot.hasData) {
          return _buildSuccessRibbon(context, snapshot.data!);
        }
        return _buildErrorRibbon(context, 'Data cuaca tidak tersedia.');
      },
    );
  }

  Widget _buildRibbonShell({
    required Key cardKey,
    required Widget child,
  }) {
    return Container(
      key: cardKey,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: ConceptBColors.hijauTua,
        border: Border(
          top: BorderSide(
            color: ConceptBColors.emasSongket,
            width: 2.0,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: child,
    );
  }

  Widget _buildOverline() {
    final lokasi = widget.namaLokasi?.trim() ?? '';
    final label = lokasi.isNotEmpty
        ? 'CUACA ${lokasi.toUpperCase()} · OPENWEATHER'
        : 'CUACA KONTEKSTUAL · OPENWEATHER';
    return Text(
      label,
      key: const Key('cuaca_card_overline'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontFamily: AppTheme.uiFontFamily,
        fontFamilyFallback: ['Roboto'],
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: Color(0xFFE7DBC6),
      ),
    );
  }

  Widget _buildLoadingRibbon(BuildContext context) {
    return _buildRibbonShell(
      cardKey: const Key('cuaca_card_loading'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverline(),
          const SizedBox(height: 12),
          const Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: ConceptBColors.emasSongket,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Memuat data cuaca terkini...',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFontFamily,
                    fontFamilyFallback: ['Roboto'],
                    fontSize: 13.5,
                    height: 1.35,
                    color: ConceptBColors.warmWhite,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorRibbon(BuildContext context, Object? error) {
    final pesan = _formatPesanError(error);

    return _buildRibbonShell(
      cardKey: const Key('cuaca_card_error'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverline(),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: ConceptBColors.maroonMelayu,
                  borderRadius: BorderRadius.circular(
                    ConceptBMetrics.controlRadius,
                  ),
                  border: Border.all(
                    color: ConceptBColors.emasSongket.withValues(alpha: 0.45),
                  ),
                ),
                child: const Icon(
                  Icons.wifi_off_rounded,
                  size: 19,
                  color: ConceptBColors.warmWhite,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gagal memuat cuaca',
                      style: AppTheme.editorialTitle(
                        fontSize: 17,
                        color: ConceptBColors.warmWhite,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      pesan,
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFontFamily,
                        fontFamilyFallback: ['Roboto'],
                        fontSize: 12.5,
                        height: 1.4,
                        color: Color(0xFFE7E2D8),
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
            icon: const Icon(Icons.refresh_rounded, size: 17),
            label: const Text('Coba lagi'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(
                ConceptBMetrics.minTouchTarget,
                ConceptBMetrics.minTouchTarget,
              ),
              backgroundColor: ConceptBColors.warmWhite,
              foregroundColor: ConceptBColors.hijauTua,
              side: const BorderSide(color: ConceptBColors.emasSongket),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ConceptBMetrics.controlRadius,
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              textStyle: const TextStyle(
                fontFamily: AppTheme.uiFontFamily,
                fontFamilyFallback: ['Roboto'],
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessRibbon(BuildContext context, Cuaca cuaca) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14.0;

    return _buildRibbonShell(
      cardKey: const Key('cuaca_card_success'),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackMetrics =
              constraints.maxWidth < 312 || textScale > 1.25;

          final primaryCluster = Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF103A2D),
                  borderRadius: BorderRadius.circular(
                    ConceptBMetrics.controlInnerRadius,
                  ),
                  border: Border.all(
                    color: ConceptBColors.emasSongket.withValues(alpha: 0.35),
                  ),
                ),
                alignment: Alignment.center,
                child: Image.network(
                  cuaca.iconUrl,
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.cloud_outlined,
                    size: 22,
                    color: ConceptBColors.warmWhite,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Text(
                      '${cuaca.suhu.round()}°C',
                      style: AppTheme.editorialTitle(
                        fontSize: 23,
                        height: 1.1,
                        color: ConceptBColors.warmWhite,
                      ),
                    ),
                    const Text(
                      '·',
                      style: TextStyle(
                        fontFamily: AppTheme.editorialFontFamily,
                        fontFamilyFallback: ['Georgia', 'serif'],
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: ConceptBColors.emasSongket,
                      ),
                    ),
                    Text(
                      _kapitalAwal(cuaca.deskripsi),
                      style: AppTheme.editorialTitle(
                        fontSize: 18,
                        height: 1.15,
                        color: ConceptBColors.warmWhite,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final metricsColumn = Column(
            crossAxisAlignment: stackMetrics
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Kelembapan ${cuaca.kelembapan}%',
                style: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                  color: ConceptBColors.warmWhite,
                ),
              ),
              Text(
                'Angin ${cuaca.kecepatanAngin.toStringAsFixed(1)} m/s',
                style: const TextStyle(
                  fontFamily: AppTheme.uiFontFamily,
                  fontFamilyFallback: ['Roboto'],
                  fontSize: 11.5,
                  height: 1.35,
                  color: Color(0xFFD7E4DF),
                ),
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOverline(),
              const SizedBox(height: 12),
              if (stackMetrics) ...[
                primaryCluster,
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF103A2D),
                    borderRadius: BorderRadius.circular(
                      ConceptBMetrics.controlInnerRadius,
                    ),
                  ),
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Kelembapan ${cuaca.kelembapan}%',
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ConceptBColors.warmWhite,
                        ),
                      ),
                      Text(
                        'Angin ${cuaca.kecepatanAngin.toStringAsFixed(1)} m/s',
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFontFamily,
                          fontFamilyFallback: ['Roboto'],
                          fontSize: 11.5,
                          color: Color(0xFFD7E4DF),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: primaryCluster),
                    const SizedBox(width: 10),
                    metricsColumn,
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
