import 'dart:ui' as ui;
import 'package:flutter/material.dart';

import '../controllers/cinema_map_controller.dart';
import '../data/mock_cinema_data.dart';
import '../models/seat_model.dart';

/// Dữ liệu huy hiệu hàng ghế đã được tiền tính toán hình học
class PrecomputedRowBadge {
  final String rowName;
  final double centerY;
  final RRect leftBadgeRRect;
  final RRect rightBadgeRRect;

  const PrecomputedRowBadge({
    required this.rowName,
    required this.centerY,
    required this.leftBadgeRRect,
    required this.rightBadgeRRect,
  });
}

/// Bộ nhớ đệm tài nguyên đồ họa (Graphics Resource Pool).
/// Tuân thủ nghiêm ngặt Mục 3.4: Không khởi tạo lặp lại Paint, Path, Rect, RRect hoặc
/// gọi TextPainter.layout() lặp lại bên trong hàm paint().
class CinemaGraphicsCache {
  CinemaGraphicsCache._() {
    _initStaticPaths();
  }

  static final CinemaGraphicsCache instance = CinemaGraphicsCache._();

  // Tái sử dụng các đối tượng Paint (Giao diện Sáng - Modern Daylight Theme)
  final Paint floorPaint = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..style = PaintingStyle.fill;

  final Paint gridPaint = Paint()
    ..color = const Color(0xFFE2E8F0)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;

  final Paint floorBorderPaint = Paint()
    ..color = const Color(0xFFCBD5E1)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;

  final Paint screenConePaint = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(800, 68),
      const Offset(800, 210),
      [
        const Color(0x2E2563EB),
        const Color(0x00FFFFFF),
      ],
    )
    ..style = PaintingStyle.fill;

  final Paint screenGlowPaint = Paint()
    ..color = const Color(0x443B82F6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 16.0
    ..strokeCap = StrokeCap.round
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);

  final Paint screenArcPaint = Paint()
    ..color = const Color(0xFF1D4ED8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 6.5
    ..strokeCap = StrokeCap.round;

  final Paint zoneFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint zoneBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6;

  final Paint aisleFillPaint = Paint()
    ..color = const Color(0xFFF1F5F9)
    ..style = PaintingStyle.fill;

  final Paint aisleLinePaint = Paint()
    ..color = const Color(0xFFCBD5E1)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1;

  final Paint seatFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatArmrestPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatBorderPaint = Paint()..style = PaintingStyle.stroke;
  final Paint seatGlowPaint = Paint()
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);

  final Paint symbolPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Paint spotlightOuterPaint = Paint()
    ..color = const Color(0x4DF59E0B)
    ..style = PaintingStyle.fill;

  final Paint spotlightRingPaint = Paint()
    ..color = const Color(0xFFD97706)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.5;

  final Paint focusedRingPaint = Paint()
    ..color = const Color(0xFF2563EB)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4;

  // Các đối tượng Path tĩnh và Path tái sử dụng được khởi tạo 1 lần duy nhất
  final Path gridPath = Path();
  final Path screenArcPath = Path();
  final Path screenConePath = Path();
  final Path reusableSymbolPath = Path();

  // Hình học RRect tĩnh cho sàn khán phòng, phân khu, lối đi và huy hiệu hàng ghế
  static final RRect floorRRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(
      0,
      0,
      MockCinemaData.worldWidth,
      MockCinemaData.worldHeight,
    ),
    const Radius.circular(24),
  );

  final Map<String, RRect> zoneRRects = {};
  final Map<String, RRect> aisleRRects = {};
  List<PrecomputedRowBadge>? _cachedRowBadges;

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

    // 4. Tiền tính toán RRect cho các phân khu & lối đi
    for (final zb in MockCinemaData.getZoneBoundaries()) {
      zoneRRects[zb.zone.id] =
          RRect.fromRectAndRadius(zb.worldRect, const Radius.circular(16));
    }
    for (final aisle in MockCinemaData.getAisles()) {
      aisleRRects[aisle.label] =
          RRect.fromRectAndRadius(aisle.worldRect, const Radius.circular(8));
    }
  }

  List<PrecomputedRowBadge> getOrComputeRowBadges(List<CinemaSeat> seats) {
    if (_cachedRowBadges != null) return _cachedRowBadges!;

    final seenRows = <String, double>{};
    for (final seat in seats) {
      seenRows.putIfAbsent(seat.row, () => seat.worldRect.center.dy);
    }

    final badges = <PrecomputedRowBadge>[];
    seenRows.forEach((rowName, centerY) {
      final leftRect = Rect.fromCenter(
        center: Offset(172.0, centerY),
        width: 30,
        height: 30,
      );
      final rightRect = Rect.fromCenter(
        center: Offset(1428.0, centerY),
        width: 30,
        height: 30,
      );
      badges.add(
        PrecomputedRowBadge(
          rowName: rowName,
          centerY: centerY,
          leftBadgeRRect:
              RRect.fromRectAndRadius(leftRect, const Radius.circular(8)),
          rightBadgeRRect:
              RRect.fromRectAndRadius(rightRect, const Radius.circular(8)),
        ),
      );
    });

    _cachedRowBadges = badges;
    return badges;
  }

  TextPainter getOrLayoutText({
    required String cacheKey,
    required String text,
    required TextStyle style,
    TextAlign textAlign = TextAlign.center,
  }) {
    final existing = _textCache[cacheKey];
    if (existing != null) return existing;

    if (_textCache.length > 2500) {
      _textCache.clear();
    }

    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: style.copyWith(fontFamily: 'Segoe UI'),
      ),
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

  @override
  void paint(Canvas canvas, Size size) {
    final cache = CinemaGraphicsCache.instance;

    canvas.save();
    // Áp dụng phép biến đổi từ World Coordinates sang Screen Coordinates
    canvas.translate(controller.panOffset.dx, controller.panOffset.dy);
    canvas.scale(controller.scale, controller.scale);

    // 1. Vẽ nền sàn khán phòng sáng và lưới không gian tinh tế
    canvas.drawRRect(CinemaGraphicsCache.floorRRect, cache.floorPaint);
    canvas.drawPath(cache.gridPath, cache.gridPaint);
    canvas.drawRRect(CinemaGraphicsCache.floorRRect, cache.floorBorderPaint);

    // 2. Vẽ màn hình cong IMAX Laser & hiệu ứng ánh sáng
    _drawCinemaScreen(canvas, cache);

    // 3. Vẽ các lối đi (Aisles)
    _drawAisles(canvas, cache);

    // 4. Vẽ khung phân khu (Zones) và nhãn phân khu
    _drawZones(canvas, cache);

    // 5. Vẽ huy hiệu tên hàng ghế (Row Badges A..K ở hai bên)
    _drawRowBadges(canvas, cache);

    // 6. Vẽ toàn bộ 184 đối tượng ghế Armchair/Sofa trên cùng một bề mặt Canvas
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
      cacheKey: 'screen_title_light',
      text: 'MÀN HÌNH CONG IMAX LASER 4K • DOLBY ATMOS',
      style: const TextStyle(
        color: Color(0xFF1E3A8A),
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: 2.5,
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
      cacheKey: 'screen_subtitle_light',
      text: '▲ HƯỚNG NHÌN KHÁN GIẢ ▲',
      style: const TextStyle(
        color: Color(0xFF64748B),
        fontSize: 11,
        fontWeight: FontWeight.w700,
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
      final rrect = cache.aisleRRects[aisle.label] ??
          RRect.fromRectAndRadius(aisle.worldRect, const Radius.circular(8));
      canvas.drawRRect(rrect, cache.aisleFillPaint);
      canvas.drawRRect(rrect, cache.aisleLinePaint);

      if (!aisle.isVertical) {
        final tp = cache.getOrLayoutText(
          cacheKey: 'aisle_light_${aisle.label}',
          text: '⋯  ${aisle.label}  ⋯',
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.8,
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
      final Color titleColor;
      switch (zb.zone) {
        case CinemaZone.frontStandard:
          borderColor = const Color(0xFF93C5FD);
          fillColor = const Color(0x99EFF6FF);
          titleColor = const Color(0xFF1D4ED8);
          break;
        case CinemaZone.centerVip:
          borderColor = const Color(0xFFFCD34D);
          fillColor = const Color(0xB3FFFBEB);
          titleColor = const Color(0xFFB45309);
          break;
        case CinemaZone.rearCouple:
          borderColor = const Color(0xFFFDA4AF);
          fillColor = const Color(0xB3FFF1F2);
          titleColor = const Color(0xFFBE123C);
          break;
      }

      cache.zoneFillPaint.color = fillColor;
      cache.zoneBorderPaint.color = borderColor;

      final rrect = cache.zoneRRects[zb.zone.id] ??
          RRect.fromRectAndRadius(zb.worldRect, const Radius.circular(16));
      canvas.drawRRect(rrect, cache.zoneFillPaint);
      canvas.drawRRect(rrect, cache.zoneBorderPaint);

      // Vẽ nhãn phân khu rõ ràng ở góc trên bên trái của mỗi khu
      final tp = cache.getOrLayoutText(
        cacheKey: 'zone_title_light_${zb.zone.id}',
        text: zb.zone.title,
        style: TextStyle(
          color: titleColor,
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      );
      tp.paint(
        canvas,
        Offset(zb.worldRect.left + 16.0, zb.worldRect.top + 10.0),
      );
    }
  }

  void _drawRowBadges(Canvas canvas, CinemaGraphicsCache cache) {
    final badges = cache.getOrComputeRowBadges(controller.seats);
    cache.zoneFillPaint.color = const Color(0xFFF1F5F9);
    cache.zoneBorderPaint.color = const Color(0xFFCBD5E1);

    for (final badge in badges) {
      canvas.drawRRect(badge.leftBadgeRRect, cache.zoneFillPaint);
      canvas.drawRRect(badge.leftBadgeRRect, cache.zoneBorderPaint);
      canvas.drawRRect(badge.rightBadgeRRect, cache.zoneFillPaint);
      canvas.drawRRect(badge.rightBadgeRRect, cache.zoneBorderPaint);

      final tp = cache.getOrLayoutText(
        cacheKey: 'row_badge_light_${badge.rowName}',
        text: badge.rowName,
        style: const TextStyle(
          color: Color(0xFF334155),
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      );
      tp.paint(
        canvas,
        Offset(172.0 - tp.width / 2.0, badge.centerY - tp.height / 2.0),
      );
      tp.paint(
        canvas,
        Offset(1428.0 - tp.width / 2.0, badge.centerY - tp.height / 2.0),
      );
    }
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

      // Độ trong suốt: làm mờ rõ rệt (alpha = 0.16) nếu không khớp bộ lọc
      final double alphaMultiplier = matchesFilter ? 1.0 : 0.16;

      // Vẽ vòng sáng Spotlight hoặc Focus bằng RRect tiền tính toán trên CinemaSeat
      if (seat.id == highlightedId) {
        canvas.drawRRect(seat.spotlightRRect, cache.spotlightOuterPaint);
        canvas.drawRRect(seat.spotlightRRect, cache.spotlightRingPaint);
      } else if (seat.id == focusedId) {
        canvas.drawRRect(seat.focusRingRRect, cache.focusedRingPaint);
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

    // Xác định bảng màu sáng cho ghế Armchair / Sofa đôi
    Color cushionColor;
    Color armrestAndHeadrestColor;
    Color borderColor;
    double borderWidth = 1.5;

    switch (seat.status) {
      case SeatStatus.selected:
        cushionColor = const Color(0xFF10B981);
        armrestAndHeadrestColor = const Color(0xFF059669);
        borderColor = const Color(0xFF047857);
        borderWidth = 2.4;
        break;
      case SeatStatus.booked:
        cushionColor = const Color(0xFFE2E8F0);
        armrestAndHeadrestColor = const Color(0xFFCBD5E1);
        borderColor = const Color(0xFF94A3B8);
        borderWidth = 1.3;
        break;
      case SeatStatus.locked:
        cushionColor = const Color(0xFFFEE2E2);
        armrestAndHeadrestColor = const Color(0xFFFCA5A5);
        borderColor = const Color(0xFFEF4444);
        borderWidth = 1.5;
        break;
      case SeatStatus.available:
        switch (seat.type) {
          case SeatType.standard:
            cushionColor = const Color(0xFFDBEAFE);
            armrestAndHeadrestColor = const Color(0xFF3B82F6);
            borderColor = const Color(0xFF2563EB);
            break;
          case SeatType.vip:
            cushionColor = const Color(0xFFFEF3C7);
            armrestAndHeadrestColor = const Color(0xFFF59E0B);
            borderColor = const Color(0xFFD97706);
            borderWidth = 1.8;
            break;
          case SeatType.couple:
            cushionColor = const Color(0xFFFFE4E6);
            armrestAndHeadrestColor = const Color(0xFFF43F5E);
            borderColor = const Color(0xFFE11D48);
            borderWidth = 1.8;
            break;
        }
        break;
    }

    // Áp dụng độ trong suốt khi lọc
    if (alphaMultiplier < 0.99) {
      cushionColor =
          cushionColor.withValues(alpha: cushionColor.a * alphaMultiplier);
      armrestAndHeadrestColor = armrestAndHeadrestColor.withValues(
        alpha: armrestAndHeadrestColor.a * alphaMultiplier,
      );
      borderColor =
          borderColor.withValues(alpha: borderColor.a * alphaMultiplier);
    }

    // Hiệu ứng phát sáng nhẹ cho ghế đang được chọn
    if (seat.status == SeatStatus.selected && alphaMultiplier > 0.5) {
      cache.seatGlowPaint.color = const Color(0x5510B981);
      canvas.drawRRect(seat.glowRRect, cache.seatGlowPaint);
    }

    cache.seatFillPaint.color = cushionColor;
    cache.seatArmrestPaint.color = armrestAndHeadrestColor;
    cache.seatBorderPaint
      ..color = borderColor
      ..strokeWidth = borderWidth;

    // 1. Vẽ 2 tay vịn hai bên (Armrests)
    canvas.drawRRect(seat.leftArmrestRRect, cache.seatArmrestPaint);
    canvas.drawRRect(seat.rightArmrestRRect, cache.seatArmrestPaint);
    canvas.drawRRect(seat.leftArmrestRRect, cache.seatBorderPaint);
    canvas.drawRRect(seat.rightArmrestRRect, cache.seatBorderPaint);

    // 2. Vẽ đệm ngồi chính (Main Cushion)
    canvas.drawRRect(seat.cushionRRect, cache.seatFillPaint);
    canvas.drawRRect(seat.cushionRRect, cache.seatBorderPaint);

    // Nếu là ghế đôi Sweetbox, vẽ rãnh chia đôi 2 đệm sofa
    if (seat.type == SeatType.couple) {
      cache.symbolPaint
        ..color = borderColor.withValues(alpha: 0.45 * alphaMultiplier)
        ..strokeWidth = 1.3;
      canvas.drawLine(
        Offset(rect.center.dx, rect.top + 5.0),
        Offset(rect.center.dx, rect.bottom - 9.0),
        cache.symbolPaint,
      );
    }

    // 3. Vẽ đệm tựa lưng phía sau (Headrest / Backrest)
    canvas.drawRRect(seat.headrestRRect, cache.seatArmrestPaint);
    canvas.drawRRect(seat.headrestRRect, cache.seatBorderPaint);

    // 4. Vẽ biểu tượng trạng thái trực quan (Tick / Cross / Lock / Star) & Mã số ghế rõ nét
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
    final int textAlpha = (255 * alphaMultiplier).round();

    if (seat.status == SeatStatus.booked) {
      // Vẽ dấu chéo X nhỏ phía trên mã ghế cho ghế đã đặt
      cache.symbolPaint
        ..color = Color.fromARGB(textAlpha, 100, 116, 139)
        ..strokeWidth = 1.8;
      final cx = rect.center.dx;
      final cy = rect.top + 10.5;
      canvas.drawLine(
          Offset(cx - 3.5, cy - 3.5), Offset(cx + 3.5, cy + 3.5), cache.symbolPaint);
      canvas.drawLine(
          Offset(cx + 3.5, cy - 3.5), Offset(cx - 3.5, cy + 3.5), cache.symbolPaint);
    } else if (seat.status == SeatStatus.locked) {
      // Vẽ ký hiệu khóa / bảo trì !
      cache.symbolPaint
        ..color = Color.fromARGB(textAlpha, 220, 38, 38)
        ..strokeWidth = 2.0;
      final cx = rect.center.dx;
      final cy = rect.top + 10.5;
      canvas.drawLine(
          Offset(cx, cy - 4.0), Offset(cx, cy + 0.5), cache.symbolPaint);
      canvas.drawCircle(Offset(cx, cy + 3.5), 0.9, cache.symbolPaint);
    } else if (seat.status == SeatStatus.selected) {
      // Vẽ dấu tick ✓ trắng nổi bật phía trên mã ghế
      cache.symbolPaint
        ..color = Color.fromARGB(textAlpha, 255, 255, 255)
        ..strokeWidth = 2.2;
      final cx = rect.center.dx;
      final cy = rect.top + 10.5;
      cache.reusableSymbolPath
        ..reset()
        ..moveTo(cx - 5.0, cy)
        ..lineTo(cx - 1.2, cy + 3.6)
        ..lineTo(cx + 5.5, cy - 3.2);
      canvas.drawPath(cache.reusableSymbolPath, cache.symbolPaint);
    } else if (seat.type == SeatType.vip) {
      // Chấm sao vàng cam phía trên ghế VIP còn trống
      cache.seatArmrestPaint.color = Color.fromARGB(textAlpha, 217, 119, 6);
      canvas.drawCircle(
        Offset(rect.center.dx, rect.top + 9.0),
        2.1,
        cache.seatArmrestPaint,
      );
    } else if (seat.type == SeatType.couple) {
      // Hai chấm đôi tượng trưng ghế Couple Sweetbox
      cache.seatArmrestPaint.color = Color.fromARGB(textAlpha, 225, 29, 72);
      canvas.drawCircle(
        Offset(rect.center.dx - 7.5, rect.top + 9.0),
        2.0,
        cache.seatArmrestPaint,
      );
      canvas.drawCircle(
        Offset(rect.center.dx + 7.5, rect.top + 9.0),
        2.0,
        cache.seatArmrestPaint,
      );
    }

    // Luôn hiển thị rõ Mã số ghế (A01..K11) trên tất cả 184 ghế
    final Color labelColor;
    switch (seat.status) {
      case SeatStatus.selected:
        labelColor = Color.fromARGB(textAlpha, 255, 255, 255);
        break;
      case SeatStatus.booked:
        labelColor = Color.fromARGB(textAlpha, 100, 116, 139);
        break;
      case SeatStatus.locked:
        labelColor = Color.fromARGB(textAlpha, 185, 28, 28);
        break;
      case SeatStatus.available:
        switch (seat.type) {
          case SeatType.standard:
            labelColor = Color.fromARGB(textAlpha, 30, 58, 138);
            break;
          case SeatType.vip:
            labelColor = Color.fromARGB(textAlpha, 146, 64, 14);
            break;
          case SeatType.couple:
            labelColor = Color.fromARGB(textAlpha, 159, 18, 57);
            break;
        }
        break;
    }

    final tp = cache.getOrLayoutText(
      cacheKey: 'seat_light_${seat.id}_${seat.status.name}_$textAlpha',
      text: seat.label,
      style: TextStyle(
        color: labelColor,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
      ),
    );

    final double textY = (seat.status == SeatStatus.available &&
            seat.type == SeatType.standard)
        ? rect.center.dy - tp.height / 2.0 - 2.5
        : rect.bottom - tp.height - 10.5;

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
        cacheKey: 'exit_light_$label',
        text: label,
        style: const TextStyle(
          color: Color(0xFF059669),
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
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
