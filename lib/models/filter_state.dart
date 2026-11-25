import 'seat_model.dart';

/// Lưu trữ trạng thái bộ lọc đa tiêu chí và tìm kiếm từ khóa.
class SeatFilterState {
  final CinemaZone? selectedZone;
  final SeatType? selectedType;
  final SeatStatus? selectedStatus;
  final String searchQuery;

  const SeatFilterState({
    this.selectedZone,
    this.selectedType,
    this.selectedStatus,
    this.searchQuery = '',
  });

  bool get hasActiveFilter =>
      selectedZone != null ||
      selectedType != null ||
      selectedStatus != null ||
      searchQuery.trim().isNotEmpty;

  /// Kiểm tra có tiêu chí lọc theo thuộc tính (Khu vực / Loại / Trạng thái) đang bật hay không.
  bool get hasCriteriaFilter =>
      selectedZone != null || selectedType != null || selectedStatus != null;

  /// Kiểm tra một ghế có thỏa mãn điều kiện lọc/tìm kiếm hiện tại không.
  bool matches(CinemaSeat seat) {
    if (selectedZone != null && seat.zone != selectedZone) {
      return false;
    }
    if (selectedType != null && seat.type != selectedType) {
      return false;
    }
    if (selectedStatus != null && seat.status != selectedStatus) {
      return false;
    }
    final q = searchQuery.trim().toUpperCase();
    if (q.isNotEmpty) {
      final matchId = seat.id.toUpperCase().contains(q);
      final matchRow = seat.row.toUpperCase() == q;
      final matchType = seat.type.displayName.toUpperCase().contains(q) ||
          seat.type.shortName.toUpperCase().contains(q);
      final matchZone = seat.zone.shortTitle.toUpperCase().contains(q) ||
          seat.zone.sectionHeader.toUpperCase().contains(q);
      if (!matchId && !matchRow && !matchType && !matchZone) {
        return false;
      }
    }
    return true;
  }

  /// Danh sách nhãn mô tả ngắn gọn các điều kiện lọc đang áp dụng trên thanh kết quả.
  List<String> get activeFilterLabels {
    final labels = <String>[];
    if (selectedZone != null) {
      labels.add(selectedZone!.shortTitle.split(' (').first);
    }
    if (selectedType != null) {
      labels.add(selectedType!.shortName);
    }
    if (selectedStatus != null) {
      labels.add(selectedStatus!.displayName);
    }
    if (searchQuery.trim().isNotEmpty) {
      labels.add('"${searchQuery.trim().toUpperCase()}"');
    }
    return labels;
  }

  SeatFilterState copyWith({
    CinemaZone? selectedZone,
    bool clearZone = false,
    SeatType? selectedType,
    bool clearType = false,
    SeatStatus? selectedStatus,
    bool clearStatus = false,
    String? searchQuery,
  }) {
    return SeatFilterState(
      selectedZone: clearZone ? null : (selectedZone ?? this.selectedZone),
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedStatus:
          clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
