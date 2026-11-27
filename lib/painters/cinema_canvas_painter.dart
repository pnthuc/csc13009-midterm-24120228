import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';

import '../controllers/cinema_map_controller.dart';
import '../data/mock_cinema_data.dart';
import '../models/seat_model.dart';
import '../theme/app_theme.dart';

/// Dữ liệu huy hiệu hàng ghế A..K tiền tính toán hình học một lần duy nhất.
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
  final Color arm;
  final Color border;
  final Color label;
  final bool drawBorder;

  const _SeatVisual({
    required this.cushion,
    required this.back,
    required this.arm,
    required this.border,
    required this.label,
    this.drawBorder = true,
  });
}

/// Bộ nhớ đệm tài nguyên đồ họa (Graphics Resource Pool).
/// Tuân thủ nghiêm ngặt Mục 3.4: Khởi tạo một lần duy nhất toàn bộ Paint, Shader, Path, RRect
/// và dùng lazy styleBuilder để không cấp phát TextStyle khi trúng cache trong paint().
class CinemaGraphicsCache {
  CinemaGraphicsCache._() {
    _initStaticPaintsAndPaths();
  }

  static final CinemaGraphicsCache instance = CinemaGraphicsCache._();

  final Paint floorPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.canvasFloor;

  final Paint screenConePaint = Paint()..style = PaintingStyle.fill;
  final Paint screenGlowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 18.0
    ..strokeCap = StrokeCap.round
    ..color = CinemaColors.screenSlateDark.withValues(alpha: 0.12)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12.0);
  final Paint screenFasciaPaint = Paint()..style = PaintingStyle.fill;
  final Paint screenCorePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round
    ..color = Colors.white.withValues(alpha: 0.72);

  final Paint aisleGuidePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..strokeCap = StrokeCap.round
    ..color = CinemaColors.borderEmphasized.withValues(alpha: 0.68);
  final Paint aisleStepLedPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.textDisabled.withValues(alpha: 0.35);

  final Paint rowBadgeFillPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.backgroundSurface;
  final Paint rowBadgeBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9
    ..color = CinemaColors.borderEmphasized;

  final Paint seatFillPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatBackPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatArmPaint = Paint()..style = PaintingStyle.fill;
  final Paint seatBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9;
  final Paint selectionHaloPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.accent.withValues(alpha: 0.14);
  final Paint selectionRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..color = CinemaColors.selectionRing;

  final Paint symbolPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint symbolDotPaint = Paint()..style = PaintingStyle.fill;

  final Paint spotlightOuterPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.accent.withValues(alpha: 0.18);
  final Paint spotlightRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6
    ..color = CinemaColors.accent;
  final Paint focusedRingPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..color = CinemaColors.textPrimary.withValues(alpha: 0.45);

  final Paint exitBadgeFillPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.exitTone.bg;
  final Paint exitBadgeBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9
    ..color = CinemaColors.exitTone.border;

  final Paint minimapBgPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.backgroundSurface.withValues(alpha: 0.94);
  final Paint minimapBorderPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0
    ..color = CinemaColors.borderEmphasized;
  final Paint minimapBlockPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.textSecondary.withValues(alpha: 0.20);
  final Paint minimapSelectedPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.accent;
  final Paint minimapViewportPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4
    ..color = CinemaColors.accent;
  final Paint minimapViewportFillPaint = Paint()
    ..style = PaintingStyle.fill
    ..color = CinemaColors.accent.withValues(alpha: 0.12);

  final Path screenArcPath = Path();
  final Path screenFasciaPath = Path();
  final Path screenConePath = Path();
  final Path aisleLinesPath = Path();
  final Path aisleStepLedsPath = Path();
  final Path reusableSymbolPath = Path();
  final Path minimapScreenPath = Path();
  final Path minimapBlocksPath = Path();

  Size _cachedMinimapViewport = Size.zero;
  RRect _cachedMinimapBoxRRect = RRect.zero;

  static final RRect floorRRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(
      0,
      0,
      MockCinemaData.worldWidth,
      MockCinemaData.worldHeight,
    ),
    const Radius.circular(24),
  );

  static final RRect leftExitBadge = RRect.fromRectAndRadius(
    Rect.fromCenter(center: const Offset(76, 450), width: 62, height: 21),
    const Radius.circular(6),
  );
  static final RRect rightExitBadge = RRect.fromRectAndRadius(
    Rect.fromCenter(center: const Offset(1204, 450), width: 62, height: 21),
    const Radius.circular(6),
  );

  static const List<Rect> minimapWorldBlocks = [
    Rect.fromLTWH(84, 186, 224, 232),
    Rect.fromLTWH(354, 186, 572, 232),
    Rect.fromLTWH(972, 186, 224, 232),
    Rect.fromLTWH(84, 526, 224, 294),
    Rect.fromLTWH(354, 526, 572, 294),
    Rect.fromLTWH(972, 526, 224, 294),
    Rect.fromLTWH(102, 928, 188, 118),
    Rect.fromLTWH(354, 928, 572, 118),
    Rect.fromLTWH(990, 928, 188, 118),
  ];

  List<PrecomputedRowBadge>? _cachedRowBadges;
  final Map<String, TextPainter> _textCache = {};

  void _initStaticPaintsAndPaths() {
    const rect = MockCinemaData.screenRect;
    final leftX = rect.left - 8.0;
    final rightX = rect.right + 8.0;
    final wingY = rect.bottom + 6.0;

    screenConePaint.shader = ui.Gradient.linear(
      const Offset(MockCinemaData.worldWidth / 2.0, 26),
      const Offset(MockCinemaData.worldWidth / 2.0, 390),
      [
        CinemaColors.screenSlateDark.withValues(alpha: 0.08),
        CinemaColors.screenSlateDark.withValues(alpha: 0.02),
        CinemaColors.screenSlateDark.withValues(alpha: 0.0),
      ],
      const [0.0, 0.45, 1.0],
    );

    screenFasciaPaint.shader = ui.Gradient.linear(
      const Offset(112, 54),
      const Offset(1168, 54),
      const [
        CinemaColors.screenSlateLight,
        CinemaColors.screenSlateDark,
        CinemaColors.screenSlateLight,
      ],
      const [0.0, 0.5, 1.0],
    );

    screenArcPath
      ..moveTo(leftX, wingY)
      ..quadraticBezierTo(
        rect.center.dx,
        rect.top - 24.0,
        rightX,
        wingY,
      );

    screenFasciaPath
      ..moveTo(leftX, wingY - 1.6)
      ..quadraticBezierTo(
        rect.center.dx,
        rect.top - 29.0,
        rightX,
        wingY - 1.6,
      )
      ..lineTo(rightX, wingY + 2.2)
      ..quadraticBezierTo(
        rect.center.dx,
        rect.top - 18.5,
        leftX,
        wingY + 2.2,
      )
      ..close();

    screenConePath
      ..moveTo(leftX, wingY + 1.0)
      ..quadraticBezierTo(
        rect.center.dx,
        rect.top - 20.0,
        rightX,
        wingY + 1.0,
      )
      ..lineTo(MockCinemaData.worldWidth - 24.0, 390.0)
      ..lineTo(24.0, 390.0)
      ..close();

    const rowCentersY = <double>[
      209, 271, 333, 395,
      549, 611, 673, 735, 797,
      953, 1021,
    ];
    for (final y in rowCentersY) {
      aisleStepLedsPath
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(331.0, y), width: 8.0, height: 2.6),
            const Radius.circular(2.0),
          ),
        )
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(949.0, y), width: 8.0, height: 2.6),
            const Radius.circular(2.0),
          ),
        );
    }

    aisleLinesPath
      ..moveTo(118, 450)
      ..lineTo(304, 450)
      ..moveTo(358, 450)
      ..lineTo(564, 450)
      ..moveTo(716, 450)
      ..lineTo(922, 450)
      ..moveTo(976, 450)
      ..lineTo(1162, 450)
      ..moveTo(84, 855)
      ..lineTo(304, 855)
      ..moveTo(358, 855)
      ..lineTo(564, 855)
      ..moveTo(716, 855)
      ..lineTo(922, 855)
      ..moveTo(976, 855)
      ..lineTo(1196, 855);
  }

  void ensureMinimapGeometry(Size viewportSize) {
    if (_cachedMinimapViewport == viewportSize) return;
    _cachedMinimapViewport = viewportSize;

    const mapW = 94.0;
    const mapH = 82.0;
    final boxRect = Rect.fromLTWH(
      viewportSize.width - mapW - 12.0,
      10.0,
      mapW,
      mapH,
    );
    _cachedMinimapBoxRRect =
        RRect.fromRectAndRadius(boxRect, const Radius.circular(8));

    const pad = 6.5;
    const innerW = mapW - pad * 2;
    const innerH = mapH - pad * 2;
    const sx = innerW / MockCinemaData.worldWidth;
    const sy = innerH / MockCinemaData.worldHeight;
    final originX = boxRect.left + pad;
    final originY = boxRect.top + pad;

    minimapScreenPath
      ..reset()
      ..moveTo(originX + 120 * sx, originY + 60 * sy)
      ..quadraticBezierTo(
        originX + 640 * sx,
        originY + 12 * sy,
        originX + 1160 * sx,
        originY + 60 * sy,
      );

    minimapBlocksPath.reset();
    for (final block in minimapWorldBlocks) {
      minimapBlocksPath.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            originX + block.left * sx,
            originY + block.top * sy,
            block.width * sx,
            block.height * sy,
          ),
          const Radius.circular(1.6),
        ),
      );
    }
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
            Rect.fromCenter(
              center: Offset(46.0, e.value),
              width: 26,
              height: 24,
            ),
            const Radius.circular(6),
          ),
          rightRRect: RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(1234.0, e.value),
              width: 26,
              height: 24,
            ),
            const Radius.circular(6),
          ),
        ),
    ];
    return _cachedRowBadges!;
  }

  TextPainter getOrLayoutText({
    required String cacheKey,
    required String text,
    required TextStyle Function() styleBuilder,
    TextAlign textAlign = TextAlign.center,
  }) {
    final existing = _textCache[cacheKey];
    if (existing != null) return existing;

    if (_textCache.length > 3000) {
      _textCache.clear();
    }

    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: styleBuilder().copyWith(fontFamily: AppTheme.fontFamily),
      ),
      textAlign: textAlign,
      textDirection: TextDirection.ltr,
    )..layout();
    _textCache[cacheKey] = tp;
    return tp;
  }
}

/// Lớp vẽ sơ đồ khán phòng 184 ghế trên một bề mặt Canvas duy nhất.
class CinemaCanvasPainter extends CustomPainter {
  final CinemaMapController controller;
  final Animation<double> feedback;
  final String? feedbackSeatId;

  CinemaCanvasPainter({
    required this.feedback,
    required this.feedbackSeatId,
    required this.controller,
  }) : super(repaint: Listenable.merge([controller, feedback]));

  @override
  void paint(Canvas canvas, Size size) {
    final cache = CinemaGraphicsCache.instance;

    canvas.save();
    canvas.translate(controller.panOffset.dx, controller.panOffset.dy);
    canvas.scale(controller.scale);

    // 1. Mặt sàn khán phòng tràn viền liền mạch
    canvas.drawRRect(CinemaGraphicsCache.floorRRect, cache.floorPaint);

    // 2. Màn hình chiếu cong xám bạc kiến trúc & vùng hắt sáng dịu
    _drawCinemaScreen(canvas, cache);

    // 3. Phân khu đối xứng, vạch dẫn lối đi & vạch bậc thang dọc
    _drawArchitecturalZonesAndAisles(canvas, cache);

    // 4. Huy hiệu hàng A..K hai bên khán phòng
    _drawRowBadges(canvas, cache);

    // 5. Toàn bộ 184 ghế (kèm Frustum Culling & Progressive Zoom LOD)
    _drawAllSeats(canvas, cache);

    // 6. Cửa thoát hiểm (EXIT) & Lối vào chính
    _drawExitMarkers(canvas, cache);

    canvas.restore();

    // 7. Radar Minimap định hướng góc trên phải khi phóng to
    _drawMinimapOverlayIfZoomed(canvas, size, cache);
  }

  void _drawCinemaScreen(Canvas canvas, CinemaGraphicsCache cache) {
    canvas.drawPath(cache.screenConePath, cache.screenConePaint);
    canvas.drawPath(cache.screenArcPath, cache.screenGlowPaint);
    canvas.drawPath(cache.screenFasciaPath, cache.screenFasciaPaint);
    canvas.drawPath(cache.screenArcPath, cache.screenCorePaint);

    final title = cache.getOrLayoutText(
      cacheKey: 'screen_title',
      text: 'Màn hình',
      styleBuilder: () => const TextStyle(
        color: CinemaColors.textSecondary,
        fontSize: 17.0,
        letterSpacing: 1.8,
        fontWeight: FontWeight.w600,
      ),
    );
    title.paint(
      canvas,
      Offset((MockCinemaData.worldWidth - title.width) / 2.0, 80.0),
    );
  }

  void _drawArchitecturalZonesAndAisles(
    Canvas canvas,
    CinemaGraphicsCache cache,
  ) {
    canvas.drawPath(cache.aisleLinesPath, cache.aisleGuidePaint);
    canvas.drawPath(cache.aisleStepLedsPath, cache.aisleStepLedPaint);

    const centerX = MockCinemaData.worldWidth / 2.0;

    for (final zb in controller.zoneBoundaries) {
      final SeatTone tone;
      final String badgeText;
      final String typeText;
      final String priceText;
      switch (zb.zone) {
        case CinemaZone.frontStandard:
          tone = CinemaColors.standardTone;
          badgeText = 'Khu A';
          typeText = 'Ghế thường';
          priceText = '90.000 đ';
          break;
        case CinemaZone.centerVip:
          tone = CinemaColors.vipTone;
          badgeText = 'Khu B';
          typeText = 'Ghế VIP';
          priceText = '125.000 đ';
          break;
        case CinemaZone.rearCouple:
          tone = CinemaColors.coupleTone;
          badgeText = 'Khu C';
          typeText = 'Ghế đôi';
          priceText = '240.000 đ';
          break;
      }

      final y = zb.worldRect.top + 16.0;
      final name = cache.getOrLayoutText(
        cacheKey: 'zone_name_${zb.zone.id}',
        text: badgeText,
        styleBuilder: () => TextStyle(
          color: tone.text,
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
        ),
      );
      final description = cache.getOrLayoutText(
        cacheKey: 'zone_type_${zb.zone.id}',
        text: typeText,
        styleBuilder: () => const TextStyle(
          color: CinemaColors.textSecondary,
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
      );
      final price = cache.getOrLayoutText(
        cacheKey: 'zone_price_${zb.zone.id}',
        text: priceText,
        styleBuilder: () => TextStyle(
          color: CinemaColors.textSecondary.withValues(alpha: 0.72),
          fontSize: 14.0,
          fontWeight: FontWeight.w400,
          fontFeatures: AppTheme.tabular,
        ),
      );

      final totalW = name.width + 10.0 + description.width + 10.0 + price.width;
      final startX = centerX - totalW / 2.0;

      name.paint(canvas, Offset(startX, y));
      description.paint(
        canvas,
        Offset(
          startX + name.width + 10.0,
          y + (name.height - description.height) / 2.0,
        ),
      );
      price.paint(
        canvas,
        Offset(
          startX + name.width + 10.0 + description.width + 10.0,
          y + (name.height - price.height) / 2.0,
        ),
      );
    }

    for (final aisle in controller.aisles) {
      if (aisle.isVertical) continue;
      final tp = cache.getOrLayoutText(
        cacheKey: 'aisle_cross',
        text: 'Lối đi ngang',
        styleBuilder: () => const TextStyle(
          color: CinemaColors.textDisabled,
          fontSize: 11.5,
          letterSpacing: 0.3,
          fontWeight: FontWeight.w500,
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

  void _drawRowBadges(Canvas canvas, CinemaGraphicsCache cache) {
    final badges = cache.getOrComputeRowBadges(controller.seats);
    for (final badge in badges) {
      canvas.drawRRect(badge.leftRRect, cache.rowBadgeFillPaint);
      canvas.drawRRect(badge.leftRRect, cache.rowBadgeBorderPaint);
      canvas.drawRRect(badge.rightRRect, cache.rowBadgeFillPaint);
      canvas.drawRRect(badge.rightRRect, cache.rowBadgeBorderPaint);

      final tp = cache.getOrLayoutText(
        cacheKey: 'row_${badge.rowName}',
        text: badge.rowName,
        styleBuilder: () => const TextStyle(
          color: CinemaColors.textSecondary,
          fontSize: 13.0,
          fontWeight: FontWeight.w700,
        ),
      );
      tp.paint(
        canvas,
        Offset(46.0 - tp.width / 2.0, badge.centerY - tp.height / 2.0),
      );
      tp.paint(
        canvas,
        Offset(1234.0 - tp.width / 2.0, badge.centerY - tp.height / 2.0),
      );
    }
  }

  void _drawAllSeats(Canvas canvas, CinemaGraphicsCache cache) {
    final filter = controller.filterState;
    final hasFilter = filter.hasActiveFilter;
    final hideNonMatching = controller.hideFilteredOutSeats;
    final highlightedId = controller.highlightedSeatId;
    final focusedId = controller.focusedSeat?.id;
    final showDetailedLabels = controller.scale >= 0.46;

    final visible = controller
        .screenRectToWorldRect(Offset.zero & controller.viewportSize)
        .inflate(20);

    for (final seat in controller.seats) {
      if (!visible.overlaps(seat.worldRect)) continue;
      final matchesFilter = !hasFilter || filter.matches(seat);
      final keepVisibleAsJustSelected =
          seat.isSelected && seat.id == focusedId;
      if (!matchesFilter &&
          hideNonMatching &&
          seat.id != highlightedId &&
          !keepVisibleAsJustSelected) {
        continue;
      }

      final double alphaMultiplier = matchesFilter ||
              seat.id == highlightedId ||
              keepVisibleAsJustSelected
          ? 1.0
          : (seat.isSelected ? 0.45 : 0.16);

      if (seat.id == highlightedId) {
        canvas.drawRRect(seat.spotlightRRect, cache.spotlightOuterPaint);
        canvas.drawRRect(seat.spotlightRRect, cache.spotlightRingPaint);
      } else if (seat.id == focusedId && seat.status != SeatStatus.selected) {
        canvas.drawRRect(seat.focusRingRRect, cache.focusedRingPaint);
      }

      final animate = seat.id == feedbackSeatId && feedback.value < 1;
      if (animate) {
        final center = seat.worldRect.center;
        final t = feedback.value;
        final bounce = t < 0.36
            ? 0.90 + 0.22 * Curves.easeOut.transform(t / 0.36)
            : 1.12 - 0.12 * Curves.easeOutCubic.transform((t - 0.36) / 0.64);
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.scale(bounce);
        canvas.translate(-center.dx, -center.dy);
      }

      _drawSingleSeatItem(
        canvas: canvas,
        cache: cache,
        seat: seat,
        alphaMultiplier: alphaMultiplier,
        showDetailedLabels: showDetailedLabels ||
            seat.id == highlightedId ||
            seat.id == focusedId,
      );

      if (animate) canvas.restore();
    }
  }

  static final _SeatVisual _visSelected = _SeatVisual(
    cushion: CinemaColors.accent,
    back: Color.lerp(CinemaColors.accent, Colors.black, 0.18)!,
    arm: Color.lerp(CinemaColors.accent, Colors.black, 0.18)!
        .withValues(alpha: 0.90),
    border: CinemaColors.accent,
    label: CinemaColors.onAccent,
    drawBorder: false,
  );

  static const _SeatVisual _visBooked = _SeatVisual(
    cushion: Color(0xFFE4E8F0),
    back: Color(0xFFCBD3E1),
    arm: Color(0xFFE4E8F0),
    border: Color(0xFFD8DEE9),
    label: Color(0xFF94A0B4),
    drawBorder: false,
  );

  static final _SeatVisual _visLocked = _SeatVisual(
    cushion: CinemaColors.lockedTone.bg,
    back: CinemaColors.lockedTone.border,
    arm: CinemaColors.lockedTone.border.withValues(alpha: 0.78),
    border: CinemaColors.lockedTone.border,
    label: CinemaColors.lockedTone.text,
    drawBorder: true,
  );

  static final _SeatVisual _visStandard = _SeatVisual(
    cushion: CinemaColors.standardTone.bg,
    back: CinemaColors.standardTone.accent,
    arm: CinemaColors.standardTone.accent.withValues(alpha: 0.74),
    border: CinemaColors.standardTone.border.withValues(alpha: 0.78),
    label: CinemaColors.standardTone.text,
    drawBorder: true,
  );

  static final _SeatVisual _visVip = _SeatVisual(
    cushion: CinemaColors.vipTone.bg,
    back: CinemaColors.vipTone.accent,
    arm: CinemaColors.vipTone.accent.withValues(alpha: 0.74),
    border: CinemaColors.vipTone.border.withValues(alpha: 0.78),
    label: CinemaColors.vipTone.text,
    drawBorder: true,
  );

  static final _SeatVisual _visCouple = _SeatVisual(
    cushion: CinemaColors.coupleTone.bg,
    back: CinemaColors.coupleTone.accent,
    arm: CinemaColors.coupleTone.accent.withValues(alpha: 0.74),
    border: CinemaColors.coupleTone.border.withValues(alpha: 0.78),
    label: CinemaColors.coupleTone.text,
    drawBorder: true,
  );

  _SeatVisual _visualFor(CinemaSeat seat) {
    switch (seat.status) {
      case SeatStatus.selected:
        return _visSelected;
      case SeatStatus.booked:
        return _visBooked;
      case SeatStatus.locked:
        return _visLocked;
      case SeatStatus.available:
        return switch (seat.type) {
          SeatType.standard => _visStandard,
          SeatType.vip => _visVip,
          SeatType.couple => _visCouple,
        };
    }
  }

  static Color _fade(Color c, double k) =>
      k >= 0.99 ? c : c.withValues(alpha: c.a * k);

  void _drawSingleSeatItem({
    required Canvas canvas,
    required CinemaGraphicsCache cache,
    required CinemaSeat seat,
    required double alphaMultiplier,
    required bool showDetailedLabels,
  }) {
    final rect = seat.worldRect;
    final v = _visualFor(seat);
    final cushion = _fade(v.cushion, alphaMultiplier);
    final back = _fade(v.back, alphaMultiplier);
    final arm = _fade(v.arm, alphaMultiplier);
    final border = _fade(v.border, alphaMultiplier);
    final label = _fade(v.label, alphaMultiplier);

    if (seat.status == SeatStatus.selected && alphaMultiplier > 0.5) {
      canvas.drawRRect(seat.focusRingRRect, cache.selectionHaloPaint);
      canvas.drawRRect(seat.focusRingRRect, cache.selectionRingPaint);
    }

    cache.seatFillPaint.color = cushion;
    cache.seatBackPaint.color = back;
    cache.seatArmPaint.color = arm;

    canvas.drawRRect(seat.leftArmrestRRect, cache.seatArmPaint);
    canvas.drawRRect(seat.rightArmrestRRect, cache.seatArmPaint);

    canvas.drawRRect(seat.cushionRRect, cache.seatFillPaint);
    if (v.drawBorder) {
      cache.seatBorderPaint.color = border;
      canvas.drawRRect(seat.cushionRRect, cache.seatBorderPaint);
    }

    if (seat.type == SeatType.couple && seat.status == SeatStatus.available) {
      cache.symbolPaint
        ..color = border.withValues(alpha: border.a * 0.38)
        ..strokeWidth = 1.0;
      canvas.drawLine(
        Offset(rect.center.dx, rect.top + 4.5),
        Offset(rect.center.dx, rect.top + 9.5),
        cache.symbolPaint,
      );
      canvas.drawLine(
        Offset(rect.center.dx, rect.bottom - 14.5),
        Offset(rect.center.dx, rect.bottom - 9.8),
        cache.symbolPaint,
      );
    }

    if (seat.type == SeatType.couple &&
        seat.leftTwinHeadrestRRect != null &&
        seat.rightTwinHeadrestRRect != null) {
      canvas.drawRRect(seat.leftTwinHeadrestRRect!, cache.seatBackPaint);
      canvas.drawRRect(seat.rightTwinHeadrestRRect!, cache.seatBackPaint);
    } else {
      canvas.drawRRect(seat.headrestRRect, cache.seatBackPaint);
    }

    _drawSeatOverlaySymbolAndLabel(
      canvas: canvas,
      cache: cache,
      seat: seat,
      rect: rect,
      labelColor: label,
      alphaMultiplier: alphaMultiplier,
      showDetailedLabels: showDetailedLabels,
    );
  }

  void _drawSeatOverlaySymbolAndLabel({
    required Canvas canvas,
    required CinemaGraphicsCache cache,
    required CinemaSeat seat,
    required Rect rect,
    required Color labelColor,
    required double alphaMultiplier,
    required bool showDetailedLabels,
  }) {
    final cx = rect.center.dx;
    final cushionCenterY = rect.top + (rect.height - 9.0) / 2.0 + 1.0;
    final alphaKey = (alphaMultiplier * 100).round();

    if (seat.status == SeatStatus.selected) {
      cache.symbolPaint
        ..color = labelColor
        ..strokeWidth = 2.3;
      final cy = rect.top + 9.4;
      cache.reusableSymbolPath
        ..reset()
        ..moveTo(cx - 4.5, cy)
        ..lineTo(cx - 1.2, cy + 3.3)
        ..lineTo(cx + 4.9, cy - 2.8);
      canvas.drawPath(cache.reusableSymbolPath, cache.symbolPaint);

      final tp = cache.getOrLayoutText(
        cacheKey: 'sel_${seat.id}_$alphaKey',
        text: seat.label,
        styleBuilder: () => TextStyle(
          color: labelColor,
          fontSize: 13.2,
          fontWeight: FontWeight.w800,
          fontFeatures: AppTheme.tabular,
        ),
      );
      tp.paint(
        canvas,
        Offset(cx - tp.width / 2.0, rect.bottom - tp.height - 11.2),
      );
      return;
    }

    if (seat.status == SeatStatus.booked) {
      cache.symbolPaint
        ..color = labelColor
        ..strokeWidth = 1.6;
      final cy = showDetailedLabels ? rect.top + 10.8 : cushionCenterY;
      final r = showDetailedLabels ? 2.9 : 3.6;
      canvas.drawLine(
          Offset(cx - r, cy - r), Offset(cx + r, cy + r), cache.symbolPaint);
      canvas.drawLine(
          Offset(cx + r, cy - r), Offset(cx - r, cy + r), cache.symbolPaint);

      if (showDetailedLabels) {
        final tp = cache.getOrLayoutText(
          cacheKey: 'bk_${seat.id}_$alphaKey',
          text: seat.label,
          styleBuilder: () => TextStyle(
            color: labelColor,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            fontFeatures: AppTheme.tabular,
          ),
        );
        tp.paint(
          canvas,
          Offset(cx - tp.width / 2.0, rect.bottom - tp.height - 10.5),
        );
      }
      return;
    }

    if (seat.status == SeatStatus.locked) {
      cache.symbolPaint
        ..color = labelColor
        ..strokeWidth = 2.0;
      cache.symbolDotPaint.color = labelColor;
      final cy = showDetailedLabels ? rect.top + 10.8 : cushionCenterY;
      canvas.drawLine(
          Offset(cx, cy - 4.2), Offset(cx, cy + 0.5), cache.symbolPaint);
      canvas.drawCircle(Offset(cx, cy + 3.9), 1.2, cache.symbolDotPaint);

      if (showDetailedLabels) {
        final tp = cache.getOrLayoutText(
          cacheKey: 'lk_${seat.id}_$alphaKey',
          text: seat.label,
          styleBuilder: () => TextStyle(
            color: labelColor,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            fontFeatures: AppTheme.tabular,
          ),
        );
        tp.paint(
          canvas,
          Offset(cx - tp.width / 2.0, rect.bottom - tp.height - 10.5),
        );
      }
      return;
    }

    final displayLabel =
        showDetailedLabels ? seat.label : seat.column.toString();
    final cachePrefix = showDetailedLabels ? 'av_full' : 'av_col';
    final tp = cache.getOrLayoutText(
      cacheKey: '${cachePrefix}_${seat.id}_$alphaKey',
      text: displayLabel,
      styleBuilder: () => TextStyle(
        color: labelColor,
        fontSize: showDetailedLabels ? 13.8 : 14.2,
        fontWeight: FontWeight.w700,
        fontFeatures: AppTheme.tabular,
      ),
    );
    tp.paint(
      canvas,
      Offset(cx - tp.width / 2.0, cushionCenterY - tp.height / 2.0),
    );
  }

  void _drawExitMarkers(Canvas canvas, CinemaGraphicsCache cache) {
    canvas.drawRRect(
        CinemaGraphicsCache.leftExitBadge, cache.exitBadgeFillPaint);
    canvas.drawRRect(
        CinemaGraphicsCache.leftExitBadge, cache.exitBadgeBorderPaint);
    canvas.drawRRect(
        CinemaGraphicsCache.rightExitBadge, cache.exitBadgeFillPaint);
    canvas.drawRRect(
        CinemaGraphicsCache.rightExitBadge, cache.exitBadgeBorderPaint);

    const exits = [
      (Offset(76, 450), 'exit_l', '← EXIT'),
      (Offset(1204, 450), 'exit_r', 'EXIT →'),
    ];
    for (final item in exits) {
      final tp = cache.getOrLayoutText(
        cacheKey: item.$2,
        text: item.$3,
        styleBuilder: () => TextStyle(
          color: CinemaColors.exitTone.text,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      );
      tp.paint(
        canvas,
        Offset(item.$1.dx - tp.width / 2.0, item.$1.dy - tp.height / 2.0),
      );
    }

    final entrance = cache.getOrLayoutText(
      cacheKey: 'entrance',
      text: 'Lối vào chính',
      styleBuilder: () => const TextStyle(
        color: CinemaColors.textDisabled,
        fontSize: 12.0,
        fontWeight: FontWeight.w600,
      ),
    );
    entrance.paint(
      canvas,
      Offset(
        MockCinemaData.worldWidth / 2.0 - entrance.width / 2.0,
        MockCinemaData.worldHeight - 22 - entrance.height / 2.0,
      ),
    );
  }

  void _drawMinimapOverlayIfZoomed(
    Canvas canvas,
    Size viewportSize,
    CinemaGraphicsCache cache,
  ) {
    final fitScale = controller.computeDefaultTransform(viewportSize).$1;
    if (controller.scale <= fitScale * 1.28 ||
        viewportSize.width < 260 ||
        viewportSize.height < 180) {
      return;
    }

    cache.ensureMinimapGeometry(viewportSize);
    final boxRRect = cache._cachedMinimapBoxRRect;
    final boxRect = boxRRect.outerRect;

    canvas.drawRRect(boxRRect, cache.minimapBgPaint);
    canvas.drawRRect(boxRRect, cache.minimapBorderPaint);
    canvas.drawPath(cache.minimapScreenPath, cache.minimapViewportPaint);
    canvas.drawPath(cache.minimapBlocksPath, cache.minimapBlockPaint);

    const pad = 6.5;
    final innerW = boxRect.width - pad * 2;
    final innerH = boxRect.height - pad * 2;
    final sx = innerW / MockCinemaData.worldWidth;
    final sy = innerH / MockCinemaData.worldHeight;
    final originX = boxRect.left + pad;
    final originY = boxRect.top + pad;

    for (final seat in controller.selectedSeats) {
      final c = seat.worldRect.center;
      canvas.drawCircle(
        Offset(originX + c.dx * sx, originY + c.dy * sy),
        2.1,
        cache.minimapSelectedPaint,
      );
    }

    final worldVisible =
        controller.screenRectToWorldRect(Offset.zero & viewportSize);
    final clampedLeft = worldVisible.left.clamp(0.0, MockCinemaData.worldWidth);
    final clampedTop = worldVisible.top.clamp(0.0, MockCinemaData.worldHeight);
    final clampedRight =
        worldVisible.right.clamp(0.0, MockCinemaData.worldWidth);
    final clampedBottom =
        worldVisible.bottom.clamp(0.0, MockCinemaData.worldHeight);

    cache.reusableSymbolPath
      ..reset()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            originX + clampedLeft * sx,
            originY + clampedTop * sy,
            originX + math.max(clampedLeft + 40, clampedRight) * sx,
            originY + math.max(clampedTop + 40, clampedBottom) * sy,
          ),
          const Radius.circular(2.5),
        ),
      );
    canvas.drawPath(cache.reusableSymbolPath, cache.minimapViewportFillPaint);
    canvas.drawPath(cache.reusableSymbolPath, cache.minimapViewportPaint);
  }

  @override
  bool shouldRepaint(covariant CinemaCanvasPainter oldDelegate) {
    return oldDelegate.controller != controller ||
        oldDelegate.feedback != feedback ||
        oldDelegate.feedbackSeatId != feedbackSeatId;
  }
}
