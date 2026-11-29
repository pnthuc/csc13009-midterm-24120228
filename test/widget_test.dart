import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_spatial_map/main.dart';
import 'package:cinema_spatial_map/models/seat_model.dart';
import 'package:cinema_spatial_map/painters/cinema_canvas_painter.dart';

import 'test_fonts.dart';

void main() {
  setUpAll(loadTestFonts);
  testWidgets(
      'CinemaSpatialMapApp renders single Canvas, Legend, Filter & Bottom Sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CinemaSpatialMapApp());
    await tester.pumpAndSettle();

    // Tiêu đề rạp phim và tổng số 184 ghế
    expect(find.text('Rạp VGC'), findsOneWidget);
    expect(find.byTooltip('Sức chứa phòng chiếu: 184 ghế'), findsOneWidget);

    // Nút xem toàn bộ phòng (reset view), số ghế trống và bottom sheet
    expect(find.byTooltip('Xem toàn bộ phòng chiếu'), findsOneWidget);
    expect(find.text('Còn 132 ghế'), findsOneWidget);
    expect(find.byKey(const ValueKey('sheet-toggle')), findsOneWidget);

    // Canvas CustomPaint được vẽ trên màn hình
    expect(
        find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is CinemaCanvasPainter),
        findsOneWidget);
    await tester.tap(find.text('Ký hiệu ghế'));
    await tester.pumpAndSettle();
    expect(find.text('Bảo trì'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tìm mã ghế'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'A05');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Đóng tìm ghế'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.byTooltip('Tìm mã ghế'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty);
  });
  testWidgets('Bảng vé hiển thị mỗi ghế một lần, chạm để làm sáng và xóa',
      (tester) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CinemaSpatialMapApp());
    await tester.pumpAndSettle();
    final canvas = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is CinemaCanvasPainter);
    final c =
        (tester.widget<CustomPaint>(canvas).painter as CinemaCanvasPainter)
            .controller;
    for (final id in ['A05', 'F09']) {
      await tester.tapAt(tester.getTopLeft(canvas) +
          c.worldToScreen(c.getSeatById(id)!.worldRect.center));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('sheet-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('A05'), findsOneWidget);
    final view = (c.scale, c.panOffset);
    await tester.tap(find.text('A05'));
    await tester.pumpAndSettle();
    expect(c.highlightedSeatId, 'A05');
    expect((c.scale, c.panOffset), view);
    c.zoomByFactor(5);
    c.onScaleStart(Offset.zero);
    c.onScaleUpdate(focalPointScreen: const Offset(2000, 2000), scaleFactor: 1);
    await tester.pumpAndSettle();
    final seat = c.getSeatById('F09')!;
    final viewport = Offset.zero & c.viewportSize;
    final zoom = c.scale;
    expect(viewport.overlaps(c.worldRectToScreenRect(seat.worldRect)), isFalse);
    await tester.tap(find.text('F09'));
    await tester.pumpAndSettle();
    expect(c.highlightedSeatId, seat.id);
    expect(c.scale, zoom);
    expect(viewport.contains(c.worldToScreen(seat.worldRect.center)), isTrue);
    await tester.tap(find.byTooltip('Xóa ghế A05'));
    await tester.pumpAndSettle();
    expect(find.text('A05'), findsNothing);
    expect(c.selectedSeats.single.id, 'F09');
    expect(c.totalSelectedPrice, 125000);
  });
  testWidgets('Màn hình rộng 320 vẫn đọc được suất chiếu và mở được chú thích',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CinemaSpatialMapApp());
    await tester.pumpAndSettle();
    expect(find.text('Suất 19:30'), findsOneWidget);
    expect(find.text('Còn 132 ghế'), findsOneWidget);
    await tester.tap(find.byTooltip('Ký hiệu ghế'));
    await tester.pumpAndSettle();
    expect(find.text('Bảo trì'), findsOneWidget);
  });
  testWidgets('Đặt các ghế đã chọn ở thanh vé thu gọn', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CinemaSpatialMapApp());
    await tester.pumpAndSettle();
    final map = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is CinemaCanvasPainter);
    final c = (tester.widget<CustomPaint>(map).painter! as CinemaCanvasPainter)
        .controller;
    final bookedBefore = c.statusCounts[SeatStatus.booked]!;
    for (final id in ['E06', 'F09', 'F10']) {
      await tester.tapAt(tester.getTopLeft(map) +
          c.worldToScreen(c.getSeatById(id)!.worldRect.center));
      await tester.pumpAndSettle();
    }
    expect(find.text('E06, F09, F10'), findsNothing);
    await tester.tap(find.text('Đặt 3 ghế'));
    await tester.pumpAndSettle();
    expect(find.text('Đã đặt ghế E06, F09, F10'), findsOneWidget);
    expect(c.selectedSeats, isEmpty);
    expect(c.totalSelectedPrice, 0);
    expect(c.statusCounts[SeatStatus.booked], bookedBefore + 3);
    for (final id in ['E06', 'F09', 'F10']) {
      expect(c.getSeatById(id)!.status, SeatStatus.booked);
      expect(c.toggleSeatSelectionById(id), isFalse);
    }
    expect(c.bookSelectedSeats(), isEmpty);
  });
  for (final reducedMotion in [false, true]) {
    testWidgets(
        'Chuyển động chọn ghế và mở vé, giảm chuyển động: $reducedMotion',
        (tester) async {
      tester.view.physicalSize = const Size(390, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reducedMotion);
      addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpWidget(const CinemaSpatialMapApp());
      await tester.pumpAndSettle();
      final map = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is CinemaCanvasPainter);
      final painter =
          tester.widget<CustomPaint>(map).painter! as CinemaCanvasPainter;
      final controller = painter.controller;
      final seat = controller.getSeatById('F09')!;
      await tester.tapAt(tester.getTopLeft(map) +
          controller.worldToScreen(seat.worldRect.center));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(painter.feedback.value,
          reducedMotion ? equals(1.0) : inExclusiveRange(0.0, 1.0));
      expect(controller.selectedSeats.single.id, seat.id);
      final toggle = find.byKey(const ValueKey('sheet-toggle'));
      final closed = tester.getTopLeft(toggle).dy;
      await tester.tap(toggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final opening = tester.getTopLeft(toggle).dy;
      await tester.pumpAndSettle();
      final open = tester.getTopLeft(toggle).dy;
      expect(open, lessThan(closed));
      expect(opening,
          reducedMotion ? equals(open) : inExclusiveRange(open, closed));
    });
  }
  for (final size in [const Size(412, 860), const Size(860, 412)]) {
    testWidgets('Sơ đồ vừa khung và cả hai mép thanh vé nhận tương tác ở $size',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const CinemaSpatialMapApp());
      await tester.pumpAndSettle();
      final map = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is CinemaCanvasPainter);
      final c =
          (tester.widget<CustomPaint>(map).painter! as CinemaCanvasPainter)
              .controller;
      final viewport = Offset.zero & tester.getSize(map);
      final overview = c.computeDefaultTransform();
      expect((c.scale, c.panOffset), overview);
      for (final id in ['A05', 'F09', 'J03']) {
        final world = c.getSeatById(id)!.worldRect;
        final screen = c.worldRectToScreenRect(world);
        expect(screen.width / screen.height,
            closeTo(world.width / world.height, 1e-9));
      }
      await tester.tap(find.byTooltip('Phóng to'));
      await tester.pumpAndSettle();
      expect(c.scale, greaterThan(overview.$1));
      await tester.tap(find.byTooltip('Xem toàn bộ phòng chiếu'));
      await tester.pumpAndSettle();
      expect(c.scale, closeTo(overview.$1, 1e-8));
      expect((c.panOffset - overview.$2).distance, lessThan(1e-6));
      final fittedZones = c.zoneBoundaries
          .map((z) => c.worldRectToScreenRect(z.worldRect))
          .reduce((a, b) => a.expandToInclude(b));
      expect(viewport.contains(fittedZones.topLeft), isTrue);
      expect(viewport.contains(fittedZones.bottomRight), isTrue);
      final seat = c.getSeatById('A05')!;
      final worldEdge = seat.worldRect.centerRight - const Offset(1, 0);
      final point = tester.getTopLeft(map) + c.worldToScreen(worldEdge);
      await tester.tapAt(point);
      await tester.pumpAndSettle();
      expect(c.selectedSeats.single, same(seat));
      final toggle = find.byKey(const ValueKey('sheet-toggle'));
      var bar = tester.getRect(toggle);
      expect(bar.width, closeTo(size.width, 1));
      await tester.tapAt(Offset(bar.left + 1, bar.center.dy));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Xóa ghế A05'), findsOneWidget);
      bar = tester.getRect(toggle);
      await tester.tapAt(Offset(bar.right - 1, bar.center.dy));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Xóa ghế A05'), findsNothing);
      expect(c.selectedSeats.single, same(seat));
    });
  }
  testWidgets('Xoay ngang đưa điều khiển ra cạnh sơ đồ và giữ vé đang mở',
      (tester) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CinemaSpatialMapApp());
    await tester.pumpAndSettle();
    final map = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is CinemaCanvasPainter);
    final c = (tester.widget<CustomPaint>(map).painter! as CinemaCanvasPainter)
        .controller;
    await tester.tapAt(tester.getTopLeft(map) +
        c.worldToScreen(c.getSeatById('F09')!.worldRect.center));
    await tester.pumpAndSettle();
    await tester.tap(find.text('VIP'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sheet-toggle')));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(780, 390);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Xóa ghế F09'), findsOneWidget);
    expect(c.selectedSeats.single.id, 'F09');
    expect(c.filterState.selectedType, SeatType.vip);
    final canvas = tester.getRect(map);
    expect(canvas.width, greaterThan(390));
    expect(tester.getRect(find.byTooltip('Phóng to')).right,
        lessThanOrEqualTo(canvas.left));
    expect(tester.takeException(), isNull);
  });
  testWidgets('Tìm mã ghế khi bàn phím mở ở màn hình ngang', (tester) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CinemaSpatialMapApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tìm mã ghế'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 220);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ZZZ');
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy ghế phù hợp'), findsOneWidget);
    final canvas = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is CinemaCanvasPainter);
    expect(tester.getSize(canvas).height, greaterThan(0));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Xóa từ khóa'));
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sheet-toggle')), findsOneWidget);
  });
  for (final landscape in [false, true]) {
    testWidgets(
        'Bảng ký hiệu và bộ lọc nằm trong khung điện thoại, ngang: $landscape',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 940);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const CinemaSpatialMapApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Khung máy ảo'));
      await tester.pumpAndSettle();
      if (landscape) {
        await tester.tap(find.text('Xoay ngang'));
        await tester.pumpAndSettle();
      }
      final phone = tester.getRect(find.byType(Scaffold));
      for (final button in [
        find.text('Ký hiệu ghế'),
        find.byTooltip('Bộ lọc ghế')
      ]) {
        await tester.tap(button);
        await tester.pumpAndSettle();
        final sheet = tester.getRect(find.byType(BottomSheet));
        final barrier = tester.getRect(find.byType(ModalBarrier).last);
        expect(barrier, phone);
        expect(sheet.bottom, closeTo(phone.bottom, 1));
        expect(sheet.left, greaterThanOrEqualTo(phone.left - 1));
        expect(sheet.right, lessThanOrEqualTo(phone.right + 1));
        expect(sheet.top, greaterThanOrEqualTo(phone.top - 1));
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
      }
    });
  }

  testWidgets('Vuốt dọc lên/xuống trên thanh vé mở rộng và thu gọn mượt',
      (tester) async {
    tester.view.physicalSize = const Size(412, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CinemaSpatialMapApp());
    await tester.pumpAndSettle();

    final map = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is CinemaCanvasPainter);
    final c = (tester.widget<CustomPaint>(map).painter! as CinemaCanvasPainter)
        .controller;
    c.toggleSeatSelectionById('E06');
    await tester.pumpAndSettle();

    final toggle = find.byKey(const ValueKey('sheet-toggle'));
    await tester.fling(toggle, const Offset(0, -180), 800);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Xóa ghế E06'), findsOneWidget);

    await tester.fling(toggle, const Offset(0, 180), 800);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Xóa ghế E06'), findsNothing);
  });
}
