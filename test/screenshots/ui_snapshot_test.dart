// Bộ chụp ảnh giao diện Meta Astryx để kiểm định trực quan.
// Chạy:  flutter test test/screenshots --update-goldens
// Ảnh xuất ra: test/screenshots/out/*.png

import '../test_fonts.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_spatial_map/main.dart';
import 'package:cinema_spatial_map/painters/cinema_canvas_painter.dart';
import 'package:cinema_spatial_map/theme/app_theme.dart';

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
  AstryxPreset preset = AstryxPreset.core,
  ThemeMode mode = ThemeMode.light,
  Future<void> Function(WidgetTester)? setup,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CinemaSpatialMapApp(initialPreset: preset, initialMode: mode),
  );
  await tester.pumpAndSettle();
  if (setup != null) {
    await setup(tester);
    await tester.pumpAndSettle();
  }
  await expectLater(
    find.byType(CinemaSpatialMapApp),
    matchesGoldenFile('out/$name.png'),
  );
}

Future<void> _selectSome(WidgetTester tester) async {
  final c = _painter(tester).controller;
  for (final id in ['E06', 'E07', 'F08', 'J03']) {
    c.toggleSeatSelectionById(id);
  }
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('astryx core light selected', (t) async {
    await _shoot(
      t,
      name: 'astryx_core_light',
      size: const Size(412, 860),
      setup: _selectSome,
    );
  });

  testWidgets('astryx core dark expanded', (t) async {
    await _shoot(
      t,
      name: 'astryx_core_expanded',
      mode: ThemeMode.dark,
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

  testWidgets('astryx core dark selected', (t) async {
    await _shoot(
      t,
      name: 'astryx_core_dark',
      size: const Size(412, 860),
      mode: ThemeMode.dark,
      setup: _selectSome,
    );
  });

  testWidgets('astryx neutral dark selected', (t) async {
    await _shoot(
      t,
      name: 'astryx_neutral_dark',
      size: const Size(412, 860),
      preset: AstryxPreset.neutral,
      mode: ThemeMode.dark,
      setup: _selectSome,
    );
  });

  testWidgets('astryx matcha light selected', (t) async {
    await _shoot(
      t,
      name: 'astryx_matcha_light',
      size: const Size(412, 860),
      preset: AstryxPreset.matcha,
      mode: ThemeMode.light,
      setup: _selectSome,
    );
  });

  testWidgets('astryx landscape selected', (t) async {
    await _shoot(
      t,
      name: 'astryx_landscape',
      mode: ThemeMode.light,
      size: const Size(860, 412),
      setup: _selectSome,
    );
  });

  testWidgets('astryx desktop bezel', (t) async {
    await _shoot(
      t,
      name: 'astryx_desktop_bezel',
      mode: ThemeMode.dark,
      size: const Size(1280, 940),
      setup: (t) async {
        await t.tap(find.text('Khung máy ảo'));
        await t.pumpAndSettle();
        await _selectSome(t);
      },
    );
  });
}
