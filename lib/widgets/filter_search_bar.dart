import 'package:material_ui/material_ui.dart';
import '../controllers/cinema_map_controller.dart';
import '../theme/app_theme.dart';

/// Thanh tìm kiếm mã ghế & hiển thị tiêu chí lọc đang áp dụng.
class FilterSearchBar extends StatefulWidget {
  final CinemaMapController controller;
  final bool isSearchVisible;

  const FilterSearchBar({
    super.key,
    required this.controller,
    this.isSearchVisible = false,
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
  void didUpdateWidget(covariant FilterSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final query = widget.controller.filterState.searchQuery;
    if (_searchController.text != query) {
      _searchController.value = TextEditingValue(
        text: query,
        selection: TextSelection.collapsed(offset: query.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll() {
    _searchController.clear();
    widget.controller.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final filter = c.filterState;
    final matchingCount = c.matchingSeatCount;
    final totalCount = c.seats.length;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final showSearchInput =
        widget.isSearchVisible || filter.searchQuery.isNotEmpty;

    if (!showSearchInput && !filter.hasActiveFilter) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16, isLandscape ? 2 : 4, 16, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showSearchInput)
            SizedBox(
              height: isLandscape ? 36 : 38,
              child: TextField(
                controller: _searchController,
                autofocus: widget.isSearchVisible && filter.searchQuery.isEmpty,
                onChanged: (v) {
                  c.setSearchQuery(v);
                  setState(() {});
                },
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(
                  color: CinemaColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'Tìm mã ghế hoặc hàng (VD: E06, J)',
                  hintStyle: const TextStyle(
                    color: CinemaColors.textDisabled,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    size: 17,
                    color: CinemaColors.textSecondary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Xóa từ khóa',
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: CinemaColors.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            c.setSearchQuery('');
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: CinemaColors.backgroundSurface,
                  contentPadding: EdgeInsets.zero,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: CinemaColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(
                      color: CinemaColors.accent,
                      width: 1.3,
                    ),
                  ),
                ),
              ),
            ),
          if (filter.hasActiveFilter)
            Padding(
              padding: EdgeInsets.only(top: showSearchInput ? 5 : 0),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: matchingCount == 0
                      ? CinemaColors.lockedTone.bg
                      : CinemaColors.backgroundSurface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: matchingCount == 0
                        ? CinemaColors.lockedTone.border
                        : CinemaColors.border,
                  ),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      matchingCount == 0
                          ? 'Không tìm thấy ghế phù hợp'
                          : '$matchingCount / $totalCount ghế',
                      style: TextStyle(
                        color: matchingCount == 0
                            ? CinemaColors.lockedTone.text
                            : CinemaColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppTheme.tabular,
                      ),
                    ),
                    for (final label in filter.activeFilterLabels)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: CinemaColors.neutralTrack,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          label,
                          style: const TextStyle(
                            color: CinemaColors.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    _BannerAction(
                      label: c.hideFilteredOutSeats
                          ? 'Hiện ghế khác'
                          : 'Ẩn ghế khác',
                      color: CinemaColors.textPrimary,
                      onTap: c.toggleHideFilteredOutSeats,
                    ),
                    _BannerAction(
                      label: 'Xóa lọc',
                      color: CinemaColors.accent,
                      onTap: _clearAll,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BannerAction extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BannerAction({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(5),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
