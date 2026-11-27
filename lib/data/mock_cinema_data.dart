import 'dart:ui';
import '../models/seat_model.dart';

/// Dữ liệu giả lập (Mock Data) cho phòng chiếu Rạp VGC (184 ghế)
/// trong hệ tọa độ World độc lập (1280.0 x 1124.0).
class MockCinemaData {
  static const double worldWidth = 1280.0;
  static const double worldHeight = 1124.0;

  /// Vùng màn hình chiếu cong ở phía trên bản đồ.
  static const Rect screenRect = Rect.fromLTWH(120, 26, 1040, 52);

  /// Kích thước chuẩn của ghế trong hệ tọa độ World.
  static const double singleSeatWidth = 50.0;
  static const double singleSeatHeight = 46.0;
  static const double coupleSeatWidth = 78.0;
  static const double coupleSeatHeight = 50.0;
  static const double seatGapX = 8.0;
  static const double rowGapY = 16.0;
  static const double aisleWidth = 46.0;

  /// Danh sách ghế đã đặt trước giả lập (Booked).
  static const Set<String> _preBookedSeats = {
    'A07', 'A08', 'B06', 'B07', 'B11', 'B12',
    'C08', 'C09', 'C10', 'D05', 'D06', 'D13', 'D14',
    'E07', 'E08', 'E09', 'E10', 'F06', 'F07', 'F08', 'F11', 'F12',
    'G08', 'G09', 'G10', 'G11', 'H05', 'H06', 'H09', 'H10',
    'I07', 'I08', 'I12', 'I13',
    'J05', 'J06', 'J07', 'K04', 'K05', 'K08',
  };

  /// Danh sách ghế bảo trì / tạm khóa giả lập (Locked).
  static const Set<String> _lockedSeats = {
    'A01', 'A18', 'C01', 'C02',
    'E01', 'E18', 'G17', 'G18',
    'I01', 'I02', 'K01', 'K11',
  };

  // Tổng bề ngang 18 ghế đơn:
  // Khối trái (4*50 + 3*8 = 224) + Lối đi (46) + Khối giữa (10*50 + 9*8 = 572) + Lối đi (46) + Khối phải (224) = 1112.0
  static const double _rowTotalWidth = 1112.0;
  static const double startX = (worldWidth - _rowTotalWidth) / 2.0; // 84.0

  /// Sinh danh sách 184 ghế (72 ghế thường + 90 ghế VIP + 22 ghế đôi).
  static List<CinemaSeat> generateSeats() {
    final seats = <CinemaSeat>[];

    const standardRows = ['A', 'B', 'C', 'D'];
    const vipRows = ['E', 'F', 'G', 'H', 'I'];
    const coupleRows = ['J', 'K'];

    // 1. Khu A - Ghế thường (Hàng A -> D)
    double currentY = 186.0;
    for (int rIdx = 0; rIdx < standardRows.length; rIdx++) {
      _buildSingleSeatRow(
        seats: seats,
        rowName: standardRows[rIdx],
        y: currentY,
        type: SeatType.standard,
        zone: CinemaZone.frontStandard,
      );
      currentY += singleSeatHeight + rowGapY;
    }

    // Lối đi ngang 1 + không gian tiêu đề Khu B
    currentY += 92.0; // Hàng E bắt đầu tại y = 526.0

    // 2. Khu B - Ghế VIP (Hàng E -> I)
    for (int rIdx = 0; rIdx < vipRows.length; rIdx++) {
      _buildSingleSeatRow(
        seats: seats,
        rowName: vipRows[rIdx],
        y: currentY,
        type: SeatType.vip,
        zone: CinemaZone.centerVip,
      );
      currentY += singleSeatHeight + rowGapY;
    }

    // Lối đi ngang 2 + không gian tiêu đề Khu C
    currentY += 92.0; // Hàng J bắt đầu tại y = 928.0

    // 3. Khu C - Ghế đôi (Hàng J -> K, mỗi hàng 11 ghế đôi)
    for (int rIdx = 0; rIdx < coupleRows.length; rIdx++) {
      _buildCoupleSeatRow(
        seats: seats,
        rowName: coupleRows[rIdx],
        y: currentY,
      );
      currentY += coupleSeatHeight + rowGapY + 2.0;
    }

    return seats;
  }

  static void _buildSingleSeatRow({
    required List<CinemaSeat> seats,
    required String rowName,
    required double y,
    required SeatType type,
    required CinemaZone zone,
  }) {
    double x = startX;
    for (int col = 1; col <= 18; col++) {
      final WingBlock wing;
      if (col <= 4) {
        wing = WingBlock.left;
      } else if (col <= 14) {
        wing = WingBlock.center;
      } else {
        wing = WingBlock.right;
      }

      final id = '$rowName${col.toString().padLeft(2, '0')}';
      final initialStatus = _resolveInitialStatus(id);
      final rect = Rect.fromLTWH(x, y, singleSeatWidth, singleSeatHeight);

      final String viewNote;
      if (zone == CinemaZone.centerVip && wing == WingBlock.center) {
        viewNote = 'Trung tâm phòng chiếu, tầm nhìn trực diện';
      } else if (zone == CinemaZone.centerVip) {
        viewNote = 'Khu trung tâm, sát lối đi dễ di chuyển';
      } else if (wing == WingBlock.center) {
        viewNote = 'Gần màn hình, góc nhìn thẳng';
      } else {
        viewNote = 'Gần màn hình, sát lối đi dọc';
      }

      seats.add(
        CinemaSeat(
          id: id,
          row: rowName,
          column: col,
          type: type,
          zone: zone,
          wing: wing,
          price: type.basePrice,
          worldRect: rect,
          viewNote: viewNote,
          initialStatus: initialStatus,
        ),
      );

      x += singleSeatWidth;
      if (col == 4 || col == 14) {
        x += aisleWidth;
      } else {
        x += seatGapX;
      }
    }
  }

  static void _buildCoupleSeatRow({
    required List<CinemaSeat> seats,
    required String rowName,
    required double y,
  }) {
    const double w = coupleSeatWidth;
    const double h = coupleSeatHeight;

    // 1. Khối trái (2 ghế đôi)
    double leftX = startX + 18.0;
    for (int col = 1; col <= 2; col++) {
      _addCoupleSeat(
        seats: seats,
        rowName: rowName,
        col: col,
        rect: Rect.fromLTWH(leftX, y, w, h),
        wing: WingBlock.left,
      );
      leftX += w + 32.0;
    }

    // 2. Khối giữa (7 ghế đôi)
    double centerX = startX + 224.0 + aisleWidth;
    const double centerGap = (572.0 - 7 * w) / 6.0;
    for (int col = 3; col <= 9; col++) {
      _addCoupleSeat(
        seats: seats,
        rowName: rowName,
        col: col,
        rect: Rect.fromLTWH(centerX, y, w, h),
        wing: WingBlock.center,
      );
      centerX += w + centerGap;
    }

    // 3. Khối phải (2 ghế đôi)
    double rightX = startX + 224.0 + aisleWidth + 572.0 + aisleWidth + 18.0;
    for (int col = 10; col <= 11; col++) {
      _addCoupleSeat(
        seats: seats,
        rowName: rowName,
        col: col,
        rect: Rect.fromLTWH(rightX, y, w, h),
        wing: WingBlock.right,
      );
      rightX += w + 32.0;
    }
  }

  static void _addCoupleSeat({
    required List<CinemaSeat> seats,
    required String rowName,
    required int col,
    required Rect rect,
    required WingBlock wing,
  }) {
    final id = '$rowName${col.toString().padLeft(2, '0')}';
    seats.add(
      CinemaSeat(
        id: id,
        row: rowName,
        column: col,
        type: SeatType.couple,
        zone: CinemaZone.rearCouple,
        wing: wing,
        price: SeatType.couple.basePrice,
        worldRect: rect,
        viewNote: 'Hàng cuối phòng chiếu, ghế đôi 2 chỗ ngồi',
        initialStatus: _resolveInitialStatus(id),
      ),
    );
  }

  static SeatStatus _resolveInitialStatus(String id) {
    if (_lockedSeats.contains(id)) return SeatStatus.locked;
    if (_preBookedSeats.contains(id)) return SeatStatus.booked;
    return SeatStatus.available;
  }

  /// Danh sách khung phân khu (Zone Boundaries).
  static List<ZoneBoundary> getZoneBoundaries() {
    return const [
      ZoneBoundary(
        zone: CinemaZone.frontStandard,
        worldRect: Rect.fromLTWH(28, 132, 1224, 298),
      ),
      ZoneBoundary(
        zone: CinemaZone.centerVip,
        worldRect: Rect.fromLTWH(28, 472, 1224, 364),
      ),
      ZoneBoundary(
        zone: CinemaZone.rearCouple,
        worldRect: Rect.fromLTWH(28, 874, 1224, 218),
      ),
    ];
  }

  /// Tọa độ Y trung tâm của hai lối đi ngang.
  static const List<double> crossAisleCenterYs = [450.0, 855.0];
}
