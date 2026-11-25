import 'dart:ui';

/// Phân loại ghế trong phòng chiếu rạp phim
enum SeatType {
  standard(
    displayName: 'Ghế thường',
    shortName: 'Thường',
    basePrice: 90000,
  ),
  vip(
    displayName: 'Ghế VIP',
    shortName: 'VIP',
    basePrice: 125000,
  ),
  couple(
    displayName: 'Ghế đôi',
    shortName: 'Ghế đôi',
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
    displayName: 'Bảo trì',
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
    shortTitle: 'Khu A (Ghế thường)',
    sectionHeader: 'Khu A (Ghế thường)',
  ),
  centerVip(
    id: 'ZONE_VIP',
    shortTitle: 'Khu B (Ghế VIP)',
    sectionHeader: 'Khu B (Ghế VIP)',
  ),
  rearCouple(
    id: 'ZONE_COUPLE',
    shortTitle: 'Khu C (Ghế đôi)',
    sectionHeader: 'Khu C (Ghế đôi)',
  );

  final String id;
  final String shortTitle;
  final String sectionHeader;

  const CinemaZone({
    required this.id,
    required this.shortTitle,
    required this.sectionHeader,
  });
}

/// Khối vị trí theo lối đi dọc (Cánh trái, Trung tâm, Cánh phải)
enum WingBlock {
  left('Cánh trái'),
  center('Trung tâm'),
  right('Cánh phải');

  final String label;
  const WingBlock(this.label);
}

/// Khung phân khu không gian trên Canvas (World Coordinates)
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

/// Mô hình dữ liệu một đối tượng ghế (độc lập hoàn toàn với lớp vẽ).
/// Tiền tính toán sẵn toàn bộ hình học bo góc (bao gồm đệm đôi cho Sweetbox)
/// để tái sử dụng không cấp phát trong cả `paint()` và `hitTest`.
class CinemaSeat {
  final String id;
  final String label;
  final String columnLabel;
  final String row;
  final int column;
  final SeatType type;
  final CinemaZone zone;
  final WingBlock wing;
  final int price;
  final Rect worldRect;

  /// Khung bao bo góc tổng thể của ghế dùng cho Hit-testing chính xác
  final RRect worldRRect;

  /// Hình học chi tiết ghế đơn & sofa đôi hai gối tựa tiền tính toán 1 lần duy nhất
  final RRect cushionRRect;
  final RRect headrestRRect;
  final RRect? leftTwinHeadrestRRect;
  final RRect? rightTwinHeadrestRRect;
  final RRect leftArmrestRRect;
  final RRect rightArmrestRRect;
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
        columnLabel = column.toString().padLeft(2, '0'),
        worldRRect = RRect.fromRectAndCorners(
          worldRect,
          topLeft: const Radius.circular(11),
          topRight: const Radius.circular(11),
          bottomLeft: const Radius.circular(8),
          bottomRight: const Radius.circular(8),
        ),
        cushionRRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            worldRect.left + 4.8,
            worldRect.top + 2.5,
            worldRect.width - 9.6,
            worldRect.height - 9.5,
          ),
          topLeft: const Radius.circular(8.5),
          topRight: const Radius.circular(8.5),
          bottomLeft: const Radius.circular(4.5),
          bottomRight: const Radius.circular(4.5),
        ),
        headrestRRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            worldRect.left + 4.2,
            worldRect.bottom - 8.2,
            worldRect.width - 8.4,
            7.4,
          ),
          topLeft: const Radius.circular(3.0),
          topRight: const Radius.circular(3.0),
          bottomLeft: const Radius.circular(6.5),
          bottomRight: const Radius.circular(6.5),
        ),
        leftTwinHeadrestRRect = type == SeatType.couple
            ? RRect.fromRectAndCorners(
                Rect.fromLTWH(
                  worldRect.left + 4.6,
                  worldRect.bottom - 8.2,
                  (worldRect.width - 11.6) / 2.0,
                  7.4,
                ),
                topLeft: const Radius.circular(3.0),
                topRight: const Radius.circular(3.0),
                bottomLeft: const Radius.circular(6.5),
                bottomRight: const Radius.circular(4.0),
              )
            : null,
        rightTwinHeadrestRRect = type == SeatType.couple
            ? RRect.fromRectAndCorners(
                Rect.fromLTWH(
                  worldRect.center.dx + 1.2,
                  worldRect.bottom - 8.2,
                  (worldRect.width - 11.6) / 2.0,
                  7.4,
                ),
                topLeft: const Radius.circular(3.0),
                topRight: const Radius.circular(3.0),
                bottomLeft: const Radius.circular(4.0),
                bottomRight: const Radius.circular(6.5),
              )
            : null,
        leftArmrestRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            worldRect.left + 0.4,
            worldRect.top + 7.5,
            4.8,
            worldRect.height - 12.0,
          ),
          const Radius.circular(2.6),
        ),
        rightArmrestRRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            worldRect.right - 5.2,
            worldRect.top + 7.5,
            4.8,
            worldRect.height - 12.0,
          ),
          const Radius.circular(2.6),
        ),
        spotlightRRect = RRect.fromRectAndRadius(
          worldRect.inflate(10.0),
          const Radius.circular(15),
        ),
        focusRingRRect = RRect.fromRectAndRadius(
          worldRect.inflate(3.8),
          const Radius.circular(12.5),
        );

  bool get isSelectable =>
      status == SeatStatus.available || status == SeatStatus.selected;

  bool get isSelected => status == SeatStatus.selected;

  /// Chuyển đổi chọn / bỏ chọn; khi bỏ chọn khôi phục đúng `initialStatus`.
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

  /// Bỏ chọn đối tượng và trả về đúng trạng thái ban đầu.
  void deselect() {
    if (status == SeatStatus.selected) {
      status = initialStatus;
    }
  }
}
