import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/mock_cinema_data.dart';
import '../models/filter_state.dart';
import '../models/seat_model.dart';

/// Lớp quản lý trạng thái trung tâm (State Management) tách biệt hoàn toàn với lớp vẽ.
/// Đồng bộ thống nhất giữa Canvas, Bộ lọc/Tìm kiếm và Expandable Bottom Sheet.
class CinemaMapController extends ChangeNotifier {
  final List<CinemaSeat> _seats = MockCinemaData.generateSeats();
  final List<ZoneBoundary> zoneBoundaries = MockCinemaData.getZoneBoundaries();
  final List<AuditoriumAisle> aisles = MockCinemaData.getAisles();

  // Giới hạn tỷ lệ thu phóng (Min / Max Scale)
  static const double minScale = 0.22;
  static const double maxScale = 2.80;

  // Trạng thái biến đổi tọa độ hiện tại
  double _scale = 0.5;
  Offset _panOffset = Offset.zero;
  Size _viewportSize = Size.zero;
  bool _hasInitializedViewport = false;

  // Lưu trạng thái lúc bắt đầu cử chỉ Pan/Pinch-to-Zoom
  double _gestureStartScale = 1.0;
  Offset _gestureStartFocalWorld = Offset.zero;

  // Trạng thái bộ lọc và tìm kiếm
  SeatFilterState _filterState = const SeatFilterState();
  bool _hideFilteredOutSeats = false; // false = làm mờ, true = ẩn hẳn

  // Đối tượng đang được xem chi tiết (chạm gần nhất) và đối tượng được định vị (Spotlight)
  CinemaSeat? _focusedSeat;
  String? _highlightedSeatId;
  String? _statusBannerMessage;

  // Danh sách ID ghế đang chọn (giữ thứ tự chọn)
  final List<String> _selectedSeatIds = [];

  // Getters
  List<CinemaSeat> get seats => List.unmodifiable(_seats);
  double get scale => _scale;
  Offset get panOffset => _panOffset;
  Size get viewportSize => _viewportSize;
  SeatFilterState get filterState => _filterState;
  bool get hideFilteredOutSeats => _hideFilteredOutSeats;
  CinemaSeat? get focusedSeat => _focusedSeat;
  String? get highlightedSeatId => _highlightedSeatId;
  String? get statusBannerMessage => _statusBannerMessage;

  /// Danh sách các đối tượng ghế đang được chọn (đồng bộ 2 chiều)
  List<CinemaSeat> get selectedSeats {
    final mapById = {for (final s in _seats) s.id: s};
    return _selectedSeatIds
        .map((id) => mapById[id])
        .whereType<CinemaSeat>()
        .toList();
  }

  /// Tổng giá vé giả lập của các ghế đang chọn (VNĐ)
  int get totalSelectedPrice =>
      selectedSeats.fold(0, (sum, seat) => sum + seat.price);

  /// Danh sách các ghế thỏa mãn bộ lọc/tìm kiếm hiện tại
  List<CinemaSeat> get matchingSeats =>
      _seats.where((s) => _filterState.matches(s)).toList();

  /// Số lượng ghế khớp điều kiện lọc hiện tại
  int get matchingSeatCount => matchingSeats.length;

  /// Thống kê số lượng ghế theo trạng thái
  Map<SeatStatus, int> get statusCounts {
    final counts = {
      for (final status in SeatStatus.values) status: 0,
    };
    for (final seat in _seats) {
      counts[seat.status] = (counts[seat.status] ?? 0) + 1;
    }
    return counts;
  }

  // ===========================================================================
  // 1. CHUYỂN ĐỔI TỌA ĐỘ (SCREEN COORDINATES <-> WORLD/CANVAS COORDINATES)
  // ===========================================================================

  /// Chuyển từ tọa độ bản đồ (World Coordinates) sang tọa độ màn hình (Screen Coordinates):
  /// P_screen = P_world * scale + panOffset
  Offset worldToScreen(Offset worldPoint) {
    return Offset(
      worldPoint.dx * _scale + _panOffset.dx,
      worldPoint.dy * _scale + _panOffset.dy,
    );
  }

  /// Chuyển từ tọa độ màn hình (Screen Coordinates) sang tọa độ bản đồ (World Coordinates):
  /// P_world = (P_screen - panOffset) / scale
  Offset screenToWorld(Offset screenPoint) {
    return Offset(
      (screenPoint.dx - _panOffset.dx) / _scale,
      (screenPoint.dy - _panOffset.dy) / _scale,
    );
  }

  // ===========================================================================
  // 2. KHỞI TẠO KHUNG NHÌN & GIỮ TRẠNG THÁI KHI XOAY MÀN HÌNH
  // ===========================================================================

  /// Cập nhật kích thước vùng hiển thị Canvas.
  /// Khi xoay màn hình (Portrait <-> Landscape), giữ nguyên tâm bản đồ đang nhìn
  /// và bảo toàn danh sách ghế đang chọn cùng bộ lọc.
  void updateViewportSize(Size newSize) {
    if (newSize.width <= 0 || newSize.height <= 0) return;

    if (!_hasInitializedViewport) {
      _viewportSize = newSize;
      _hasInitializedViewport = true;
      final defaultTransform = computeDefaultTransform(newSize);
      _scale = defaultTransform.$1;
      _panOffset = defaultTransform.$2;
      return;
    }

    if ((_viewportSize.width - newSize.width).abs() < 0.5 &&
        (_viewportSize.height - newSize.height).abs() < 0.5) {
      return;
    }

    // Tính điểm tâm bản đồ (World) trước khi xoay màn hình
    final oldCenterScreen =
        Offset(_viewportSize.width / 2.0, _viewportSize.height / 2.0);
    final centerWorld = screenToWorld(oldCenterScreen);

    _viewportSize = newSize;

    // Đặt lại panOffset sao cho điểm centerWorld vẫn nằm ở tâm màn hình mới
    final newCenterScreen = Offset(newSize.width / 2.0, newSize.height / 2.0);
    final rawOffset = Offset(
      newCenterScreen.dx - centerWorld.dx * _scale,
      newCenterScreen.dy - centerWorld.dy * _scale,
    );
    _panOffset = clampPanOffset(rawOffset, _scale, newSize);
  }

  /// Tính tỷ lệ thu phóng và độ dịch chuyển mặc định để toàn bộ sơ đồ vừa khít khung nhìn
  (double scale, Offset panOffset) computeDefaultTransform([Size? size]) {
    final targetSize = size ?? _viewportSize;
    if (targetSize.width <= 0 || targetSize.height <= 0) {
      return (0.5, Offset.zero);
    }

    const paddingX = 24.0;
    const paddingY = 24.0;
    final availW = math.max(100.0, targetSize.width - paddingX * 2);
    final availH = math.max(100.0, targetSize.height - paddingY * 2);

    final scaleX = availW / MockCinemaData.worldWidth;
    final scaleY = availH / MockCinemaData.worldHeight;
    final fitScale =
        math.min(scaleX, scaleY).clamp(minScale, maxScale);

    final mapScreenW = MockCinemaData.worldWidth * fitScale;
    final mapScreenH = MockCinemaData.worldHeight * fitScale;

    final offsetX = (targetSize.width - mapScreenW) / 2.0;
    final offsetY = (targetSize.height - mapScreenH) / 2.0;

    return (fitScale, Offset(offsetX, offsetY));
  }

  /// Giới hạn phạm vi dịch chuyển (Pan Boundary Clamping) để sơ đồ không bị kéo hoàn toàn ra khỏi màn hình
  Offset clampPanOffset(Offset candidateOffset, double currentScale,
      [Size? size]) {
    final vp = size ?? _viewportSize;
    if (vp.width <= 0 || vp.height <= 0) return candidateOffset;

    final mapW = MockCinemaData.worldWidth * currentScale;
    final mapH = MockCinemaData.worldHeight * currentScale;

    // Luôn giữ ít nhất một phần bản đồ (30% khung nhìn hoặc 160px) nằm trong màn hình
    final marginX = math.min(vp.width * 0.35, 180.0);
    final marginY = math.min(vp.height * 0.35, 160.0);

    final minX = marginX - mapW;
    final maxX = vp.width - marginX;
    final minY = marginY - mapH;
    final maxY = vp.height - marginY;

    return Offset(
      candidateOffset.dx.clamp(math.min(minX, maxX), math.max(minX, maxX)),
      candidateOffset.dy.clamp(math.min(minY, maxY), math.max(minY, maxY)),
    );
  }

  // ===========================================================================
  // 3. XỬ LÝ CỬ CHỈ PAN & PINCH-TO-ZOOM QUANH TÂM HAI NGÓN TAY
  // ===========================================================================

  /// Bắt đầu cử chỉ kéo 1 ngón (Pan) hoặc thu phóng 2 ngón (Pinch-to-Zoom)
  void onScaleStart(Offset focalPointScreen) {
    _gestureStartScale = _scale;
    _gestureStartFocalWorld = screenToWorld(focalPointScreen);
  }

  /// Cập nhật liên tục khi Pan hoặc Pinch-to-Zoom:
  /// - Tỷ lệ mới được giới hạn trong [minScale, maxScale]
  /// - Điểm bản đồ dưới tâm hai ngón tay (_gestureStartFocalWorld) luôn neo đúng tại focalPointScreen
  void onScaleUpdate({
    required Offset focalPointScreen,
    required double scaleFactor,
  }) {
    final newScale =
        (_gestureStartScale * scaleFactor).clamp(minScale, maxScale);

    // Giữ điểm _gestureStartFocalWorld nằm đúng dưới focalPointScreen hiện tại:
    // focalPointScreen = _gestureStartFocalWorld * newScale + newPanOffset
    final rawPanOffset = Offset(
      focalPointScreen.dx - _gestureStartFocalWorld.dx * newScale,
      focalPointScreen.dy - _gestureStartFocalWorld.dy * newScale,
    );

    final clampedOffset = clampPanOffset(rawPanOffset, newScale);

    if ((_scale - newScale).abs() > 1e-5 ||
        (_panOffset - clampedOffset).distanceSquared > 1e-4) {
      _scale = newScale;
      _panOffset = clampedOffset;
      notifyListeners();
    }
  }

  /// Thu phóng bằng nút bấm (+/-) hoặc con lăn chuột quanh một điểm tâm trên màn hình
  void zoomByFactor(double factor, {Offset? focalScreen}) {
    final centerScreen = focalScreen ??
        Offset(_viewportSize.width / 2.0, _viewportSize.height / 2.0);
    final focalWorld = screenToWorld(centerScreen);
    final newScale = (_scale * factor).clamp(minScale, maxScale);
    final rawOffset = Offset(
      centerScreen.dx - focalWorld.dx * newScale,
      centerScreen.dy - focalWorld.dy * newScale,
    );
    _scale = newScale;
    _panOffset = clampPanOffset(rawOffset, newScale);
    notifyListeners();
  }

  /// Áp dụng trực tiếp transform từ AnimationController (dùng cho Reset View & Định vị ghế mượt mà)
  void applyTransform({
    required double scale,
    required Offset panOffset,
  }) {
    final clampedScale = scale.clamp(minScale, maxScale);
    _scale = clampedScale;
    _panOffset = clampPanOffset(panOffset, clampedScale);
    notifyListeners();
  }

  // ===========================================================================
  // 4. TAP / HIT-TESTING CHÍNH XÁC SAU PAN & ZOOM
  // ===========================================================================

  /// Kiểm tra điểm chạm trên màn hình (Screen Coordinates) có trúng đối tượng ghế nào không.
  /// Xét chính xác hình chữ nhật bo góc (RRect) của từng ghế trong hệ tọa độ World.
  CinemaSeat? hitTestAtScreenPoint(Offset screenPoint) {
    final worldPoint = screenToWorld(screenPoint);
    return hitTestAtWorldPoint(worldPoint);
  }

  /// Kiểm tra điểm trong hệ tọa độ bản đồ (World Coordinates)
  CinemaSeat? hitTestAtWorldPoint(Offset worldPoint) {
    // Duyệt ngược để ưu tiên lớp vẽ trên cùng nếu có giao nhau
    for (int i = _seats.length - 1; i >= 0; i--) {
      final seat = _seats[i];
      if (!seat.worldRect.contains(worldPoint)) continue;

      // Kiểm tra chính xác vùng bo góc (corner radius = 9.0) khi chạm gần biên góc đối tượng
      final rrect = RRect.fromRectAndCorners(
        seat.worldRect,
        topLeft: const Radius.circular(10),
        topRight: const Radius.circular(10),
        bottomLeft: const Radius.circular(6),
        bottomRight: const Radius.circular(6),
      );
      if (rrect.contains(worldPoint)) {
        return seat;
      }
    }
    return null;
  }

  /// Xử lý khi người dùng chạm (Tap) vào vị trí screenPoint trên Canvas
  CinemaSeat? handleCanvasTap(Offset screenPoint) {
    final hitSeat = hitTestAtScreenPoint(screenPoint);
    _highlightedSeatId = null;

    if (hitSeat == null) {
      _statusBannerMessage = null;
      notifyListeners();
      return null;
    }

    // Nếu ghế đang bị ẩn hoàn toàn do chế độ lọc "Ẩn ghế không khớp"
    if (_hideFilteredOutSeats &&
        _filterState.hasActiveFilter &&
        !_filterState.matches(hitSeat)) {
      return null;
    }

    _focusedSeat = hitSeat;

    // Kiểm tra trạng thái khả dụng của ghế
    if (hitSeat.status == SeatStatus.booked) {
      _statusBannerMessage =
          'Ghế ${hitSeat.id} (${hitSeat.type.shortName}) đã có khách đặt trước.';
      notifyListeners();
      return hitSeat;
    }

    if (hitSeat.status == SeatStatus.locked) {
      _statusBannerMessage =
          'Ghế ${hitSeat.id} đang tạm khóa hoặc bảo trì kỹ thuật.';
      notifyListeners();
      return hitSeat;
    }

    // Chuyển đổi trạng thái chọn / bỏ chọn và đồng bộ 2 chiều với danh sách chọn
    final isNowSelected = hitSeat.toggleSelection();
    if (isNowSelected) {
      if (!_selectedSeatIds.contains(hitSeat.id)) {
        _selectedSeatIds.add(hitSeat.id);
      }
      _statusBannerMessage =
          'Đã chọn ghế ${hitSeat.id} • ${_formatCurrency(hitSeat.price)}';
    } else {
      _selectedSeatIds.remove(hitSeat.id);
      _statusBannerMessage = 'Đã bỏ chọn ghế ${hitSeat.id}.';
    }

    notifyListeners();
    return hitSeat;
  }

  // ===========================================================================
  // 5. ĐỒNG BỘ HAI CHIỀU VỚI EXPANDABLE BOTTOM SHEET
  // ===========================================================================

  /// Xóa (bỏ chọn) một ghế từ danh sách trong Bottom Sheet -> cập nhật ngay trên Canvas
  void removeSelectedSeatById(String seatId) {
    final index = _seats.indexWhere((s) => s.id == seatId);
    if (index == -1) return;
    final seat = _seats[index];
    seat.deselect();
    _selectedSeatIds.remove(seatId);
    if (_highlightedSeatId == seatId) {
      _highlightedSeatId = null;
    }
    _statusBannerMessage = 'Đã xóa ghế $seatId khỏi danh sách lựa chọn.';
    notifyListeners();
  }

  /// Xóa toàn bộ danh sách ghế đang chọn
  void clearAllSelectedSeats() {
    for (final seat in _seats) {
      if (seat.isSelected) {
        seat.deselect();
      }
    }
    _selectedSeatIds.clear();
    _highlightedSeatId = null;
    _statusBannerMessage = 'Đã bỏ chọn tất cả ghế.';
    notifyListeners();
  }

  /// Chọn hoặc đặt ghế làm tâm điểm chú ý (Spotlight) từ Bottom Sheet
  /// và trả về (targetScale, targetPanOffset) để màn hình animate mượt tới vị trí ghế
  (double scale, Offset panOffset) focusAndHighlightSeat(CinemaSeat seat) {
    _focusedSeat = seat;
    _highlightedSeatId = seat.id;
    _statusBannerMessage =
        'Đang định vị ghế ${seat.id} (${seat.zone.shortTitle} • ${seat.wing.label})';
    notifyListeners();

    final targetScale = math.max(_scale, 1.15).clamp(minScale, maxScale);
    final seatCenterWorld = seat.worldRect.center;
    final viewportCenter = Offset(
      _viewportSize.width / 2.0,
      _viewportSize.height * 0.42, // Hơi dịch lên trên để không bị Bottom Sheet che
    );

    final rawOffset = Offset(
      viewportCenter.dx - seatCenterWorld.dx * targetScale,
      viewportCenter.dy - seatCenterWorld.dy * targetScale,
    );
    final clampedOffset = clampPanOffset(rawOffset, targetScale);
    return (targetScale, clampedOffset);
  }

  void clearHighlight() {
    if (_highlightedSeatId != null) {
      _highlightedSeatId = null;
      notifyListeners();
    }
  }

  // ===========================================================================
  // 6. BỘ LỌC & TÌM KIẾM (FILTER & SEARCH)
  // ===========================================================================

  void setZoneFilter(CinemaZone? zone) {
    _filterState = _filterState.copyWith(
      selectedZone: zone,
      clearZone: zone == null,
    );
    notifyListeners();
  }

  void setTypeFilter(SeatType? type) {
    _filterState = _filterState.copyWith(
      selectedType: type,
      clearType: type == null,
    );
    notifyListeners();
  }

  void setStatusFilter(SeatStatus? status) {
    _filterState = _filterState.copyWith(
      selectedStatus: status,
      clearStatus: status == null,
    );
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _filterState = _filterState.copyWith(searchQuery: query);
    notifyListeners();
  }

  void toggleHideFilteredOutSeats() {
    _hideFilteredOutSeats = !_hideFilteredOutSeats;
    notifyListeners();
  }

  /// Xóa toàn bộ điều kiện lọc/tìm kiếm để trở về trạng thái hiển thị đầy đủ
  /// (Vẫn giữ nguyên danh sách đối tượng đang chọn)
  void clearFilters() {
    _filterState = const SeatFilterState();
    _statusBannerMessage = null;
    notifyListeners();
  }

  static String _formatCurrency(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buffer.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${buffer.toString()} đ';
  }

  static String formatPrice(int amount) => _formatCurrency(amount);
}
