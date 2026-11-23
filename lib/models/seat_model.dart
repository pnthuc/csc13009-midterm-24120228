import 'dart:ui';

/// Phân loại ghế trong phòng chiếu rạp phim
enum SeatType {
  standard(
    displayName: 'Ghế Thường (Standard)',
    shortName: 'Standard',
    basePrice: 90000,
  ),
  vip(
    displayName: 'Ghế VIP (Prime Atmos)',
    shortName: 'VIP',
    basePrice: 125000,
  ),
  couple(
    displayName: 'Ghế Đôi (Sweetbox)',
    shortName: 'Ghế Đôi',
    basePrice: 240000,
  );

  final String displayName;
  final String shortName;
  final int basePrice;

  const SeatType({
    required this.displayName,
    required this.shortName,
    required this.basePrice,
  });
}

/// Trạng thái trực quan của ghế trên sơ đồ
enum SeatStatus {
  available(
    displayName: 'Còn trống',
    description: 'Có thể chạm để chọn đặt vé',
  ),
  selected(
    displayName: 'Đang chọn',
    description: 'Đã thêm vào danh sách ghế đang chọn',
  ),
  booked(
    displayName: 'Đã đặt',
    description: 'Ghế đã có khách đặt trước',
  ),
  locked(
    displayName: 'Khóa / Bảo trì',
    description: 'Vị trí tạm khóa hoặc đang bảo trì kỹ thuật',
  );

  final String displayName;
  final String description;

  const SeatStatus({
    required this.displayName,
    required this.description,
  });
}

/// Phân khu không gian trong phòng chiếu
enum CinemaZone {
  frontStandard(
    id: 'ZONE_STD',
    title: 'KHU A • STANDARD FRONT (HÀNG A – D)',
    shortTitle: 'Khu A (Standard)',
  ),
  centerVip(
    id: 'ZONE_VIP',
    title: 'KHU B • VIP PRIME ATMOS (HÀNG E – I)',
    shortTitle: 'Khu B (VIP Center)',
  ),
  rearCouple(
    id: 'ZONE_COUPLE',
    title: 'KHU C • SWEETBOX COUPLE LOUNGE (HÀNG J – K)',
    shortTitle: 'Khu C (Sweetbox)',
  );

  final String id;
  final String title;
  final String shortTitle;

  const CinemaZone({
    required this.id,
    required this.title,
    required this.shortTitle,
  });
}

/// Khối vị trí theo lối đi dọc (Cánh trái, Trung tâm, Cánh phải)
enum WingBlock {
  left('Khối Trái'),
  center('Khối Trung Tâm'),
  right('Khối Phải');

  final String label;
  const WingBlock(this.label);
}

/// Khung phân khu hiển thị trên Canvas (World Coordinates)
class ZoneBoundary {
  final CinemaZone zone;
  final Rect worldRect;

  const ZoneBoundary({
    required this.zone,
    required this.worldRect,
  });
}

/// Lối đi trong phòng chiếu (World Coordinates)
class AuditoriumAisle {
  final String label;
  final Rect worldRect;
  final bool isVertical;

  const AuditoriumAisle({
    required this.label,
    required this.worldRect,
    required this.isVertical,
  });
}

/// Mô hình dữ liệu một đối tượng ghế (độc lập hoàn toàn với lớp vẽ)
class CinemaSeat {
  final String id;
  final String label;
  final String row;
  final int column;
  final SeatType type;
  final CinemaZone zone;
  final WingBlock wing;
  final int price;
  final Rect worldRect;

  /// Hình học bo góc của ghế Armchair / Sofa đôi được tiền tính toán 1 lần duy nhất
  /// (dùng chung cho cả Canvas paint() và Hit-testing)
  final RRect worldRRect;
  final RRect cushionRRect;
  final RRect headrestRRect;
  final RRect leftArmrestRRect;
  final RRect rightArmrestRRect;
  final RRect glowRRect;
  final RRect spotlightRRect;
  final RRect focusRingRRect;

  final String viewNote;

  /// Trạng thái gốc trước khi người dùng chọn (để khôi phục đúng khi bỏ chọn)
  final SeatStatus initialStatus;

  /// Trạng thái hiện tại
  SeatStatus status;

  CinemaSeat({
    required this.id,
    required this.label,
    required this.row,
    required this.column,
    required this.type,
    required this.zone,
    required this.wing,
    required this.price,
    required this.worldRect,
    required this.viewNote,
    required this.initialStatus,
    SeatStatus? status,
  })  : status = status ?? initialStatus,
        // Khung bao tổng thể của ghế dùng cho Hit-testing chính xác
        worldRRect = RRect.fromRectAndCorners(
          worldRect,
          topLeft: const Radius.circular(11),
          topRight: const Radius.circular(11),
          bottomLeft: const Radius.circular(8),
          bottomRight: const Radius.circular(8),
        ),
        // Đệm ngồi chính ở giữa hai tay vịn
        cushionRRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            worldRect.left + 4.5,
            worldRect.top + 3.0,
            worldRect.width - 9.0,
            worldRect.height - 9.5,
          ),
          topLeft: const Radius.circular(8),
          topRight: const Radius.circular(8),
          bottomLeft: const Radius.circular(5),
          bottomRight: const Radius.circular(5),
        ),
        // Tựa lưng phía sau (phía dưới theo hướng nhìn lên màn hình IMAX)
        headrestRRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            worldRect.left + 5.5,
            worldRect.bottom - 8.5,
            worldRect.width - 11.0,
            7.5,
          ),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
          bottomLeft: const Radius.circular(6),
          bottomRight: const Radius.circular(6),
        ),
        // Tay vịn bên trái
        leftArmrestRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            worldRect.left,
            worldRect.top + 8.0,
            5.5,
            worldRect.height - 13.0,
          ),
          const Radius.circular(3),
        ),
        // Tay vịn bên phải
        rightArmrestRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            worldRect.right - 5.5,
            worldRect.top + 8.0,
            5.5,
            worldRect.height - 13.0,
          ),
          const Radius.circular(3),
        ),
        glowRRect = RRect.fromRectAndRadius(
          worldRect.inflate(3.5),
          const Radius.circular(13),
        ),
        spotlightRRect = RRect.fromRectAndRadius(
          worldRect.inflate(11.0),
          const Radius.circular(16),
        ),
        focusRingRRect = RRect.fromRectAndRadius(
          worldRect.inflate(5.0),
          const Radius.circular(13),
        );

  bool get isSelectable =>
      status == SeatStatus.available || status == SeatStatus.selected;

  bool get isSelected => status == SeatStatus.selected;

  /// Chuyển đổi trạng thái chọn / bỏ chọn và trả về trạng thái mới.
  /// Khi bỏ chọn, đối tượng trở về đúng trạng thái trước đó (initialStatus).
  bool toggleSelection() {
    if (!isSelectable) return false;
    if (status == SeatStatus.selected) {
      status = initialStatus;
      return false;
    } else {
      status = SeatStatus.selected;
      return true;
    }
  }

  /// Bỏ chọn đối tượng và trả về đúng trạng thái ban đầu
  void deselect() {
    if (status == SeatStatus.selected) {
      status = initialStatus;
    }
  }
}
