import 'package:material_ui/material_ui.dart';

/// Vẽ biểu tượng ghế thu nhỏ bằng `CustomPainter` khớp chính xác với hình học ghế
/// bọc nệm nổi khối trên `CinemaCanvasPainter` (tay vịn, đệm ngồi bo góc,
/// tựa lưng đơn hoặc hai gối tựa lưng đôi cho Ghế đôi, kèm ký hiệu ✓ / × / !).
enum SeatGlyphMark { none, check, cross, alert }

class SeatGlyph extends StatelessWidget {
  final Color cushionColor;
  final Color backColor;
  final Color borderColor;
  final Color? markColor;
  final bool isCouple;
  final bool showBorder;
  final SeatGlyphMark mark;
  final double height;

  const SeatGlyph({
    super.key,
    required this.cushionColor,
    required this.backColor,
    required this.borderColor,
    this.markColor,
    this.isCouple = false,
    this.showBorder = true,
    this.mark = SeatGlyphMark.none,
    this.height = 18.0,
  });

  @override
  Widget build(BuildContext context) {
    final aspect = isCouple ? (78.0 / 50.0) : (50.0 / 46.0);
    return SizedBox(
      width: height * aspect,
      height: height,
      child: CustomPaint(
        painter: _SeatGlyphPainter(
          cushionColor: cushionColor,
          backColor: backColor,
          borderColor: borderColor,
          markColor: markColor ?? borderColor,
          isCouple: isCouple,
          showBorder: showBorder,
          mark: mark,
        ),
      ),
    );
  }
}

class _SeatGlyphPainter extends CustomPainter {
  final Color cushionColor;
  final Color backColor;
  final Color borderColor;
  final Color markColor;
  final bool isCouple;
  final bool showBorder;
  final SeatGlyphMark mark;

  const _SeatGlyphPainter({
    required this.cushionColor,
    required this.backColor,
    required this.borderColor,
    required this.markColor,
    required this.isCouple,
    required this.showBorder,
    required this.mark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final worldW = isCouple ? 78.0 : 50.0;
    final worldH = isCouple ? 50.0 : 46.0;
    final scale = size.height / worldH;

    canvas.save();
    canvas.scale(scale, scale);

    final rect = Rect.fromLTWH(0, 0, worldW, worldH);

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = cushionColor;
    final backPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = backColor;
    final armPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = backColor.withValues(alpha: 0.78);
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = borderColor.withValues(alpha: 0.72);

    // 1. Hai tay vịn hai bên
    final leftArm = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.4, 7.5, 5.0, worldH - 12.0),
      const Radius.circular(2.6),
    );
    final rightArm = RRect.fromRectAndRadius(
      Rect.fromLTWH(worldW - 5.4, 7.5, 5.0, worldH - 12.0),
      const Radius.circular(2.6),
    );
    canvas.drawRRect(leftArm, armPaint);
    canvas.drawRRect(rightArm, armPaint);

    // 2. Đệm ngồi chính ở giữa
    final cushion = RRect.fromRectAndCorners(
      Rect.fromLTWH(4.8, 2.5, worldW - 9.6, worldH - 9.8),
      topLeft: const Radius.circular(8.5),
      topRight: const Radius.circular(8.5),
      bottomLeft: const Radius.circular(4.5),
      bottomRight: const Radius.circular(4.5),
    );
    canvas.drawRRect(cushion, fillPaint);
    if (showBorder) {
      canvas.drawRRect(cushion, borderPaint);
    }

    if (isCouple && mark == SeatGlyphMark.none) {
      final stitchPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = borderColor.withValues(alpha: 0.42);
      canvas.drawLine(
        Offset(rect.center.dx, 5.0),
        Offset(rect.center.dx, 11.0),
        stitchPaint,
      );
      canvas.drawLine(
        Offset(rect.center.dx, worldH - 16.0),
        Offset(rect.center.dx, worldH - 10.5),
        stitchPaint,
      );
    }

    // 3. Tựa lưng phía sau (1 tựa cho ghế đơn, 2 gối tựa song song cho ghế đôi)
    if (isCouple) {
      final halfW = (worldW - 12.0) / 2.0;
      final leftHead = RRect.fromRectAndCorners(
        Rect.fromLTWH(4.6, worldH - 8.5, halfW, 7.8),
        topLeft: const Radius.circular(3.0),
        topRight: const Radius.circular(3.0),
        bottomLeft: const Radius.circular(6.5),
        bottomRight: const Radius.circular(4.0),
      );
      final rightHead = RRect.fromRectAndCorners(
        Rect.fromLTWH(rect.center.dx + 1.4, worldH - 8.5, halfW, 7.8),
        topLeft: const Radius.circular(3.0),
        topRight: const Radius.circular(3.0),
        bottomLeft: const Radius.circular(4.0),
        bottomRight: const Radius.circular(6.5),
      );
      canvas.drawRRect(leftHead, backPaint);
      canvas.drawRRect(rightHead, backPaint);
    } else {
      final headrest = RRect.fromRectAndCorners(
        Rect.fromLTWH(4.2, worldH - 8.5, worldW - 8.4, 7.8),
        topLeft: const Radius.circular(3.0),
        topRight: const Radius.circular(3.0),
        bottomLeft: const Radius.circular(6.5),
        bottomRight: const Radius.circular(6.5),
      );
      canvas.drawRRect(headrest, backPaint);
    }

    // 4. Ký hiệu trạng thái (nếu có)
    if (mark != SeatGlyphMark.none) {
      final cx = rect.center.dx;
      final cy = (worldH - 8.0) / 2.0 + 1.0;
      final symPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = markColor;

      switch (mark) {
        case SeatGlyphMark.check:
          final p = Path()
            ..moveTo(cx - 7.2, cy + 0.5)
            ..lineTo(cx - 1.8, cy + 5.8)
            ..lineTo(cx + 7.8, cy - 4.8);
          canvas.drawPath(p, symPaint);
          break;
        case SeatGlyphMark.cross:
          canvas.drawLine(
            Offset(cx - 5.5, cy - 5.5),
            Offset(cx + 5.5, cy + 5.5),
            symPaint,
          );
          canvas.drawLine(
            Offset(cx + 5.5, cy - 5.5),
            Offset(cx - 5.5, cy + 5.5),
            symPaint,
          );
          break;
        case SeatGlyphMark.alert:
          canvas.drawLine(
            Offset(cx, cy - 7.0),
            Offset(cx, cy + 1.2),
            symPaint,
          );
          canvas.drawCircle(
            Offset(cx, cy + 6.8),
            1.7,
            Paint()..color = markColor,
          );
          break;
        case SeatGlyphMark.none:
          break;
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SeatGlyphPainter oldDelegate) {
    return oldDelegate.cushionColor != cushionColor ||
        oldDelegate.backColor != backColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.markColor != markColor ||
        oldDelegate.isCouple != isCouple ||
        oldDelegate.showBorder != showBorder ||
        oldDelegate.mark != mark;
  }
}
