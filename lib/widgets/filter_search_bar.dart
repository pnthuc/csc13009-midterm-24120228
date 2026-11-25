import 'package:material_ui/material_ui.dart';
import '../controllers/cinema_map_controller.dart';
import '../theme/app_theme.dart';

/// Ô tìm kiếm mã ghế kiểu `TextInput` của Meta Astryx (chỉ mở khi bấm nút Tìm kiếm).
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
    final tokens = AstryxTokens.of(context);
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
      padding: EdgeInsets.fromLTRB(
        12,
        isLandscape ? 4 : 8,
        12,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showSearchInput)
            SizedBox(
              height: isLandscape ? 36 : 40,
              child: TextField(
                controller: _searchController,
                autofocus: widget.isSearchVisible && filter.searchQuery.isEmpty,
                onChanged: (v) {
                  c.setSearchQuery(v);
                  setState(() {});
                },
                textCapitalization: TextCapitalization.characters,
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: 'Tìm mã ghế hoặc hàng (VD: E08, J)',
                  hintStyle: TextStyle(
                    color: tokens.textDisabled,
                    fontSize: 13.5,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: tokens.textSecondary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Xóa từ khóa',
                          icon: Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: tokens.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            c.setSearchQuery('');
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: tokens.backgroundSurface,
                  contentPadding: EdgeInsets.zero,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(tokens.radiusElement),
                    borderSide: BorderSide(color: tokens.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(tokens.radiusElement),
                    borderSide: BorderSide(color: tokens.accent, width: 2),
                  ),
                ),
              ),
            ),
          if (filter.hasActiveFilter)
            Padding(
              padding: EdgeInsets.only(top: showSearchInput ? 6 : 0),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: matchingCount == 0
                      ? tokens.errorTone.bg
                      : tokens.infoTone.bg,
                  borderRadius: BorderRadius.circular(tokens.radiusElement),
                  border: Border.all(
                    color: (matchingCount == 0
                            ? tokens.errorTone.border
                            : tokens.infoTone.border)
                        .withValues(alpha: 0.55),
                  ),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      matchingCount == 0
                          ? 'Không tìm thấy ghế phù hợp'
                          : '$matchingCount / $totalCount ghế',
                      style: TextStyle(
                          color: tokens.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                    for (final label in [
                      if (filter.selectedZone != null)
                        filter.selectedZone!.shortTitle.split(' (').first,
                      if (filter.selectedType != null)
                        filter.selectedType!.shortName,
                      if (filter.selectedStatus != null)
                        filter.selectedStatus!.displayName,
                    ])
                      Text(label,
                          style: TextStyle(
                              color: tokens.textSecondary, fontSize: 12)),
                    _BannerAction(
                      label: c.hideFilteredOutSeats
                          ? 'Hiện ghế khác'
                          : 'Ẩn ghế khác',
                      color: tokens.textPrimary,
                      onTap: c.toggleHideFilteredOutSeats,
                    ),
                    _BannerAction(
                      label: 'Xóa lọc',
                      color: tokens.textSecondary,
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
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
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
