// Bộ chụp ảnh giao diện để kiểm định trực quan trên nhiều kích thước khung nhìn.
// Chạy:  flutter test test/screenshots --update-goldens
// Ảnh xuất ra: test/screenshots/out/*.png

import '../test_fonts.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_spatial_map/main.dart';
import 'package:cinema_spatial_map/painters/cinema_canvas_painter.dart';

CinemaCanvasPainter _painter(WidgetTester tester) {
  final paint = tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .firstWhere((w) => w.painter is CinemaCanvasPainter);
  return paint.painter! as CinemaCanvasPainter;
}

Future<void> _shoot(
  WidgetTester tester, {
  required String name,
  required Size size,
  Future<void> Function(WidgetTester)? setup,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const CinemaSpatialMapApp());
  await tester.pumpAndSettle();
  if (setup != null) {
    await setup(tester);
    await tester.pumpAndSettle();
  }
  expect(tester.takeException(), isNull);
  if (autoUpdateGoldenFiles) {
    await expectLater(
      find.byType(CinemaSpatialMapApp),
      matchesGoldenFile('out/$name.png'),
    );
  }
}

Future<void> _selectSome(WidgetTester tester) async {
  final c = _painter(tester).controller;
  for (final id in ['E06', 'J03']) {
    c.toggleSeatSelectionById(id);
  }
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('cinema overview selected', (t) async {
    await _shoot(
      t,
      name: 'cinema_overview',
      size: const Size(412, 860),
      setup: _selectSome,
    );
  });

  testWidgets('cinema expanded sheet', (t) async {
    await _shoot(
      t,
      name: 'cinema_expanded',
      size: const Size(412, 860),
      setup: (t) async {
        await _selectSome(t);
        await t.pumpAndSettle();
        final c = _painter(t).controller;
        c.handleCanvasTap(
          c.worldToScreen(c.getSeatById('F09')!.worldRect.center),
        );
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('sheet-toggle')));
      },
    );
  });

  testWidgets('cinema landscape selected', (t) async {
    await _shoot(
      t,
      name: 'cinema_landscape',
      size: const Size(860, 412),
      setup: _selectSome,
    );
  });

  testWidgets('cinema desktop bezel', (t) async {
    await _shoot(
      t,
      name: 'cinema_desktop_bezel',
      size: const Size(1280, 940),
      setup: (t) async {
        await t.tap(find.text('Khung máy ảo'));
        await t.pumpAndSettle();
        await _selectSome(t);
      },
    );
  });
}
