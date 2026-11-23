import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../controllers/cinema_map_controller.dart';
import '../data/mock_cinema_data.dart';
import '../models/seat_model.dart';

/// Bộ nhớ đệm tài nguyên đồ họa (Graphics Resource Pool).
/// Tuân thủ nghiêm ngặt Mục 3.4: Không khởi tạo lặp lại Paint, Path, Rect hoặc
/// gọi TextPainter.layout() lặp lại bên trong hàm paint().
class CinemaGraphicsCache {
  CinemaGraphicsCache._() {
    _initStaticPaths();
  }

  static final CinemaGraphicsCache instance = CinemaGraphicsCache._();

  // Tái sử dụng các đối tượng Paint
  final Paint floorPaint = Paint()
    ..color = const Color(0xFF0B1120)
    ..style = PaintingStyle.fill;

  final Paint gridPaint = Paint()
    ..color = const Color(0x1438BDF8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  final Paint floorBorderPaint = Paint()
    ..color = const Color(0xFF1E293B)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.0;

  final Paint screenConePaint = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(800, 75),
      const Offset(800, 225),
      [
        const Color(0x3838BDF8),
        const Color(0x000B1120),
      ],
    )
    ..style = PaintingStyle.fill;

  final Paint screenGlowPaint = Paint()
    ..color = const Color(0x5538BDF8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 18.0
    ..strokeCap = StrokeCap.round
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);

  final Paint screenArcPaint = Paint()
    ..color = const Color(0xFFE0F2FE)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 7.0
    ..strokeCap = StrokeCap.round;

  final Paint zoneFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint zoneBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;

  final Paint aisleFillPaint = Paint()
    ..color = const Color(0x181E293B)
    ..style = PaintingStyle.fill;

  final Paint aisleLinePaint = Paint()
    ..color = const Color(0x2694A3B8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;

  final Paint seatFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatBackrestPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatBorderPaint = Paint()..style = PaintingStyle.stroke;
  final Paint seatGlowPaint = Paint()
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

  final Paint symbolPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Paint spotlightOuterPaint = Paint()
    ..color = const Color(0x55FACC15)
    ..style = PaintingStyle.fill;

  final Paint spotlightRingPaint = Paint()
    ..color = const Color(0xFFFACC15)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.5;

  final Paint focusedRingPaint = Paint()
    ..color = const Color(0xFF38BDF8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4;

  // Các đối tượng Path tĩnh được khởi tạo 1 lần duy nhất
  final Path gridPath = Path();
  final Path screenArcPath = Path();
  final Path screenConePath = Path();

  // Bộ nhớ đệm TextPainter để không phải layout() lại chữ ở mỗi khung hình
  final Map<String, TextPainter> _textCache = {};

  void _initStaticPaths() {
    // 1. Khởi tạo lưới tọa độ sàn phòng chiếu
    const step = 80.0;
    for (double x = step; x < MockCinemaData.worldWidth; x += step) {
      gridPath.moveTo(x, 0);
      gridPath.lineTo(x, MockCinemaData.worldHeight);
    }
    for (double y = step; y < MockCinemaData.worldHeight; y += step) {
      gridPath.moveTo(0, y);
      gridPath.lineTo(MockCinemaData.worldWidth, y);
    }

    // 2. Khởi tạo đường cong màn hình IMAX
    const rect = MockCinemaData.screenRect;
    screenArcPath.moveTo(rect.left, rect.bottom);
    screenArcPath.quadraticBezierTo(
      rect.center.dx,
      rect.top - 18.0,
      rect.right,
      rect.bottom,
    );

    // 3. Khởi tạo vùng ánh sáng hắt từ màn hình IMAX xuống khán phòng
    screenConePath.moveTo(rect.left, rect.bottom);
    screenConePath.quadraticBezierTo(
      rect.center.dx,
      rect.top - 18.0,
      rect.right,
      rect.bottom,
    );
    screenConePath.lineTo(rect.right + 90.0, rect.bottom + 85.0);
    screenConePath.lineTo(rect.left - 90.0, rect.bottom + 85.0);
    screenConePath.close();
  }

  TextPainter getOrLayoutText({
    required String cacheKey,
    required String text,
    required TextStyle style,
    TextAlign textAlign = TextAlign.center,
  }) {
    final existing = _textCache[cacheKey];
    if (existing != null) return existing;

    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: textAlign,
      textDirection: TextDirection.ltr,
    )..layout();
    _textCache[cacheKey] = tp;
    return tp;
  }
}

/// Lớp vẽ sơ đồ phòng chiếu rạp phim trên một bề mặt Canvas duy nhất.
class CinemaCanvasPainter extends CustomPainter {
  final CinemaMapController controller;

  CinemaCanvasPainter({
    required this.controller,
  }) : super(repaint: controller);

  static const Rect _worldBounds = Rect.fromLTWH(
    0,
    0,
    MockCinemaData.worldWidth,
    MockCinemaData.worldHeight,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final cache = CinemaGraphicsCache.instance;

    canvas.save();
    // Áp dụng phép biến đổi từ World Coordinates sang Screen Coordinates
    canvas.translate(controller.panOffset.dx, controller.panOffset.dy);
    canvas.scale(controller.scale, controller.scale);

    // 1. Vẽ nền sàn khán phòng và lưới không gian
    final floorRRect =
        RRect.fromRectAndRadius(_worldBounds, const Radius.circular(24));
    canvas.drawRRect(floorRRect, cache.floorPaint);
    canvas.drawPath(cache.gridPath, cache.gridPaint);
    canvas.drawRRect(floorRRect, cache.floorBorderPaint);

    // 2. Vẽ màn hình cong IMAX Laser & hiệu ứng ánh sáng
    _drawCinemaScreen(canvas, cache);

    // 3. Vẽ các lối đi (Aisles)
    _drawAisles(canvas, cache);

    // 4. Vẽ khung phân khu (Zones) và nhãn phân khu
    _drawZones(canvas, cache);

    // 5. Vẽ huy hiệu tên hàng ghế (Row Badges A..K ở hai bên)
    _drawRowBadges(canvas, cache);

    // 6. Vẽ toàn bộ 184 đối tượng ghế trên cùng một bề mặt Canvas
    _drawAllSeats(canvas, cache);

    // 7. Vẽ chú thích cửa ra vào (EXIT / ENTRANCE)
    _drawExitMarkers(canvas, cache);

    canvas.restore();
  }

  void _drawCinemaScreen(Canvas canvas, CinemaGraphicsCache cache) {
    canvas.drawPath(cache.screenConePath, cache.screenConePaint);
    canvas.drawPath(cache.screenArcPath, cache.screenGlowPaint);
    canvas.drawPath(cache.screenArcPath, cache.screenArcPaint);

    final screenLabel = cache.getOrLayoutText(
      cacheKey: 'screen_title',
      text: 'MÀN HÌNH CONG IMAX LASER 4K • DOLBY ATMOS SOUND',
      style: const TextStyle(
        color: Color(0xFFBAE6FD),
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: 3.0,
      ),
    );
    screenLabel.paint(
      canvas,
      Offset(
        (MockCinemaData.worldWidth - screenLabel.width) / 2.0,
        118.0,
      ),
    );

    final subLabel = cache.getOrLayoutText(
      cacheKey: 'screen_subtitle',
      text: '▲ HƯỚNG NHÌN KHÁN GIẢ (VIEWING DIRECTION) ▲',
      style: const TextStyle(
        color: Color(0xFF64748B),
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.8,
      ),
    );
    subLabel.paint(
      canvas,
      Offset(
        (MockCinemaData.worldWidth - subLabel.width) / 2.0,
        142.0,
      ),
    );
  }

  void _drawAisles(Canvas canvas, CinemaGraphicsCache cache) {
    for (final aisle in controller.aisles) {
      final rrect =
          RRect.fromRectAndRadius(aisle.worldRect, const Radius.circular(8));
      canvas.drawRRect(rrect, cache.aisleFillPaint);
      canvas.drawRRect(rrect, cache.aisleLinePaint);

      if (!aisle.isVertical) {
        final tp = cache.getOrLayoutText(
          cacheKey: 'aisle_${aisle.label}',
          text: '⋯  ${aisle.label}  ⋯',
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.0,
          ),
        );
        tp.paint(
          canvas,
          Offset(
            aisle.worldRect.center.dx - tp.width / 2.0,
            aisle.worldRect.center.dy - tp.height / 2.0,
          ),
        );
      }
    }
  }

  void _drawZones(Canvas canvas, CinemaGraphicsCache cache) {
    for (final zb in controller.zoneBoundaries) {
      final Color borderColor;
      final Color fillColor;
      switch (zb.zone) {
        case CinemaZone.frontStandard:
          borderColor = const Color(0x4438BDF8);
          fillColor = const Color(0x0A38BDF8);
          break;
        case CinemaZone.centerVip:
          borderColor = const Color(0x55F59E0B);
          fillColor = const Color(0x0CF59E0B);
          break;
        case CinemaZone.rearCouple:
          borderColor = const Color(0x55F43F5E);
          fillColor = const Color(0x0CF43F5E);
          break;
      }

      cache.zoneFillPaint.color = fillColor;
      cache.zoneBorderPaint.color = borderColor;

      final rrect =
          RRect.fromRectAndRadius(zb.worldRect, const Radius.circular(14));
      canvas.drawRRect(rrect, cache.zoneFillPaint);
      canvas.drawRRect(rrect, cache.zoneBorderPaint);

      // Vẽ nhãn phân khu rõ ràng ở góc trên bên trái của mỗi khu
      final tp = cache.getOrLayoutText(
        cacheKey: 'zone_title_${zb.zone.id}',
        text: zb.zone.title,
        style: TextStyle(
          color: borderColor.withAlpha(235),
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      );
      tp.paint(
        canvas,
        Offset(zb.worldRect.left + 16.0, zb.worldRect.top + 10.0),
      );
    }
  }

  void _drawRowBadges(Canvas canvas, CinemaGraphicsCache cache) {
    final seenRows = <String, double>{};
    for (final seat in controller.seats) {
      if (!seenRows.containsKey(seat.row)) {
        seenRows[seat.row] = seat.worldRect.center.dy;
      }
    }

    cache.zoneFillPaint.color = const Color(0xFF1E293B);
    cache.zoneBorderPaint.color = const Color(0xFF334155);

    seenRows.forEach((rowName, centerY) {
      for (final xPos in [172.0, 1428.0]) {
        final badgeRect = Rect.fromCenter(
          center: Offset(xPos, centerY),
          width: 30,
          height: 30,
        );
        final rrect =
            RRect.fromRectAndRadius(badgeRect, const Radius.circular(8));
        canvas.drawRRect(rrect, cache.zoneFillPaint);
        canvas.drawRRect(rrect, cache.zoneBorderPaint);

        final tp = cache.getOrLayoutText(
          cacheKey: 'row_badge_$rowName',
          text: rowName,
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        );
        tp.paint(
          canvas,
          Offset(xPos - tp.width / 2.0, centerY - tp.height / 2.0),
        );
      }
    });
  }

  void _drawAllSeats(Canvas canvas, CinemaGraphicsCache cache) {
    final filter = controller.filterState;
    final hasFilter = filter.hasActiveFilter;
    final hideNonMatching = controller.hideFilteredOutSeats;
    final highlightedId = controller.highlightedSeatId;
    final focusedId = controller.focusedSeat?.id;

    for (final seat in controller.seats) {
      final matchesFilter = !hasFilter || filter.matches(seat);
      if (!matchesFilter && hideNonMatching) {
        continue;
      }

      // Độ trong suốt: làm mờ rõ rệt (alpha = 0.14) nếu không khớp bộ lọc
      final double alphaMultiplier = matchesFilter ? 1.0 : 0.14;

      // Vẽ vòng sáng Spotlight nếu ghế này được định vị từ Bottom Sheet
      if (seat.id == highlightedId) {
        final spotlightRect = seat.worldRect.inflate(12.0);
        final spotlightRRect = RRect.fromRectAndRadius(
          spotlightRect,
          const Radius.circular(16),
        );
        canvas.drawRRect(spotlightRRect, cache.spotlightOuterPaint);
        canvas.drawRRect(spotlightRRect, cache.spotlightRingPaint);
      } else if (seat.id == focusedId) {
        final focusRect = seat.worldRect.inflate(5.5);
        canvas.drawRRect(
          RRect.fromRectAndRadius(focusRect, const Radius.circular(12)),
          cache.focusedRingPaint,
        );
      }

      _drawSingleSeatItem(
        canvas: canvas,
        cache: cache,
        seat: seat,
        alphaMultiplier: alphaMultiplier,
      );
    }
  }

  void _drawSingleSeatItem({
    required Canvas canvas,
    required CinemaGraphicsCache cache,
    required CinemaSeat seat,
    required double alphaMultiplier,
  }) {
    final rect = seat.worldRect;

    // Xác định bảng màu theo Trạng thái (Status) và Loại ghế (SeatType)
    Color fillColor;
    Color backrestColor;
    Color borderColor;
    double borderWidth = 1.6;

    switch (seat.status) {
      case SeatStatus.selected:
        fillColor = const Color(0xFF059669);
        backrestColor = const Color(0xFF10B981);
        borderColor = const Color(0xFF6EE7B7);
        borderWidth = 2.8;
        break;
      case SeatStatus.booked:
        fillColor = const Color(0xFF1E293B);
        backrestColor = const Color(0xFF334155);
        borderColor = const Color(0xFF475569);
        borderWidth = 1.4;
        break;
      case SeatStatus.locked:
        fillColor = const Color(0xFF281317);
        backrestColor = const Color(0xFF3F1D24);
        borderColor = const Color(0xFF991B1B);
        borderWidth = 1.6;
        break;
      case SeatStatus.available:
        switch (seat.type) {
          case SeatType.standard:
            fillColor = const Color(0xFF172554);
            backrestColor = const Color(0xFF1D4ED8);
            borderColor = const Color(0xFF38BDF8);
            break;
          case SeatType.vip:
            fillColor = const Color(0xFF451A03);
            backrestColor = const Color(0xFFB45309);
            borderColor = const Color(0xFFF59E0B);
            borderWidth = 2.0;
            break;
          case SeatType.couple:
            fillColor = const Color(0xFF500724);
            backrestColor = const Color(0xFFBE123C);
            borderColor = const Color(0xFFFB7185);
            borderWidth = 2.0;
            break;
        }
        break;
    }

    // Áp dụng độ trong suốt khi lọc
    if (alphaMultiplier < 0.99) {
      fillColor =
          fillColor.withAlpha((fillColor.alpha * alphaMultiplier).round());
      backrestColor = backrestColor
          .withAlpha((backrestColor.alpha * alphaMultiplier).round());
      borderColor =
          borderColor.withAlpha((borderColor.alpha * alphaMultiplier).round());
    }

    // Hiệu ứng phát sáng nhẹ cho ghế đang được chọn
    if (seat.status == SeatStatus.selected && alphaMultiplier > 0.5) {
      cache.seatGlowPaint.color = const Color(0x6610B981);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(3.0), const Radius.circular(11)),
        cache.seatGlowPaint,
      );
    }

    // 1. Vẽ thân ghế (bo tròn mạnh ở góc trên, bo nhẹ ở góc dưới)
    final bodyRRect = RRect.fromRectAndCorners(
      rect,
      topLeft: const Radius.circular(10),
      topRight: const Radius.circular(10),
      bottomLeft: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
    );
    cache.seatFillPaint.color = fillColor;
    canvas.drawRRect(bodyRRect, cache.seatFillPaint);

    // 2. Vẽ phần đệm tựa lưng phía sau (phía dưới của rect theo hướng ngồi nhìn lên màn hình)
    final backrestRect = Rect.fromLTWH(
      rect.left + 4.0,
      rect.bottom - 10.0,
      rect.width - 8.0,
      6.5,
    );
    cache.seatBackrestPaint.color = backrestColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(backrestRect, const Radius.circular(3)),
      cache.seatBackrestPaint,
    );

    // Nếu là ghế đôi Sweetbox, vẽ vạch chia đôi đệm sofa ở chính giữa
    if (seat.type == SeatType.couple) {
      cache.symbolPaint
        ..color = borderColor.withAlpha((130 * alphaMultiplier).round())
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(rect.center.dx, rect.top + 5.0),
        Offset(rect.center.dx, rect.bottom - 11.0),
        cache.symbolPaint,
      );
    }

    // 3. Vẽ đường viền ghế
    cache.seatBorderPaint
      ..color = borderColor
      ..strokeWidth = borderWidth;
    canvas.drawRRect(bodyRRect, cache.seatBorderPaint);

    // 4. Vẽ biểu tượng trạng thái trực quan (Tick / Cross / Lock) hoặc mã ghế
    _drawSeatOverlaySymbolAndLabel(
      canvas: canvas,
      cache: cache,
      seat: seat,
      rect: rect,
      alphaMultiplier: alphaMultiplier,
    );
  }

  void _drawSeatOverlaySymbolAndLabel({
    required Canvas canvas,
    required CinemaGraphicsCache cache,
    required CinemaSeat seat,
    required Rect rect,
    required double alphaMultiplier,
  }) {
    final int textAlpha = (245 * alphaMultiplier).round();

    if (seat.status == SeatStatus.booked) {
      // Vẽ dấu chéo X cho ghế đã đặt
      cache.symbolPaint
        ..color = Color.fromARGB(textAlpha, 148, 163, 184)
        ..strokeWidth = 2.0;
      final cx = rect.center.dx;
      final cy = rect.top + 13.0;
      canvas.drawLine(
          Offset(cx - 5, cy - 5), Offset(cx + 5, cy + 5), cache.symbolPaint);
      canvas.drawLine(
          Offset(cx + 5, cy - 5), Offset(cx - 5, cy + 5), cache.symbolPaint);
    } else if (seat.status == SeatStatus.locked) {
      // Vẽ đường gạch chéo bảo trì & ký hiệu khóa
      cache.symbolPaint
        ..color = Color.fromARGB(textAlpha, 248, 113, 113)
        ..strokeWidth = 2.0;
      final cx = rect.center.dx;
      final cy = rect.top + 13.0;
      canvas.drawLine(
          Offset(cx, cy - 5), Offset(cx, cy + 1), cache.symbolPaint);
      canvas.drawCircle(Offset(cx, cy + 4.5), 1.0, cache.symbolPaint);
    } else if (seat.status == SeatStatus.selected) {
      // Vẽ dấu tick ✓ nổi bật cho ghế đang chọn
      cache.symbolPaint
        ..color = Color.fromARGB(textAlpha, 236, 253, 245)
        ..strokeWidth = 2.3;
      final cx = rect.center.dx;
      final cy = rect.top + 13.0;
      final path = Path()
        ..moveTo(cx - 6, cy)
        ..lineTo(cx - 1.5, cy + 4.5)
        ..lineTo(cx + 6.5, cy - 4.0);
      canvas.drawPath(path, cache.symbolPaint);
    } else if (seat.type == SeatType.vip) {
      // Chấm sao vàng nhỏ phía trên ghế VIP còn trống
      cache.seatBackrestPaint.color = Color.fromARGB(textAlpha, 251, 191, 36);
      canvas.drawCircle(
        Offset(rect.center.dx, rect.top + 8.5),
        2.2,
        cache.seatBackrestPaint,
      );
    } else if (seat.type == SeatType.couple) {
      // Hai chấm đôi tượng trưng ghế Couple Sweetbox
      cache.seatBackrestPaint.color = Color.fromARGB(textAlpha, 251, 113, 133);
      canvas.drawCircle(
        Offset(rect.center.dx - 7.0, rect.top + 8.5),
        2.0,
        cache.seatBackrestPaint,
      );
      canvas.drawCircle(
        Offset(rect.center.dx + 7.0, rect.top + 8.5),
        2.0,
        cache.seatBackrestPaint,
      );
    }

    // Vẽ mã ghế (ví dụ: A01, E08, J05)
    final Color labelColor;
    if (seat.status == SeatStatus.selected) {
      labelColor = Color.fromARGB(textAlpha, 255, 255, 255);
    } else if (seat.status == SeatStatus.booked) {
      labelColor = Color.fromARGB((150 * alphaMultiplier).round(), 148, 163, 184);
    } else if (seat.status == SeatStatus.locked) {
      labelColor = Color.fromARGB((180 * alphaMultiplier).round(), 252, 165, 165);
    } else {
      labelColor = Color.fromARGB(textAlpha, 226, 232, 240);
    }

    final tp = cache.getOrLayoutText(
      cacheKey: 'seat_${seat.id}_${seat.status.name}_$textAlpha',
      text: seat.label,
      style: TextStyle(
        color: labelColor,
        fontSize: 11.0,
        fontWeight: FontWeight.w700,
      ),
    );

    final double textY = (seat.status == SeatStatus.available &&
            seat.type == SeatType.standard)
        ? rect.center.dy - tp.height / 2.0 - 3.0
        : rect.bottom - tp.height - 11.0;

    tp.paint(
      canvas,
      Offset(rect.center.dx - tp.width / 2.0, textY),
    );
  }

  void _drawExitMarkers(Canvas canvas, CinemaGraphicsCache cache) {
    const exitPositions = [
      (Offset(75, 524), '◀ LỐI THOÁT HIỂM (EXIT)'),
      (Offset(1525, 524), 'LỐI THOÁT HIỂM (EXIT) ▶'),
      (Offset(800, 1215), '▼ CỬA RA VÀO KHÁN PHÒNG CHÍNH (MAIN ENTRANCE) ▼'),
    ];

    for (final item in exitPositions) {
      final pos = item.$1;
      final label = item.$2;
      final tp = cache.getOrLayoutText(
        cacheKey: 'exit_$label',
        text: label,
        style: const TextStyle(
          color: Color(0xFF10B981),
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      );
      tp.paint(
        canvas,
        Offset(pos.dx - tp.width / 2.0, pos.dy - tp.height / 2.0),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CinemaCanvasPainter oldDelegate) {
    return oldDelegate.controller != controller;
  }
}
