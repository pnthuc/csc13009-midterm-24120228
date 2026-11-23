import 'package:flutter/material.dart';
import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';

/// Thanh Tìm kiếm & Dải Chip Lọc nhanh (Giao diện Sáng hiện đại, tinh gọn).
class FilterSearchBar extends StatefulWidget {
  final CinemaMapController controller;
  final void Function(CinemaSeat seat)? onQuickLocateSeat;

  const FilterSearchBar({
    super.key,
    required this.controller,
    this.onQuickLocateSeat,
  });

  @override
  State<FilterSearchBar> createState() => _FilterSearchBarState();
}

class _FilterSearchBarState extends State<FilterSearchBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.controller.filterState.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = widget.controller.filterState;
    final matchingCount = widget.controller.matchingSeatCount;
    final totalCount = widget.controller.seats.length;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    if (filter.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
      _searchController.clear();
    }

    return Container(
      padding: EdgeInsets.fromLTRB(12, isLandscape ? 4 : 8, 12, isLandscape ? 4 : 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dòng 1: Ô tìm kiếm pill sáng + Dải chip lọc cuộn ngang trên cùng 1 hàng hoặc 2 hàng gọn
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: TextField(
                    controller: _searchController,
                    onChanged: widget.controller.setSearchQuery,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Tìm mã ghế (VD: E08, J05) hoặc hàng A..K...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 17,
                        color: Color(0xFF64748B),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.cancel_rounded,
                                size: 16,
                                color: Color(0xFF94A3B8),
                              ),
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                _searchController.clear();
                                widget.controller.setSearchQuery('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              if (filter.hasActiveFilter) ...[
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: widget.controller.toggleHideFilteredOutSeats,
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          widget.controller.hideFilteredOutSeats
                              ? Icons.visibility_off_outlined
                              : Icons.blur_on_rounded,
                          size: 15,
                          color: const Color(0xFF2563EB),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.controller.hideFilteredOutSeats
                              ? 'Đang ẩn'
                              : 'Làm mờ',
                          style: const TextStyle(
                            color: Color(0xFF1E293B),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: isLandscape ? 4 : 7),

          // Dòng 2: Dải Pill Chips lọc nhanh theo Khu vực & Trạng thái (giống Mockup)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPillChip(
                  label: 'Tất cả ($totalCount)',
                  isSelected: !filter.hasActiveFilter,
                  activeColor: const Color(0xFF0F172A),
                  onTap: () {
                    _searchController.clear();
                    widget.controller.clearFilters();
                  },
                ),
                const SizedBox(width: 6),
                _buildPillChip(
                  label: 'Khu A • Thường',
                  isSelected: filter.selectedZone == CinemaZone.frontStandard,
                  activeColor: const Color(0xFF2563EB),
                  onTap: () => widget.controller.setZoneFilter(
                    filter.selectedZone == CinemaZone.frontStandard
                        ? null
                        : CinemaZone.frontStandard,
                  ),
                ),
                const SizedBox(width: 6),
                _buildPillChip(
                  label: 'Khu B • VIP',
                  isSelected: filter.selectedZone == CinemaZone.centerVip,
                  activeColor: const Color(0xFFD97706),
                  onTap: () => widget.controller.setZoneFilter(
                    filter.selectedZone == CinemaZone.centerVip
                        ? null
                        : CinemaZone.centerVip,
                  ),
                ),
                const SizedBox(width: 6),
                _buildPillChip(
                  label: 'Khu C • Sweetbox',
                  isSelected: filter.selectedZone == CinemaZone.rearCouple,
                  activeColor: const Color(0xFFE11D48),
                  onTap: () => widget.controller.setZoneFilter(
                    filter.selectedZone == CinemaZone.rearCouple
                        ? null
                        : CinemaZone.rearCouple,
                  ),
                ),
                const SizedBox(width: 6),
                _buildPillChip(
                  label: 'Còn trống',
                  isSelected: filter.selectedStatus == SeatStatus.available,
                  activeColor: const Color(0xFF0284C7),
                  onTap: () => widget.controller.setStatusFilter(
                    filter.selectedStatus == SeatStatus.available
                        ? null
                        : SeatStatus.available,
                  ),
                ),
                const SizedBox(width: 6),
                _buildPillChip(
                  label: 'Đang chọn',
                  isSelected: filter.selectedStatus == SeatStatus.selected,
                  activeColor: const Color(0xFF059669),
                  onTap: () => widget.controller.setStatusFilter(
                    filter.selectedStatus == SeatStatus.selected
                        ? null
                        : SeatStatus.selected,
                  ),
                ),
                const SizedBox(width: 6),
                _buildPillChip(
                  label: 'Đã đặt',
                  isSelected: filter.selectedStatus == SeatStatus.booked,
                  activeColor: const Color(0xFF475569),
                  onTap: () => widget.controller.setStatusFilter(
                    filter.selectedStatus == SeatStatus.booked
                        ? null
                        : SeatStatus.booked,
                  ),
                ),
              ],
            ),
          ),

          // Dòng 3: Thanh trạng thái kết quả lọc (chỉ hiển thị khi có bộ lọc đang bật)
          if (filter.hasActiveFilter) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: matchingCount == 0
                    ? const Color(0xFFFEF2F2)
                    : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: matchingCount == 0
                      ? const Color(0xFFFCA5A5)
                      : const Color(0xFFBFDBFE),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    matchingCount == 0
                        ? Icons.error_outline_rounded
                        : Icons.filter_alt_outlined,
                    size: 15,
                    color: matchingCount == 0
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      matchingCount == 0
                          ? 'Không tìm thấy ghế phù hợp (${filter.activeFilterLabels.join(" • ")}).'
                          : '${filter.activeFilterLabels.join(" • ")} — Khớp $matchingCount/$totalCount ghế',
                      style: TextStyle(
                        color: matchingCount == 0
                            ? const Color(0xFFB91C1C)
                            : const Color(0xFF1E40AF),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (matchingCount == 1 &&
                      widget.onQuickLocateSeat != null) ...[
                    TextButton.icon(
                      onPressed: () => widget.onQuickLocateSeat!(
                        widget.controller.matchingSeats.first,
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFD97706),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 24),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.my_location_rounded, size: 13),
                      label: Text(
                        'Định vị ${widget.controller.matchingSeats.first.id}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      widget.controller.clearFilters();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 24),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Xóa lọc',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPillChip({
    required String label,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFCBD5E1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF334155),
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
