import 'dart:ui';
import '../models/seat_model.dart';

/// Dữ liệu giả lập (Mock Data) cho phòng chiếu rạp phim IMAX Laser (184 ghế).
/// Hệ tọa độ bản đồ (World Coordinates): 1600.0 x 1320.0
class MockCinemaData {
  static const double worldWidth = 1600.0;
  static const double worldHeight = 1320.0;

  /// Vùng màn hình chiếu cong IMAX ở phía trên bản đồ
  static const Rect screenRect = Rect.fromLTWH(220, 48, 1160, 70);

  /// Kích thước chuẩn của ghế trong hệ tọa độ World
  static const double singleSeatWidth = 50.0;
  static const double singleSeatHeight = 46.0;
  static const double coupleSeatWidth = 104.0;
  static const double coupleSeatHeight = 50.0;
  static const double seatGapX = 10.0;
  static const double rowGapY = 20.0;
  static const double aisleWidth = 68.0;

  /// Danh sách ghế đã đặt trước giả lập (Booked)
  static const Set<String> _preBookedSeats = {
    'A07', 'A08', 'B06', 'B07', 'B11', 'B12',
    'C08', 'C09', 'C10', 'D05', 'D06', 'D13', 'D14',
    'E07', 'E08', 'E09', 'E10', 'F06', 'F07', 'F08', 'F11', 'F12',
    'G08', 'G09', 'G10', 'G11', 'H05', 'H06', 'H09', 'H10',
    'I07', 'I08', 'I12', 'I13',
    'J05', 'J06', 'J07', 'K04', 'K05', 'K08',
  };

  /// Danh sách ghế bảo trì / bị khóa giả lập (Locked)
  static const Set<String> _lockedSeats = {
    'A01', 'A18', 'C01', 'C02',
    'E01', 'E18', 'G17', 'G18',
    'I01', 'I02', 'K01', 'K11',
  };

  /// Sinh danh sách 184 ghế (72 Standard + 90 VIP + 22 Couple Sweetbox)
  static List<CinemaSeat> generateSeats() {
    final seats = <CinemaSeat>[];

    // Cấu hình các hàng ghế:
    // Hàng A-D: Khu A Standard (4 hàng x 18 ghế = 72 ghế)
    // Hàng E-I: Khu B VIP Prime (5 hàng x 18 ghế = 90 ghế)
    // Hàng J-K: Khu C Couple Sweetbox (2 hàng x 11 ghế đôi = 22 ghế đôi)
    const standardRows = ['A', 'B', 'C', 'D'];
    const vipRows = ['E', 'F', 'G', 'H', 'I'];
    const coupleRows = ['J', 'K'];

    // Tọa độ X bắt đầu cho 18 ghế đơn (4 trái | lối đi | 10 giữa | lối đi | 4 phải)
    // Tổng bề ngang: 4*50 + 3*10 + 68 + 10*50 + 9*10 + 68 + 4*50 + 3*10 = 1186
    const double startX = (worldWidth - 1186.0) / 2.0; // 207.0

    // 1. Sinh Khu A - Standard (Hàng A -> D)
    double currentY = 240.0;
    for (int rIdx = 0; rIdx < standardRows.length; rIdx++) {
      final rowName = standardRows[rIdx];
      _buildSingleSeatRow(
        seats: seats,
        rowName: rowName,
        y: currentY,
        startX: startX,
        type: SeatType.standard,
        zone: CinemaZone.frontStandard,
      );
      currentY += singleSeatHeight + rowGapY;
    }

    // Khoảng cách lối đi ngang chính (Cross-Aisle 1)
    currentY += 56.0;

    // 2. Sinh Khu B - VIP Prime (Hàng E -> I)
    for (int rIdx = 0; rIdx < vipRows.length; rIdx++) {
      final rowName = vipRows[rIdx];
      _buildSingleSeatRow(
        seats: seats,
        rowName: rowName,
        y: currentY,
        startX: startX,
        type: SeatType.vip,
        zone: CinemaZone.centerVip,
      );
      currentY += singleSeatHeight + rowGapY;
    }

    // Khoảng cách lối đi ngang phía sau (Cross-Aisle 2)
    currentY += 56.0;

    // 3. Sinh Khu C - Couple Sweetbox (Hàng J -> K, mỗi hàng 11 ghế đôi: 2 trái | lối đi | 7 giữa | lối đi | 2 phải)
    for (int rIdx = 0; rIdx < coupleRows.length; rIdx++) {
      final rowName = coupleRows[rIdx];
      _buildCoupleSeatRow(
        seats: seats,
        rowName: rowName,
        y: currentY,
        startX: startX,
      );
      currentY += coupleSeatHeight + rowGapY + 4.0;
    }

    return seats;
  }

  static void _buildSingleSeatRow({
    required List<CinemaSeat> seats,
    required String rowName,
    required double y,
    required double startX,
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
        viewNote =
            'Điểm ngọt âm thanh Dolby Atmos • Góc nhìn trung tâm lý tưởng';
      } else if (zone == CinemaZone.centerVip) {
        viewNote = 'Ghế da VIP ngả lưng • Tầm nhìn thoáng rộng';
      } else if (wing == WingBlock.center) {
        viewNote = 'Góc nhìn trực diện màn hình IMAX • Khoảng cách gần';
      } else {
        viewNote = 'Gần lối đi di chuyển thuận tiện • Tầm nhìn nghiêng nhẹ';
      }

      seats.add(
        CinemaSeat(
          id: id,
          label: id,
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

      // Cộng tọa độ X cho ghế tiếp theo; nếu hết khối 4 hoặc 14 thì cộng lối đi dọc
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
    required double startX,
  }) {
    // Khối trái: 2 ghế đôi (chiếm đúng độ rộng 4 ghế đơn = 4*50 + 3*10 = 230)
    // Với coupleSeatWidth = 104, khoảng cách giữa 2 ghế đôi = 22 -> 104 + 22 + 104 = 230
    // Khối giữa: 7 ghế đôi (chiếm độ rộng 10 ghế đơn = 10*50 + 9*10 = 590)
    // Chọn coupleWidth = 76 cho khối giữa? Không, giữ nguyên coupleSeatWidth = 76 hoặc bố trí cân đối!
    // Để ghế đôi rộng đẹp đồng nhất (coupleSeatWidth = 96.0):
    // Khối trái (2 ghế đôi): 96 + 18 + 96 = 210 (căn giữa trong 230 -> offset +10)
    // Khối giữa (5 ghế đôi lớn hoặc 7 ghế đôi 74px):
    // Ta thiết kế đồng nhất ghế đôi rộng 78px, cao 50px:
    // - Khối trái (2 ghế đôi): x = startX + 24, gap = 26 (2*78 + 26 = 182)
    // - Khối giữa (7 ghế đôi): 7*78 + 6*7.33 = 590 (vừa khít cột trung tâm!)
    // - Khối phải (2 ghế đôi): đối xứng khối trái!
    const double w = 78.0;
    const double h = coupleSeatHeight;

    // 1. Khối trái (Cột đôi 1..2)
    double leftX = startX + 20.0;
    for (int col = 1; col <= 2; col++) {
      _addCoupleSeat(
        seats: seats,
        rowName: rowName,
        col: col,
        rect: Rect.fromLTWH(leftX, y, w, h),
        wing: WingBlock.left,
      );
      leftX += w + 34.0;
    }

    // 2. Khối giữa (Cột đôi 3..9 -> 7 ghế đôi)
    double centerX = startX + 230.0 + aisleWidth;
    const double centerGap = (590.0 - 7 * w) / 6.0; // ~7.33px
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

    // 3. Khối phải (Cột đôi 10..11 -> 2 ghế đôi)
    double rightX = startX + 230.0 + aisleWidth + 590.0 + aisleWidth + 14.0;
    for (int col = 10; col <= 11; col++) {
      _addCoupleSeat(
        seats: seats,
        rowName: rowName,
        col: col,
        rect: Rect.fromLTWH(rightX, y, w, h),
        wing: WingBlock.right,
      );
      rightX += w + 34.0;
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
    final initialStatus = _resolveInitialStatus(id);
    seats.add(
      CinemaSeat(
        id: id,
        label: id,
        row: rowName,
        column: col,
        type: SeatType.couple,
        zone: CinemaZone.rearCouple,
        wing: wing,
        price: SeatType.couple.basePrice,
        worldRect: rect,
        viewNote: 'Sofa đôi Sweetbox riêng tư • Kèm bàn để bắp nước đôi',
        initialStatus: initialStatus,
      ),
    );
  }

  static SeatStatus _resolveInitialStatus(String id) {
    if (_lockedSeats.contains(id)) return SeatStatus.locked;
    if (_preBookedSeats.contains(id)) return SeatStatus.booked;
    return SeatStatus.available;
  }

  /// Danh sách khung phân khu (Zone Boundaries) để vẽ nền & nhãn phân khu rõ ràng
  static List<ZoneBoundary> getZoneBoundaries() {
    return const [
      ZoneBoundary(
        zone: CinemaZone.frontStandard,
        worldRect: Rect.fromLTWH(145, 200, 1310, 298),
      ),
      ZoneBoundary(
        zone: CinemaZone.centerVip,
        worldRect: Rect.fromLTWH(145, 550, 1310, 364),
      ),
      ZoneBoundary(
        zone: CinemaZone.rearCouple,
        worldRect: Rect.fromLTWH(145, 966, 1310, 186),
      ),
    ];
  }

  /// Danh sách các lối đi dọc & ngang (Aisles) trong phòng chiếu
  static List<AuditoriumAisle> getAisles() {
    return const [
      AuditoriumAisle(
        label: 'LỐI ĐI DỌC TRÁI (LEFT AISLE)',
        worldRect: Rect.fromLTWH(441, 200, 60, 952),
        isVertical: true,
      ),
      AuditoriumAisle(
        label: 'LỐI ĐI DỌC PHẢI (RIGHT AISLE)',
        worldRect: Rect.fromLTWH(1099, 200, 60, 952),
        isVertical: true,
      ),
      AuditoriumAisle(
        label: 'LỐI ĐI NGANG TRUNG TÂM (CROSS AISLE A-B)',
        worldRect: Rect.fromLTWH(145, 504, 1310, 40),
        isVertical: false,
      ),
      AuditoriumAisle(
        label: 'LỐI ĐI NGANG PHÍA SAU (CROSS AISLE B-C)',
        worldRect: Rect.fromLTWH(145, 920, 1310, 40),
        isVertical: false,
      ),
    ];
  }
}
