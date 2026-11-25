import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';

import '../controllers/cinema_map_controller.dart';
import '../data/mock_cinema_data.dart';
import '../models/seat_model.dart';
import '../theme/app_theme.dart';

/// Dữ liệu huy hiệu hàng ghế đã được tiền tính toán hình học
class PrecomputedRowBadge {
  final String rowName;
  final double centerY;
  final RRect leftRRect;
  final RRect rightRRect;

  const PrecomputedRowBadge({
    required this.rowName,
    required this.centerY,
    required this.leftRRect,
    required this.rightRRect,
  });
}

class _SeatVisual {
  final Color cushion;
  final Color back;
  final Color border;
  final Color label;
  const _SeatVisual({
    required this.cushion,
    required this.back,
    required this.border,
    required this.label,
  });
}

/// Bộ nhớ đệm tài nguyên đồ họa (Graphics Resource Pool).
/// Tuân thủ nghiêm ngặt Mục 3.4: Không khởi tạo lặp lại Paint, Path, Rect, RRect
/// hoặc gọi TextPainter.layout() lặp lại bên trong hàm paint().
class CinemaGraphicsCache {
  CinemaGraphicsCache._() {
    _initStaticPaths();
  }

  static final CinemaGraphicsCache instance = CinemaGraphicsCache._();

  String? _boundTokenId;

  final Paint floorPaint = Paint()..style = PaintingStyle.fill;
  final Paint floorBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;

  final Paint screenConePaint = Paint()..style = PaintingStyle.fill;
  final Paint screenGlowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 14.0
    ..strokeCap = StrokeCap.round
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);
  final Paint screenArcPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5.5
    ..strokeCap = StrokeCap.round;

  final Paint zoneFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint zoneBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1;

  final Paint rowBadgeFillPaint = Paint()..style = PaintingStyle.fill;

  final Paint seatFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatBackPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1;
  final Paint selectionRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.4;

  final Paint symbolPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  final Paint spotlightOuterPaint = Paint()..style = PaintingStyle.fill;
  final Paint spotlightRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6;
  final Paint focusedRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0;

  final Path screenArcPath = Path();
  final Path screenConePath = Path();
  final Path reusableSymbolPath = Path();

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
  List<PrecomputedRowBadge>? _cachedRowBadges;
  final Map<String, TextPainter> _textCache = {};

  void _initStaticPaths() {
    const rect = MockCinemaData.screenRect;
    screenArcPath.moveTo(rect.left, rect.bottom);
    screenArcPath.quadraticBezierTo(
      rect.center.dx,
      rect.top - 18.0,
      rect.right,
      rect.bottom,
    );

    screenConePath.moveTo(rect.left, rect.bottom);
    screenConePath.quadraticBezierTo(
      rect.center.dx,
      rect.top - 18.0,
      rect.right,
      rect.bottom,
    );
    screenConePath.lineTo(MockCinemaData.worldWidth - 32, 340);
    screenConePath.lineTo(32, 340);
    screenConePath.close();

    for (final zb in MockCinemaData.getZoneBoundaries()) {
      zoneRRects[zb.zone.id] =
          RRect.fromRectAndRadius(zb.worldRect, const Radius.circular(14));
    }
  }

  /// Đồng bộ màu Paint một lần mỗi khi đổi chủ đề Astryx (không cấp phát mỗi frame).
  void bindTheme(AstryxTokens tokens) {
    if (_boundTokenId == tokens.id) return;
    _boundTokenId = tokens.id;
    _textCache.clear();

    floorPaint.color = tokens.canvasFloor;
    floorBorderPaint.color = tokens.border;

    screenConePaint.shader = ui.Gradient.linear(
      const Offset(MockCinemaData.worldWidth / 2.0, 40),
      const Offset(MockCinemaData.worldWidth / 2.0, 340),
      [
        tokens.accent.withValues(alpha: tokens.isDark ? 0.22 : 0.12),
        tokens.accent.withValues(alpha: 0.0),
      ],
    );
    screenGlowPaint.color =
        tokens.accent.withValues(alpha: tokens.isDark ? 0.42 : 0.22);
    screenArcPaint.color = tokens.accent;

    rowBadgeFillPaint.color = tokens.neutralTrack;
    selectionRingPaint.color = tokens.selectionRing;

    spotlightOuterPaint.color = tokens.accent.withValues(alpha: 0.16);
    spotlightRingPaint.color = tokens.accent;
    focusedRingPaint.color = tokens.textPrimary.withValues(alpha: 0.55);
  }

  List<PrecomputedRowBadge> getOrComputeRowBadges(List<CinemaSeat> seats) {
    if (_cachedRowBadges != null) return _cachedRowBadges!;

    final seenRows = <String, double>{};
    for (final seat in seats) {
      seenRows.putIfAbsent(seat.row, () => seat.worldRect.center.dy);
    }

    _cachedRowBadges = [
      for (final e in seenRows.entries)
        PrecomputedRowBadge(
          rowName: e.key,
          centerY: e.value,
          leftRRect: RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(56.0, e.value), width: 26, height: 24),
            const Radius.circular(6),
          ),
          rightRRect: RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(1224.0, e.value), width: 26, height: 24),
            const Radius.circular(6),
          ),
        ),
    ];
    return _cachedRowBadges!;
  }

  TextPainter getOrLayoutText({
    required String cacheKey,
    required String text,
    required TextStyle style,
    TextAlign textAlign = TextAlign.center,
  }) {
    return getOrLayoutSpan(
      cacheKey: cacheKey,
      span: TextSpan(text: text, style: style),
      textAlign: textAlign,
    );
  }

  TextPainter getOrLayoutSpan({
    required String cacheKey,
    required TextSpan span,
    TextAlign textAlign = TextAlign.left,
  }) {
    final existing = _textCache[cacheKey];
    if (existing != null) return existing;

    if (_textCache.length > 2500) {
      _textCache.clear();
    }

    final tp = TextPainter(
      text: TextSpan(
        style: const TextStyle(fontFamily: AppTheme.fontFamily),
        children: [span],
      ),
      textAlign: textAlign,
      textDirection: TextDirection.ltr,
    )..layout();
    _textCache[cacheKey] = tp;
    return tp;
  }
}

/// Lớp vẽ sơ đồ khán phòng trên một bề mặt Canvas duy nhất theo token Meta Astryx.
class CinemaCanvasPainter extends CustomPainter {
  final CinemaMapController controller;
  final AstryxTokens tokens;

  final Animation<double> feedback;
  final String? feedbackSeatId;

  CinemaCanvasPainter({
    required this.feedback,
    required this.feedbackSeatId,
    required this.controller,
    required this.tokens,
  }) : super(repaint: Listenable.merge([controller, feedback]));

  @override
  void paint(Canvas canvas, Size size) {
    final cache = CinemaGraphicsCache.instance..bindTheme(tokens);

    canvas.save();
    canvas.translate(controller.panOffset.dx, controller.panOffset.dy);
    canvas.scale(controller.scale);

    // 1. Nền sàn khán phòng chuẩn Astryx Card surface
    canvas.drawRRect(CinemaGraphicsCache.floorRRect, cache.floorPaint);


    // 2. Màn hình cong IMAX & vùng sáng định hướng
    _drawCinemaScreen(canvas, cache);

    // 3. Phân khu ghế (Categorical surfaces)
    _drawZones(canvas, cache);

    // 4. Lối đi ngang
    _drawAisles(canvas, cache);

    // 5. Huy hiệu hàng A..K hai bên
    _drawRowBadges(canvas, cache);

    // 6. Toàn bộ 184 ghế
    _drawAllSeats(canvas, cache);

    // 7. Lối ra & lối vào chính
    _drawExitMarkers(canvas, cache);

    canvas.restore();
  }

  void _drawCinemaScreen(Canvas canvas, CinemaGraphicsCache cache) {
    canvas.drawPath(cache.screenConePath, cache.screenConePaint);
    canvas.drawPath(cache.screenArcPath, cache.screenGlowPaint);
    canvas.drawPath(cache.screenArcPath, cache.screenArcPaint);

    final title = cache.getOrLayoutText(
      cacheKey: 'screen_title',
      text: 'MÀN HÌNH',
      style: TextStyle(
        color: tokens.textSecondary,
        fontSize: 25,
        letterSpacing: 3,
        fontWeight: FontWeight.w600,
      ),
    );
    title.paint(canvas,
      Offset((MockCinemaData.worldWidth - title.width) / 2.0, 82.0),
    );
  }

  void _drawZones(Canvas canvas, CinemaGraphicsCache cache) {
    for (final zb in controller.zoneBoundaries) {
      final AstryxTone tone;
      final String badgeText;
      final String detail;
      switch (zb.zone) {
        case CinemaZone.frontStandard:
          tone = tokens.blueTone;
          badgeText = 'Khu A';
          detail = 'Ghế thường · 90k';
          break;
        case CinemaZone.centerVip:
          tone = tokens.orangeTone;
          badgeText = 'Khu B';
          detail = 'Ghế VIP · 125k';
          break;
        case CinemaZone.rearCouple:
          tone = tokens.pinkTone;
          badgeText = 'Khu C';
          detail = 'Ghế đôi · 240k';
          break;
      }

      cache.zoneFillPaint.color =
          tone.bg.withValues(alpha: tokens.isDark ? 0.12 : 0.25);
      cache.zoneBorderPaint.color =
          tone.border.withValues(alpha: tokens.isDark ? 0.12 : 0.25);

      final rrect = cache.zoneRRects[zb.zone.id]!;
      canvas.drawRRect(rrect, cache.zoneFillPaint);
      canvas.drawRRect(rrect, cache.zoneBorderPaint);

      final name = cache.getOrLayoutText(
        cacheKey: 'zone_name_${zb.zone.id}', text: badgeText,
        style: TextStyle(color: tone.text, fontSize: 20, fontWeight: FontWeight.w700),
      );
      final description = cache.getOrLayoutText(
        cacheKey: 'zone_detail_${zb.zone.id}', text: detail,
        style: TextStyle(color: tokens.textSecondary, fontSize: 18, fontWeight: FontWeight.w500),
      );
      final x = zb.worldRect.left + 16;
      final y = zb.worldRect.top + 10;
      name.paint(canvas, Offset(x, y));
      description.paint(canvas, Offset(x + name.width + 16, y + (name.height - description.height) / 2));
    }
  }

  void _drawAisles(Canvas canvas, CinemaGraphicsCache cache) {
    for (final aisle in controller.aisles) {
      if (aisle.isVertical) continue;
      final tp = cache.getOrLayoutText(
        cacheKey: 'aisle_label',
        text: 'Lối đi ngang',
        style: TextStyle(
          color: tokens.textDisabled,
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
        ),
      );
      tp.paint(canvas,
        Offset(
          aisle.worldRect.center.dx - tp.width / 2.0,
          aisle.worldRect.center.dy - tp.height / 2.0,
        ),
      );
    }
  }

  void _drawRowBadges(Canvas canvas, CinemaGraphicsCache cache) {
    final badges = cache.getOrComputeRowBadges(controller.seats);
    for (final badge in badges) {
      canvas.drawRRect(badge.leftRRect, cache.rowBadgeFillPaint);
      canvas.drawRRect(badge.rightRRect, cache.rowBadgeFillPaint);

      final tp = cache.getOrLayoutText(
        cacheKey: 'row_${badge.rowName}',
        text: badge.rowName,
        style: TextStyle(
          color: tokens.textSecondary,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      );
      tp.paint(canvas,
        Offset(56.0 - tp.width / 2.0, badge.centerY - tp.height / 2.0),
      );
      tp.paint(canvas,
        Offset(1224.0 - tp.width / 2.0, badge.centerY - tp.height / 2.0),
      );
    }
  }

  void _drawAllSeats(Canvas canvas, CinemaGraphicsCache cache) {
    final filter = controller.filterState;
    final hasFilter = filter.hasActiveFilter;
    final hideNonMatching = controller.hideFilteredOutSeats;
    final highlightedId = controller.highlightedSeatId;
    final focusedId = controller.focusedSeat?.id;

    final visible = controller.screenRectToWorldRect(Offset.zero & controller.viewportSize).inflate(16);
    for (final seat in controller.seats) {
      if (!visible.overlaps(seat.worldRect)) continue;
      final matchesFilter = !hasFilter || filter.matches(seat);
      if (!matchesFilter && hideNonMatching && seat.id != highlightedId) continue;

      final double alphaMultiplier = matchesFilter || seat.id == highlightedId ? 1.0 : 0.18;

      if (seat.id == highlightedId) {
        canvas.drawRRect(seat.spotlightRRect, cache.spotlightOuterPaint);
        canvas.drawRRect(seat.spotlightRRect, cache.spotlightRingPaint);
      } else if (seat.id == focusedId) {
        canvas.drawRRect(seat.focusRingRRect, cache.focusedRingPaint);
      }

      final animate = seat.id == feedbackSeatId && feedback.value < 1;
      if (animate) {
        final center = seat.worldRect.center;
        final t = feedback.value;
        final scale = t < 0.36
            ? 0.9 + 0.23 * Curves.easeOut.transform(t / 0.36)
            : 1.13 - 0.13 * Curves.easeOutCubic.transform((t - 0.36) / 0.64);
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.scale(scale);
        canvas.translate(-center.dx, -center.dy);
      }
      _drawSingleSeatItem(
        canvas: canvas,
        cache: cache,
        seat: seat,
        alphaMultiplier: alphaMultiplier,
      );
      if (animate) canvas.restore();
    }
  }

  _SeatVisual _visualFor(CinemaSeat seat) {
    switch (seat.status) {
      case SeatStatus.selected:
        final backMix =
            Color.lerp(tokens.accent, tokens.onAccent, 0.22) ?? tokens.accent;
        return _SeatVisual(
          cushion: tokens.accent,
          back: backMix,
          border: tokens.accent,
          label: tokens.onAccent,
        );
      case SeatStatus.booked:
        return _SeatVisual(
          cushion: tokens.grayTone.bg,
          back: tokens.grayTone.border,
          border: tokens.grayTone.border,
          label: tokens.textDisabled,
        );
      case SeatStatus.locked:
        return _SeatVisual(
          cushion: tokens.errorTone.bg,
          back: tokens.errorTone.border,
          border: tokens.errorTone.border,
          label: tokens.errorTone.text,
        );
      case SeatStatus.available:
        final AstryxTone tone;
        switch (seat.type) {
          case SeatType.standard:
            tone = tokens.blueTone;
            break;
          case SeatType.vip:
            tone = tokens.orangeTone;
            break;
          case SeatType.couple:
            tone = tokens.pinkTone;
            break;
        }
        return _SeatVisual(
          cushion: tone.bg,
          back: tone.accent.withValues(alpha: tokens.isDark ? 0.88 : 0.82),
          border: tone.border,
          label: tone.text,
        );
    }
  }

  static Color _fade(Color c, double k) =>
      k >= 0.99 ? c : c.withValues(alpha: c.a * k);

  void _drawSingleSeatItem({
    required Canvas canvas,
    required CinemaGraphicsCache cache,
    required CinemaSeat seat,
    required double alphaMultiplier,
  }) {
    final rect = seat.worldRect;
    final v = _visualFor(seat);
    final cushion = _fade(v.cushion, alphaMultiplier);
    final back = _fade(v.back, alphaMultiplier);
    final border = _fade(v.border, alphaMultiplier);
    final label = _fade(v.label, alphaMultiplier);

    // Vòng chọn kiểu Astryx (`--shadow-inset-selected`)
    if (seat.status == SeatStatus.selected && alphaMultiplier > 0.5) {
      canvas.drawRRect(seat.focusRingRRect, cache.selectionRingPaint);
    }

    cache.seatFillPaint.color = cushion;
    cache.seatBackPaint.color = back;
    cache.seatBorderPaint.color = border;

    // 1. Hai tay vịn
    canvas.drawRRect(seat.leftArmrestRRect, cache.seatBackPaint);
    canvas.drawRRect(seat.rightArmrestRRect, cache.seatBackPaint);

    // 2. Đệm ngồi + viền mảnh Astryx
    canvas.drawRRect(seat.cushionRRect, cache.seatFillPaint);
    canvas.drawRRect(seat.cushionRRect, cache.seatBorderPaint);

    if (seat.type == SeatType.couple) {
      cache.symbolPaint
        ..color = border.withValues(alpha: border.a * 0.65)
        ..strokeWidth = 1.2;
      canvas.drawLine(
        Offset(rect.center.dx, rect.top + 6.0),
        Offset(rect.center.dx, rect.bottom - 10.5),
        cache.symbolPaint,
      );
    }

    // 3. Tựa lưng
    canvas.drawRRect(seat.headrestRRect, cache.seatBackPaint);

    // 4. Ký hiệu trạng thái & nhãn ghế
    _drawSeatOverlaySymbolAndLabel(
      canvas: canvas,
      cache: cache,
      seat: seat,
      rect: rect,
      labelColor: label,
      alphaMultiplier: alphaMultiplier,
    );
  }

  void _drawSeatOverlaySymbolAndLabel({
    required Canvas canvas,
    required CinemaGraphicsCache cache,
    required CinemaSeat seat,
    required Rect rect,
    required Color labelColor,
    required double alphaMultiplier,
  }) {
    final cx = rect.center.dx;
    final hasSymbol = seat.status != SeatStatus.available;

    if (seat.status == SeatStatus.booked) {
      cache.symbolPaint
        ..color = labelColor
        ..strokeWidth = 1.7;
      final cy = rect.top + 11.0;
      canvas.drawLine(
          Offset(cx - 3.3, cy - 3.3), Offset(cx + 3.3, cy + 3.3), cache.symbolPaint);
      canvas.drawLine(
          Offset(cx + 3.3, cy - 3.3), Offset(cx - 3.3, cy + 3.3), cache.symbolPaint);
    } else if (seat.status == SeatStatus.locked) {
      cache.symbolPaint
        ..color = labelColor
        ..strokeWidth = 1.9;
      final cy = rect.top + 11.0;
      canvas.drawLine(Offset(cx, cy - 4.0), Offset(cx, cy + 0.5), cache.symbolPaint);
      canvas.drawCircle(Offset(cx, cy + 3.5), 0.9, cache.symbolPaint);
    } else if (seat.status == SeatStatus.selected) {
      cache.symbolPaint
        ..color = labelColor
        ..strokeWidth = 2.2;
      final cy = rect.top + 11.0;
      cache.reusableSymbolPath
        ..reset()
        ..moveTo(cx - 5.0, cy)
        ..lineTo(cx - 1.2, cy + 3.6)
        ..lineTo(cx + 5.5, cy - 3.2);
      canvas.drawPath(cache.reusableSymbolPath, cache.symbolPaint);
    }

    final tp = cache.getOrLayoutText(
      cacheKey:
          'seat_${seat.id}_${seat.status.name}_${(alphaMultiplier * 100).round()}',
      text: seat.label,
      style: TextStyle(
        color: labelColor,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        fontFeatures: AppTheme.tabular,
      ),
    );

    final double textY = hasSymbol
        ? rect.bottom - tp.height - 10.5
        : rect.top + (rect.height - 9.0 - tp.height) / 2.0 + 1.0;

    tp.paint(canvas, Offset(cx - tp.width / 2.0, textY));
  }

  void _drawExitMarkers(Canvas canvas, CinemaGraphicsCache cache) {
    const exits = [
      (Offset(96, 450), 'exit_l', '← EXIT'),
      (Offset(1184, 450), 'exit_r', 'EXIT →'),
    ];
    for (final item in exits) {
      final tp = cache.getOrLayoutText(
        cacheKey: item.$2,
        text: item.$3,
        style: TextStyle(
          color: tokens.successTone.accent,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      );
      tp.paint(canvas,
        Offset(item.$1.dx - tp.width / 2.0, item.$1.dy - tp.height / 2.0),
      );
    }

    final entrance = cache.getOrLayoutText(
      cacheKey: 'entrance',
      text: 'Lối vào chính',
      style: TextStyle(
        color: tokens.textSecondary,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
    );
    entrance.paint(canvas,
      Offset(640 - entrance.width / 2.0, MockCinemaData.worldHeight - 16 - entrance.height / 2.0),
    );
  }

  @override
  bool shouldRepaint(covariant CinemaCanvasPainter oldDelegate) {
    return oldDelegate.controller != controller ||
        oldDelegate.tokens.id != tokens.id ||
        oldDelegate.feedback != feedback || oldDelegate.feedbackSeatId != feedbackSeatId;
  }
}
