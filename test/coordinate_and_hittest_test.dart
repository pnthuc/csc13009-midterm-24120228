import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';

import 'package:cinema_spatial_map/controllers/cinema_map_controller.dart';
import 'package:cinema_spatial_map/models/seat_model.dart';

void main() {
  group('CinemaMapController - Kiểm thử toàn diện các hàm xử lý cốt lõi', () {
    late CinemaMapController controller;

    setUp(() {
      controller = CinemaMapController();
      controller.updateViewportSize(const Size(412, 780));
    });

    test('1. Quy mô 184 ghế, đủ phân khu/trạng thái và không có 2 ghế nào chồng lấn hình học', () {
      final seats = controller.seats;
      expect(seats.length, 184);

      final stdCount =
          seats.where((s) => s.type == SeatType.standard).length;
      final vipCount = seats.where((s) => s.type == SeatType.vip).length;
      final coupleCount =
          seats.where((s) => s.type == SeatType.couple).length;
      expect(stdCount, 72);
      expect(vipCount, 90);
      expect(coupleCount, 22);

      // Kiểm tra không có bất kỳ 2 ghế nào giao cắt / chồng lấn nhau trên Canvas
      for (int i = 0; i < seats.length; i++) {
        for (int j = i + 1; j < seats.length; j++) {
          expect(
            seats[i].worldRect.overlaps(seats[j].worldRect),
            isFalse,
            reason:
                'Ghế ${seats[i].id} và ${seats[j].id} không được chồng lấn tọa độ',
          );
        }
      }
    });

    test('2. Phép biến đổi worldToScreen/screenToWorld và Rect là nghịch đảo chính xác', () {
      const focalScreen = Offset(210.0, 350.0);
      controller.onScaleStart(focalScreen);
      controller.onScaleUpdate(
        focalPointScreen: const Offset(245.0, 310.0),
        scaleFactor: 1.65,
      );

      const sampleWorld = Offset(785.5, 612.25);
      final mappedScreen = controller.worldToScreen(sampleWorld);
      final recoveredWorld = controller.screenToWorld(mappedScreen);

      expect(recoveredWorld.dx, closeTo(sampleWorld.dx, 1e-6));
      expect(recoveredWorld.dy, closeTo(sampleWorld.dy, 1e-6));

      const sampleRect = Rect.fromLTWH(250.0, 300.0, 50.0, 46.0);
      final screenRect = controller.worldRectToScreenRect(sampleRect);
      final recoveredRect = controller.screenRectToWorldRect(screenRect);
      expect(recoveredRect.left, closeTo(sampleRect.left, 1e-6));
      expect(recoveredRect.top, closeTo(sampleRect.top, 1e-6));
      expect(recoveredRect.width, closeTo(sampleRect.width, 1e-6));
      expect(recoveredRect.height, closeTo(sampleRect.height, 1e-6));
    });

    test('3. Pinch-to-Zoom neo đúng tâm hai ngón tay và giới hạn trong [minScale, maxScale]', () {
      const focalCenter = Offset(206.0, 390.0);
      final worldBeforeZoom = controller.screenToWorld(focalCenter);

      controller.onScaleStart(focalCenter);
      controller.onScaleUpdate(
        focalPointScreen: focalCenter,
        scaleFactor: 2.2,
      );

      final worldAfterZoom = controller.screenToWorld(focalCenter);
      expect(worldAfterZoom.dx, closeTo(worldBeforeZoom.dx, 1e-4));
      expect(worldAfterZoom.dy, closeTo(worldBeforeZoom.dy, 1e-4));

      // Kiểm tra vượt ngưỡng maxScale và minScale
      controller.onScaleUpdate(
        focalPointScreen: focalCenter,
        scaleFactor: 100.0,
      );
      expect(controller.scale, equals(CinemaMapController.maxScale));

      controller.onScaleUpdate(
        focalPointScreen: focalCenter,
        scaleFactor: 0.001,
      );
      expect(controller.scale, equals(CinemaMapController.minScale));
    });

    test('4. Pan có giới hạn biên và phản hồi tức thì khi kéo ngược lại từ biên (Zero Dead-Zone)', () {
      controller.onScaleStart(const Offset(200, 200));
      // Kéo cực mạnh sang phải dưới để chạm giới hạn biên
      controller.onScaleUpdate(
        focalPointScreen: const Offset(50000, 50000),
        scaleFactor: 1.0,
      );
      final clampedAtBorder = controller.panOffset;

      // Kéo ngược lại 15px về bên trái trên mà không nhấc ngón tay
      controller.onScaleUpdate(
        focalPointScreen: const Offset(49985, 49985),
        scaleFactor: 1.0,
      );
      expect(controller.panOffset.dx, lessThan(clampedAtBorder.dx));
      expect(controller.panOffset.dy, lessThan(clampedAtBorder.dy));
    });

    test('5. Hit-testing chính xác tại tâm, sát biên cạnh và loại trừ góc ngoài đường bo RRect sau Pan/Zoom', () {
      final targetSeat = controller.getSeatById('E11')!;
      expect(targetSeat.status, SeatStatus.available);

      // Thực hiện Pan và Zoom
      controller.onScaleStart(const Offset(200, 300));
      controller.onScaleUpdate(
        focalPointScreen: const Offset(160, 260),
        scaleFactor: 1.85,
      );

      // 5a. Chạm tại tâm ghế E11 sau khi Pan/Zoom
      final centerScreen =
          controller.worldToScreen(targetSeat.worldRect.center);
      final hitCenter = controller.hitTestAtScreenPoint(centerScreen);
      expect(hitCenter?.id, equals('E11'));

      // 5b. Chạm sát mép biên dưới của ghế (cách mép 1px trong hệ World)
      final nearBottomEdgeWorld = Offset(
        targetSeat.worldRect.center.dx,
        targetSeat.worldRect.bottom - 1.0,
      );
      final hitNearEdge = controller.hitTestAtScreenPoint(
        controller.worldToScreen(nearBottomEdgeWorld),
      );
      expect(hitNearEdge?.id, equals('E11'));

      // 5c. Điểm nằm ở góc vuông (topLeft + 0.3px) nằm trong Rect nhưng nằm ngoài góc bo tròn 10px của RRect
      final outsideRoundedCornerWorld =
          targetSeat.worldRect.topLeft + const Offset(0.3, 0.3);
      expect(targetSeat.worldRect.contains(outsideRoundedCornerWorld), isTrue);
      expect(targetSeat.worldRRect.contains(outsideRoundedCornerWorld), isFalse);
      final hitCorner = controller.hitTestAtScreenPoint(
        controller.worldToScreen(outsideRoundedCornerWorld),
      );
      expect(hitCorner, isNull);
    });

    test('6. Ghế Booked/Locked không bị chọn nhầm và ghế bị Ẩn bởi bộ lọc không nhận hit-test', () {
      final bookedSeat = controller.getSeatById('A07')!;
      final lockedSeat = controller.getSeatById('A01')!;
      expect(bookedSeat.status, SeatStatus.booked);
      expect(lockedSeat.status, SeatStatus.locked);

      controller.handleCanvasTap(
          controller.worldToScreen(bookedSeat.worldRect.center));
      expect(bookedSeat.status, SeatStatus.booked);
      expect(controller.focusedSeat?.id, 'A07');
      expect(controller.selectedSeats, isEmpty);

      controller.handleCanvasTap(
          controller.worldToScreen(lockedSeat.worldRect.center));
      expect(lockedSeat.status, SeatStatus.locked);
      expect(controller.focusedSeat?.id, 'A01');
      expect(controller.selectedSeats, isEmpty);

      // Khi lọc Khu B (VIP) và bật chế độ "Ẩn ghế không khớp", ghế A05 (Khu A) bị ẩn nên không bắt hit-test
      controller.setZoneFilter(CinemaZone.centerVip);
      controller.toggleHideFilteredOutSeats();
      expect(controller.hideFilteredOutSeats, isTrue);

      final hiddenSeatA05 = controller.getSeatById('A05')!;
      final hitHidden = controller.hitTestAtScreenPoint(
        controller.worldToScreen(hiddenSeatA05.worldRect.center),
      );
      expect(hitHidden, isNull);
    });

    test('Chạm mục trong vé làm sáng ghế, giữ góc nhìn và bộ lọc', () {
      final seat = controller.getSeatById('A05')!;
      controller.toggleSeatSelectionById(seat.id);
      controller.setSearchQuery('J');
      controller.toggleHideFilteredOutSeats();
      expect(controller.hitTestAtWorldPoint(seat.worldRect.center), isNull);
      final before = (controller.scale, controller.panOffset);
      controller.highlightSeat(seat);
      expect((controller.scale, controller.panOffset), before);
      expect(controller.hideFilteredOutSeats, isTrue);
      expect(controller.hitTestAtWorldPoint(seat.worldRect.center), same(seat));
      expect(controller.highlightedSeatId, seat.id);
      expect(controller.filterState.searchQuery, 'J');
      expect(controller.selectedSeats, contains(seat));
    });

    test('7. Đồng bộ 2 chiều, chống trùng lặp, Reset View và giữ trạng thái khi xoay màn hình', () {
      controller.toggleSeatSelectionById('A05');
      controller.toggleSeatSelectionById('F09');
      controller.setZoneFilter(CinemaZone.centerVip);

      expect(controller.selectedSeats.length, 2);
      expect(
        controller.totalSelectedPrice,
        equals(90000 + 125000),
      );

      // Reset View chỉ đặt lại góc nhìn, không xóa bộ lọc hay danh sách ghế đang chọn
      controller.zoomByFactor(1.7);
      controller.resetViewToDefault();
      expect(controller.selectedSeats.length, 2);
      expect(controller.filterState.selectedZone, CinemaZone.centerVip);

      // Xoay màn hình từ Dọc (412x780) sang Ngang (780x412)
      final centerWorldBeforeRotate =
          controller.screenToWorld(const Offset(412 / 2, 780 / 2));
      controller.updateViewportSize(const Size(780, 412));
      final centerWorldAfterRotate =
          controller.screenToWorld(const Offset(780 / 2, 412 / 2));

      expect(
          centerWorldAfterRotate.dx, closeTo(centerWorldBeforeRotate.dx, 1e-4));
      expect(controller.selectedSeats.length, 2);

      // Xóa ghế A05 từ Bottom Sheet -> trạng thái trên Canvas trở về đúng initialStatus (available)
      controller.removeSelectedSeatById('A05');
      expect(controller.getSeatById('A05')!.status, SeatStatus.available);
      expect(controller.selectedSeats.length, 1);
      expect(controller.selectedSeats.first.id, 'F09');
    });

    test('8. Lọc Còn trống kèm ẩn ghế khác vẫn giữ ghế vừa chạm chọn nhận tương tác để bỏ chọn', () {
      controller.setStatusFilter(SeatStatus.available);
      controller.toggleHideFilteredOutSeats();
      final seat = controller.getSeatById('E06')!;
      final screenPos = controller.worldToScreen(seat.worldRect.center);

      // Chạm chọn E06 khi đang lọc Còn trống -> E06 không bị biến mất dưới ngón tay
      controller.handleCanvasTap(screenPos);
      expect(seat.isSelected, isTrue);
      expect(controller.hitTestAtScreenPoint(screenPos), same(seat));

      // Chạm lần 2 vào đúng vị trí đó bỏ chọn E06 thành công
      controller.handleCanvasTap(screenPos);
      expect(seat.status, SeatStatus.available);
      expect(controller.selectedSeats, isEmpty);
    });
  });
}
