// lib/widgets/pucuk_rebung_divider.dart
// Ornamen pemisah minimal bermotif Pucuk Rebung (terinspirasi Songket Siak).
// Aturan desain V2.1: maksimal 1 pemisah per layar, tanpa glow atau package tambahan.

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Garis pemisah editorial bermotif *pucuk rebung* dengan 5 belah ketupat bertingkat
/// berwarna Lancang Gold (`#C49A3A`) dan satu inti Melayu Maroon (`#7A263A`).
class PucukRebungDivider extends StatelessWidget {
  final double width;
  final double height;

  const PucukRebungDivider({
    super.key,
    this.width = 176,
    this.height = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        excludeSemantics: true,
        child: SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: _PucukRebungPainter(),
          ),
        ),
      ),
    );
  }
}

class _PucukRebungPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final cx = size.width / 2;

    final linePaint = Paint()
      ..color = AppColors.lancangGold.withValues(alpha: 0.45)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final goldPaint = Paint()
      ..color = AppColors.lancangGold
      ..style = PaintingStyle.fill;

    final goldSoftPaint = Paint()
      ..color = AppColors.lancangGold.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;

    final maroonPaint = Paint()
      ..color = AppColors.melayuMaroon
      ..style = PaintingStyle.fill;

    // Garis sayap kiri dan kanan
    const wingGap = 36.0;
    if (cx > wingGap + 8) {
      canvas.drawLine(Offset(0, cy), Offset(cx - wingGap, cy), linePaint);
      canvas.drawLine(
        Offset(cx + wingGap, cy),
        Offset(size.width, cy),
        linePaint,
      );
    }

    // Lima belah ketupat bertingkat (kiri luar -> pusat -> kanan luar)
    _drawDiamond(canvas, Offset(cx - 26, cy), 2.8, goldSoftPaint);
    _drawDiamond(canvas, Offset(cx - 14, cy), 4.0, goldPaint);
    _drawDiamond(canvas, Offset(cx, cy), 5.6, goldPaint);
    _drawDiamond(canvas, Offset(cx, cy), 2.6, maroonPaint);
    _drawDiamond(canvas, Offset(cx + 14, cy), 4.0, goldPaint);
    _drawDiamond(canvas, Offset(cx + 26, cy), 2.8, goldSoftPaint);
  }

  void _drawDiamond(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius, center.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pita motif *Pucuk Rebung* geometris berwarna Emas Songket (`#D6A84B`)
/// di sepanjang tepi bawah kanopi Hijau Tua Concept B.
class PucukRebungFrieze extends StatelessWidget {
  final double height;
  final double toothWidth;
  final Color color;

  const PucukRebungFrieze({
    super.key,
    this.height = 8,
    this.toothWidth = 22,
    this.color = ConceptBColors.emasSongket,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(
          painter: _PucukRebungFriezePainter(
            toothWidth: toothWidth,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _PucukRebungFriezePainter extends CustomPainter {
  final double toothWidth;
  final Color color;

  const _PucukRebungFriezePainter({
    required this.toothWidth,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || toothWidth <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final count = (size.width / toothWidth).ceil().clamp(1, 64);
    final actualStep = size.width / count;
    final path = Path()..moveTo(0, size.height);

    for (var i = 0; i < count; i++) {
      final startX = i * actualStep;
      final peakX = startX + actualStep / 2;
      final endX = startX + actualStep;
      path
        ..lineTo(peakX, 0)
        ..lineTo(endX, size.height);
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PucukRebungFriezePainter oldDelegate) {
    return oldDelegate.toothWidth != toothWidth || oldDelegate.color != color;
  }
}

/// Tanda bintang 8 sudut (*Bintang Songket*) berukuran ringkas sebagai aksen
/// budaya selektif pada lencana kanopi dan tajuk monograf Concept B.
class BintangSongketMark extends StatelessWidget {
  final double size;
  final Color color;

  const BintangSongketMark({
    super.key,
    this.size = 14,
    this.color = ConceptBColors.emasSongket,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _BintangSongketPainter(color: color),
        ),
      ),
    );
  }
}

class _BintangSongketPainter extends CustomPainter {
  final Color color;

  const _BintangSongketPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.shortestSide / 2;
    final inner = outer * 0.45;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 8 sudut simetris (kelipatan 22.5 derajat untuk puncak & lembah)
    const cosValues = [
      1.0,
      0.9238795325,
      0.7071067812,
      0.3826834324,
      0.0,
      -0.3826834324,
      -0.7071067812,
      -0.9238795325,
      -1.0,
      -0.9238795325,
      -0.7071067812,
      -0.3826834324,
      0.0,
      0.3826834324,
      0.7071067812,
      0.9238795325,
    ];
    const sinValues = [
      0.0,
      0.3826834324,
      0.7071067812,
      0.9238795325,
      1.0,
      0.9238795325,
      0.7071067812,
      0.3826834324,
      0.0,
      -0.3826834324,
      -0.7071067812,
      -0.9238795324,
      -1.0,
      -0.9238795324,
      -0.7071067812,
      -0.3826834324,
    ];

    final path = Path();
    for (var i = 0; i < 16; i++) {
      final r = i.isEven ? outer : inner;
      final x = center.dx + r * cosValues[i];
      final y = center.dy + r * sinValues[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BintangSongketPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
