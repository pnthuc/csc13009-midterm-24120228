import 'seat_model.dart';

/// Lưu trữ trạng thái bộ lọc và tìm kiếm hiện tại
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

  /// Kiểm tra một ghế có thỏa mãn điều kiện lọc/tìm kiếm hiện tại không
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
      final matchZone = seat.zone.shortTitle.toUpperCase().contains(q);
      if (!matchId && !matchRow && !matchType && !matchZone) {
        return false;
      }
    }
    return true;
  }

  /// Mô tả ngắn gọn các điều kiện lọc đang áp dụng để hiển thị trên UI
  List<String> get activeFilterLabels {
    final labels = <String>[];
    if (selectedZone != null) {
      labels.add('Khu: ${selectedZone!.shortTitle}');
    }
    if (selectedType != null) {
      labels.add('Loại: ${selectedType!.shortName}');
    }
    if (selectedStatus != null) {
      labels.add('Trạng thái: ${selectedStatus!.displayName}');
    }
    if (searchQuery.trim().isNotEmpty) {
      labels.add('Từ khóa: "${searchQuery.trim()}"');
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
