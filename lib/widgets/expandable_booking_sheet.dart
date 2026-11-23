import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';

/// Expandable Bottom Sheet đồng bộ hai chiều với Canvas:
/// - Thu gọn (Collapsed): Hiển thị tóm tắt đối tượng vừa chạm, số lượng ghế đã chọn & tổng giá vé giả lập.
/// - Mở rộng (Expanded): Hiển thị thẻ chi tiết đối tượng + danh sách cuộn các ghế đang chọn,
///   cho phép chạm vào từng mục để định vị/highlight trên Canvas hoặc xóa từng mục.
/// - Không bao giờ che phủ hoàn toàn khu vực tương tác chính (tối đa 50-54% chiều cao).
class ExpandableBookingSheet extends StatefulWidget {
  final CinemaMapController controller;
  final void Function(CinemaSeat seat) onLocateSeat;

  const ExpandableBookingSheet({
    super.key,
    required this.controller,
    required this.onLocateSeat,
  });

  @override
  State<ExpandableBookingSheet> createState() => _ExpandableBookingSheetState();
}

class _ExpandableBookingSheetState extends State<ExpandableBookingSheet> {
  bool _isExpanded = false;

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isLandscape = media.orientation == Orientation.landscape;
    final screenH = media.size.height;

    final selectedSeats = widget.controller.selectedSeats;
    final focusedSeat = widget.controller.focusedSeat;
    final totalPrice = widget.controller.totalSelectedPrice;

    // Giới hạn chiều cao tối đa khi mở rộng để không bao giờ che khuất hoàn toàn Canvas chính
    final double collapsedHeight = isLandscape ? 78.0 : 88.0;
    final double expandedMaxHeight = math.min(
      isLandscape ? screenH * 0.54 : screenH * 0.48,
      390.0,
    );
    final double targetHeight =
        _isExpanded ? math.max(collapsedHeight + 80, expandedMaxHeight) : collapsedHeight;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      height: targetHeight,
      decoration: const BoxDecoration(
        color: Color(0xF50F172A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
        border: Border(
          top: BorderSide(color: Color(0xFF334155), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x88000000),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. Thanh kéo & Header tóm tắt (Luôn hiển thị ở trạng thái Thu gọn & Mở rộng)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleExpanded,
            onVerticalDragEnd: (details) {
              if (details.primaryVelocity != null) {
                if (details.primaryVelocity! < -150 && !_isExpanded) {
                  setState(() => _isExpanded = true);
                } else if (details.primaryVelocity! > 150 && _isExpanded) {
                  setState(() => _isExpanded = false);
                }
              }
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Thanh nắm kéo (Drag Handle)
                  Container(
                    width: 42,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF475569),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Huy hiệu số lượng ghế đã chọn
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selectedSeats.isNotEmpty
                              ? const Color(0x2610B981)
                              : const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selectedSeats.isNotEmpty
                                ? const Color(0xFF10B981)
                                : const Color(0xFF334155),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.event_seat_rounded,
                              size: 16,
                              color: selectedSeats.isNotEmpty
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${selectedSeats.length} ghế',
                              style: TextStyle(
                                color: selectedSeats.isNotEmpty
                                    ? const Color(0xFF6EE7B7)
                                    : const Color(0xFFCBD5E1),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Tóm tắt ghế đang chọn hoặc đối tượng vừa chạm
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _buildCollapsedPrimaryTitle(
                                  selectedSeats, focusedSeat),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _buildCollapsedSubtitle(
                                  selectedSeats, focusedSeat),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Tổng giá trị giả lập
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Tổng tạm tính',
                            style: TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 10.5,
                            ),
                          ),
                          Text(
                            CinemaMapController.formatPrice(totalPrice),
                            style: const TextStyle(
                              color: Color(0xFFFACC15),
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),

                      // Nút Mở rộng / Thu gọn
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _isExpanded
                              ? Icons.keyboard_arrow_down_rounded
                              : Icons.keyboard_arrow_up_rounded,
                          color: const Color(0xFF38BDF8),
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. Nội dung chi tiết có thể cuộn khi ở trạng thái Mở rộng (Expanded State)
          if (_isExpanded)
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Color(0xFF1E293B)),
                  ),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  children: [
                    // 2.1. Thẻ thông tin chi tiết đối tượng đang được xem (Focused Seat)
                    if (focusedSeat != null) ...[
                      _buildFocusedSeatCard(focusedSeat),
                      const SizedBox(height: 12),
                    ],

                    // 2.2. Header danh sách các ghế đang chọn
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'DANH SÁCH GHẾ ĐANG CHỌN (${selectedSeats.length})',
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        if (selectedSeats.isNotEmpty)
                          TextButton.icon(
                            onPressed:
                                widget.controller.clearAllSelectedSeats,
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFF87171),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: const Size(0, 26),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(
                                Icons.delete_sweep_outlined,
                                size: 15),
                            label: const Text(
                              'Bỏ chọn tất cả',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    if (selectedSeats.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: const [
                            Icon(
                              Icons.touch_app_outlined,
                              color: Color(0xFF38BDF8),
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Chưa có ghế nào trong danh sách đặt vé. Hãy chạm vào các ghế còn trống trên sơ đồ Canvas để chọn.',
                                style: TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...selectedSeats.map((seat) => _buildSelectedSeatTile(seat)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _buildCollapsedPrimaryTitle(
    List<CinemaSeat> selectedSeats,
    CinemaSeat? focusedSeat,
  ) {
    if (selectedSeats.isNotEmpty) {
      final codes = selectedSeats.map((s) => s.id).join(', ');
      return 'Đang chọn: $codes';
    }
    if (focusedSeat != null) {
      return 'Đang xem: Ghế ${focusedSeat.id} (${focusedSeat.type.shortName})';
    }
    return 'Chạm chọn ghế trên sơ đồ phòng chiếu';
  }

  String _buildCollapsedSubtitle(
    List<CinemaSeat> selectedSeats,
    CinemaSeat? focusedSeat,
  ) {
    if (focusedSeat != null) {
      return 'Vừa chạm: ${focusedSeat.id} • ${focusedSeat.status.displayName} • ${focusedSeat.zone.shortTitle}';
    }
    if (selectedSeats.isNotEmpty) {
      return 'Bấm để mở rộng danh sách, định vị hoặc xóa từng ghế';
    }
    return 'Kéo 1 ngón để di chuyển • Dùng 2 ngón để thu phóng sơ đồ';
  }

  Widget _buildFocusedSeatCard(CinemaSeat seat) {
    final matchesFilter = !widget.controller.filterState.hasActiveFilter ||
        widget.controller.filterState.matches(seat);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF38BDF8), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF0284C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'GHẾ ${seat.id}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${seat.type.displayName} • ${seat.wing.label}',
                  style: const TextStyle(
                    color: Color(0xFFE2E8F0),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _buildStatusBadge(seat.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '• Phân khu: ${seat.zone.shortTitle} (Hàng ${seat.row}, Cột ${seat.column})\n'
            '• Giá vé giả lập: ${CinemaMapController.formatPrice(seat.price)}\n'
            '• Đặc điểm: ${seat.viewNote}',
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 11.8,
              height: 1.4,
            ),
          ),
          if (!matchesFilter) ...[
            const SizedBox(height: 6),
            const Text(
              '⚠ Lưu ý: Ghế này hiện không nằm trong bộ lọc đang áp dụng.',
              style: TextStyle(
                color: Color(0xFFFBBF24),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => widget.onLocateSeat(seat),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFACC15),
                  side: const BorderSide(color: Color(0xFFFACC15)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 32),
                ),
                icon: const Icon(Icons.my_location_rounded, size: 15),
                label: const Text(
                  'Định vị trên Canvas',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              if (seat.isSelectable)
                FilledButton.icon(
                  onPressed: () {
                    if (seat.isSelected) {
                      widget.controller.removeSelectedSeatById(seat.id);
                    } else {
                      // Kích hoạt chọn thông qua điểm tâm của ghế trong World
                      final screenPt = widget.controller
                          .worldToScreen(seat.worldRect.center);
                      widget.controller.handleCanvasTap(screenPt);
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: seat.isSelected
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    minimumSize: const Size(0, 32),
                  ),
                  icon: Icon(
                    seat.isSelected
                        ? Icons.remove_circle_outline_rounded
                        : Icons.add_task_rounded,
                    size: 15,
                  ),
                  label: Text(
                    seat.isSelected ? 'Bỏ chọn ghế này' : 'Chọn ghế này',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedSeatTile(CinemaSeat seat) {
    final isHighlighted = widget.controller.highlightedSeatId == seat.id;
    final matchesFilter = !widget.controller.filterState.hasActiveFilter ||
        widget.controller.filterState.matches(seat);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isHighlighted
            ? const Color(0x26FACC15)
            : const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlighted
              ? const Color(0xFFFACC15)
              : const Color(0xFF334155),
        ),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        onTap: () => widget.onLocateSeat(seat),
        leading: Container(
          width: 40,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF059669),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF6EE7B7), width: 1.5),
          ),
          child: Text(
            seat.id,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        title: Row(
          children: [
            Text(
              seat.type.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (!matchesFilter) ...[
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0x33F59E0B),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'Ngoài bộ lọc',
                  style: TextStyle(
                    color: Color(0xFFFBBF24),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          '${seat.zone.shortTitle} • ${seat.wing.label} • Chạm để định vị trên sơ đồ',
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 11,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              CinemaMapController.formatPrice(seat.price),
              style: const TextStyle(
                color: Color(0xFFFACC15),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Định vị ghế ${seat.id} trên Canvas',
              icon: const Icon(
                Icons.my_location_rounded,
                size: 18,
                color: Color(0xFF38BDF8),
              ),
              onPressed: () => widget.onLocateSeat(seat),
            ),
            IconButton(
              tooltip: 'Xóa ghế ${seat.id} khỏi danh sách chọn',
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 19,
                color: Color(0xFFF87171),
              ),
              onPressed: () =>
                  widget.controller.removeSelectedSeatById(seat.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(SeatStatus status) {
    final Color bg;
    final Color fg;
    switch (status) {
      case SeatStatus.available:
        bg = const Color(0x2638BDF8);
        fg = const Color(0xFF38BDF8);
        break;
      case SeatStatus.selected:
        bg = const Color(0x2610B981);
        fg = const Color(0xFF34D399);
        break;
      case SeatStatus.booked:
        bg = const Color(0x3364748B);
        fg = const Color(0xFFCBD5E1);
        break;
      case SeatStatus.locked:
        bg = const Color(0x33EF4444);
        fg = const Color(0xFFF87171);
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withAlpha(120)),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
