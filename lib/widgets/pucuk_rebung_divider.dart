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
