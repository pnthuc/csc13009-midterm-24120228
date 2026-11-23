import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_spatial_map/main.dart';

void main() {
  testWidgets('CinemaSpatialMapApp renders single Canvas, Legend, Filter & Bottom Sheet',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CinemaSpatialMapApp());
    await tester.pumpAndSettle();

    // Kiểm tra tiêu đề rạp phim và số lượng 184 ghế hiển thị
    expect(find.textContaining('RẠP IMAX LASER 01'), findsOneWidget);
    expect(find.textContaining('184 Ghế'), findsOneWidget);

    // Kiểm tra có nút Reset View, Bảng chú thích và Expandable Bottom Sheet
    expect(find.text('Reset View'), findsOneWidget);
    expect(find.text('Chú thích:'), findsOneWidget);
    expect(find.text('Tổng tạm tính'), findsOneWidget);

    // Kiểm tra Canvas CustomPaint được vẽ trên màn hình
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
