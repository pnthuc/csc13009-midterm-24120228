import 'package:flutter/material.dart';
import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';

/// Thanh công cụ Tìm kiếm và Bộ lọc đa tiêu chí (Khu vực, Loại ghế, Trạng thái).
/// Hiển thị rõ các điều kiện lọc đang áp dụng, số lượng kết quả và nút Xóa bộ lọc.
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
  bool _showFilterChips = false;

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

    // Đồng bộ text controller khi người dùng bấm nút Xóa bộ lọc
    if (filter.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
      _searchController.clear();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xEB0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: filter.hasActiveFilter
              ? const Color(0xFF38BDF8)
              : const Color(0xFF1E293B),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dòng 1: Ô tìm kiếm mã ghế + nút bật/tắt bảng lọc + nút chế độ Làm mờ / Ẩn
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: TextField(
                    controller: _searchController,
                    onChanged: widget.controller.setSearchQuery,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'Tìm mã ghế (VD: E08, J05) hoặc hàng (A..K)...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12.5,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: Color(0xFF38BDF8),
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.close_rounded,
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
                      fillColor: const Color(0xFF1E293B),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Nút mở/đóng bộ lọc tiêu chí
              FilledButton.tonalIcon(
                onPressed: () =>
                    setState(() => _showFilterChips = !_showFilterChips),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      (_showFilterChips || filter.hasActiveFilter)
                          ? const Color(0xFF0284C7)
                          : const Color(0xFF1E293B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.tune_rounded, size: 16),
                label: Text(
                  filter.hasActiveFilter
                      ? 'Bộ lọc (${filter.activeFilterLabels.length})'
                      : 'Bộ lọc',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (filter.hasActiveFilter) ...[
                const SizedBox(width: 6),
                Tooltip(
                  message: widget.controller.hideFilteredOutSeats
                      ? 'Đang ẩn ghế không khớp (Bấm để chuyển sang Làm mờ)'
                      : 'Đang làm mờ ghế không khớp (Bấm để chuyển sang Ẩn)',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: widget.controller.toggleHideFilteredOutSeats,
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.controller.hideFilteredOutSeats
                                ? Icons.visibility_off_outlined
                                : Icons.blur_on_rounded,
                            size: 16,
                            color: const Color(0xFF38BDF8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.controller.hideFilteredOutSeats
                                ? 'Ẩn'
                                : 'Làm mờ',
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

          // Dòng 2: Các chip chọn tiêu chí lọc (Khu vực, Loại ghế, Trạng thái)
          if (_showFilterChips) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Text(
                    'Khu vực:',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  ...CinemaZone.values.map((zone) {
                    final selected = filter.selectedZone == zone;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        selected: selected,
                        label: Text(zone.shortTitle),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          color: selected
                              ? Colors.white
                              : const Color(0xFFCBD5E1),
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        selectedColor: const Color(0xFF0284C7),
                        backgroundColor: const Color(0xFF1E293B),
                        checkmarkColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        onSelected: (val) => widget.controller
                            .setZoneFilter(val ? zone : null),
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  const Text(
                    'Trạng thái:',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  ...SeatStatus.values.map((st) {
                    final selected = filter.selectedStatus == st;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        selected: selected,
                        label: Text(st.displayName),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          color: selected
                              ? Colors.white
                              : const Color(0xFFCBD5E1),
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        selectedColor: const Color(0xFF059669),
                        backgroundColor: const Color(0xFF1E293B),
                        checkmarkColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        onSelected: (val) => widget.controller
                            .setStatusFilter(val ? st : null),
                      ),
                    );
                  }),
                  const SizedBox(width: 8),
                  const Text(
                    'Loại ghế:',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  ...SeatType.values.map((tp) {
                    final selected = filter.selectedType == tp;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        selected: selected,
                        label: Text(tp.shortName),
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          color: selected
                              ? Colors.white
                              : const Color(0xFFCBD5E1),
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        selectedColor: const Color(0xFFD97706),
                        backgroundColor: const Color(0xFF1E293B),
                        checkmarkColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                        onSelected: (val) => widget.controller
                            .setTypeFilter(val ? tp : null),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],

          // Dòng 3: Hiển thị kết quả lọc/tìm kiếm đang áp dụng & nút Xóa điều kiện
          if (filter.hasActiveFilter) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: matchingCount == 0
                    ? const Color(0x33EF4444)
                    : const Color(0x2238BDF8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: matchingCount == 0
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF0284C7),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    matchingCount == 0
                        ? Icons.warning_amber_rounded
                        : Icons.filter_alt_rounded,
                    size: 16,
                    color: matchingCount == 0
                        ? const Color(0xFFF87171)
                        : const Color(0xFF38BDF8),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      matchingCount == 0
                          ? 'Không tìm thấy ghế nào phù hợp với điều kiện (${filter.activeFilterLabels.join(" • ")}).'
                          : 'Đang lọc: ${filter.activeFilterLabels.join(" • ")} — Khớp $matchingCount/$totalCount ghế',
                      style: TextStyle(
                        color: matchingCount == 0
                            ? const Color(0xFFFECACA)
                            : const Color(0xFFE0F2FE),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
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
                        foregroundColor: const Color(0xFFFACC15),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 26),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.my_location_rounded, size: 14),
                      label: Text(
                        'Định vị ${widget.controller.matchingSeats.first.id}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  TextButton.icon(
                    onPressed: () {
                      _searchController.clear();
                      widget.controller.clearFilters();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF38BDF8),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 26),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.filter_alt_off_rounded, size: 14),
                    label: const Text(
                      'Xóa lọc',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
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
}
