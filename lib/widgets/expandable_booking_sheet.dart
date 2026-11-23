import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';

/// Expandable Bottom Sheet đồng bộ hai chiều với Canvas (Phong cách Ticket Checkout Tông Sáng).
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

    final bool showTicketPills = !isLandscape && selectedSeats.isNotEmpty;
    final double collapsedHeight = isLandscape
        ? 58.0
        : (showTicketPills ? 116.0 : 84.0);
    final double expandedMaxHeight = math.min(
      isLandscape ? screenH * 0.42 : screenH * 0.48,
      isLandscape ? 152.0 : 390.0,
    );
    final double targetHeight = _isExpanded
        ? math.max(collapsedHeight + 48, expandedMaxHeight)
        : collapsedHeight;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      height: targetHeight,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
        border: Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: ClipRect(
        child: Column(
          children: [
            // 1. Header tóm tắt phong cách MoMo / CGV Ticket Checkout
            Flexible(
              flex: _isExpanded ? 0 : 1,
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: GestureDetector(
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
              padding: EdgeInsets.fromLTRB(
                16,
                isLandscape ? 5 : 8,
                16,
                isLandscape ? 5 : 8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isLandscape) ...[
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 7),
                  ],

                  // Dải Ticket Pills ngang kiểu MoMo / CGV khi có ghế đang chọn (Portrait)
                  if (showTicketPills) ...[
                    SizedBox(
                      height: 28,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: selectedSeats.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (context, index) {
                          final seat = selectedSeats[index];
                          final isHighlighted =
                              widget.controller.highlightedSeatId == seat.id;
                          return _buildTicketPill(seat, isHighlighted);
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Thanh Checkout chính: Tổng tạm tính bên trái + Nút CTA Chi tiết vé bên phải
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                const Flexible(
                                  child: Text(
                                    'Tổng tạm tính',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (selectedSeats.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: const Color(0xFF6EE7B7),
                                      ),
                                    ),
                                    child: Text(
                                      '${selectedSeats.length} ghế',
                                      style: const TextStyle(
                                        color: Color(0xFF047857),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 1),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Flexible(
                                  flex: 0,
                                  child: Text(
                                    CinemaMapController.formatPrice(totalPrice),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selectedSeats.isNotEmpty
                                          ? const Color(0xFF0F172A)
                                          : const Color(0xFF475569),
                                      fontSize: isLandscape ? 15 : 17,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                if (!showTicketPills) ...[
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _buildCheckoutSubHint(
                                          selectedSeats, focusedSeat),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Nút CTA Mở rộng / Thu gọn phong cách MoMo / CGV
                      FilledButton.icon(
                        onPressed: _toggleExpanded,
                        style: FilledButton.styleFrom(
                          backgroundColor: selectedSeats.isNotEmpty
                              ? const Color(0xFF2563EB)
                              : const Color(0xFF0F172A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: isLandscape ? 12 : 14,
                            vertical: isLandscape ? 6 : 10,
                          ),
                          minimumSize: Size(0, isLandscape ? 34 : 40),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(
                          _isExpanded
                              ? Icons.keyboard_arrow_down_rounded
                              : Icons.confirmation_number_outlined,
                          size: 16,
                        ),
                        label: Text(
                          _isExpanded
                              ? 'Thu gọn'
                              : (selectedSeats.isNotEmpty
                                  ? 'Chi tiết vé (${selectedSeats.length})'
                                  : 'Chi tiết ghế'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

          // 2. Nội dung chi tiết có thể cuộn khi ở trạng thái Mở rộng (Expanded State)
          if (_isExpanded)
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  border: Border(
                    top: BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  children: [
                    if (focusedSeat != null) ...[
                      _buildFocusedSeatCard(focusedSeat),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'DANH SÁCH GHẾ ĐANG CHỌN (${selectedSeats.length})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF475569),
                              fontSize: 11.2,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        if (selectedSeats.isNotEmpty)
                          TextButton.icon(
                            onPressed:
                                widget.controller.clearAllSelectedSeats,
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFDC2626),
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
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.touch_app_outlined,
                              color: Color(0xFF2563EB),
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Chưa có ghế nào trong danh sách đặt vé. Hãy chạm vào các ghế còn trống trên sơ đồ Canvas để chọn.',
                                style: TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...selectedSeats.map(_buildSelectedSeatTile),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
    );
  }

  Widget _buildTicketPill(CinemaSeat seat, bool isHighlighted) {
    final priceK = '${(seat.price / 1000).round()}k';
    return Container(
      padding: const EdgeInsets.only(left: 8, right: 4),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFFEF3C7) : const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isHighlighted
              ? const Color(0xFFF59E0B)
              : const Color(0xFF10B981),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => widget.onLocateSeat(seat),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.confirmation_number_rounded,
                  size: 13,
                  color: Color(0xFF059669),
                ),
                const SizedBox(width: 4),
                Text(
                  '${seat.id} • $priceK',
                  style: const TextStyle(
                    color: Color(0xFF065F46),
                    fontSize: 11.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 3),
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => widget.controller.removeSelectedSeatById(seat.id),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(
                Icons.close_rounded,
                size: 13,
                color: Color(0xFF047857),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _buildCheckoutSubHint(
    List<CinemaSeat> selectedSeats,
    CinemaSeat? focusedSeat,
  ) {
    if (selectedSeats.isNotEmpty) {
      return selectedSeats.map((s) => s.id).join(', ');
    }
    if (focusedSeat != null) {
      return 'Đang xem: ${focusedSeat.id} (${focusedSeat.status.displayName})';
    }
    return 'Chạm ghế trống để chọn';
  }

  Widget _buildFocusedSeatCard(CinemaSeat seat) {
    final matchesFilter = !widget.controller.filterState.hasActiveFilter ||
        widget.controller.filterState.matches(seat);

    final Color accentColor;
    final Color cardBgColor;
    switch (seat.type) {
      case SeatType.vip:
        accentColor = const Color(0xFFD97706);
        cardBgColor = const Color(0xFFFFFBEB);
        break;
      case SeatType.couple:
        accentColor = const Color(0xFFE11D48);
        cardBgColor = const Color(0xFFFFF1F2);
        break;
      case SeatType.standard:
        accentColor = const Color(0xFF2563EB);
        cardBgColor = const Color(0xFFEFF6FF);
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accentColor.withValues(alpha: 0.45), width: 1.3),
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
                  color: accentColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'GHẾ ${seat.id}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${seat.type.displayName} • ${seat.wing.label}',
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _buildStatusBadge(seat.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Hàng ${seat.row}, Cột ${seat.column} (${seat.zone.shortTitle}) • Giá vé: ${CinemaMapController.formatPrice(seat.price)}\n'
            '${seat.viewNote}',
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 11.5,
              height: 1.38,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (!matchesFilter) ...[
            const SizedBox(height: 4),
            const Text(
              '⚠ Lưu ý: Ghế này hiện không nằm trong điều kiện lọc đang áp dụng.',
              style: TextStyle(
                color: Color(0xFFB45309),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton.icon(
                onPressed: () => widget.onLocateSeat(seat),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0F172A),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                icon: const Icon(
                  Icons.my_location_rounded,
                  size: 15,
                  color: Color(0xFFD97706),
                ),
                label: const Text(
                  'Định vị trên Canvas',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
              if (seat.isSelectable)
                FilledButton.icon(
                  onPressed: () {
                    widget.controller.toggleSeatSelectionById(seat.id);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: seat.isSelected
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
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
                        fontSize: 11.5, fontWeight: FontWeight.w700),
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
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFFFFBEB) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighlighted
              ? const Color(0xFFF59E0B)
              : const Color(0xFFE2E8F0),
          width: isHighlighted ? 1.5 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: () => widget.onLocateSeat(seat),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(8),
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
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          seat.type.displayName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 12.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!matchesFilter) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Ngoài bộ lọc',
                            style: TextStyle(
                              color: Color(0xFFB45309),
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${seat.zone.shortTitle} • ${seat.wing.label}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              CinemaMapController.formatPrice(seat.price),
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            IconButton(
              tooltip: 'Định vị ghế ${seat.id} trên Canvas',
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.my_location_rounded,
                size: 18,
                color: Color(0xFF2563EB),
              ),
              onPressed: () => widget.onLocateSeat(seat),
            ),
            IconButton(
              tooltip: 'Xóa ghế ${seat.id} khỏi danh sách chọn',
              visualDensity: VisualDensity.compact,
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 19,
                color: Color(0xFFDC2626),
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
        bg = const Color(0xFFDBEAFE);
        fg = const Color(0xFF1D4ED8);
        break;
      case SeatStatus.selected:
        bg = const Color(0xFFD1FAE5);
        fg = const Color(0xFF047857);
        break;
      case SeatStatus.booked:
        bg = const Color(0xFFE2E8F0);
        fg = const Color(0xFF475569);
        break;
      case SeatStatus.locked:
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFB91C1C);
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: fg,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
