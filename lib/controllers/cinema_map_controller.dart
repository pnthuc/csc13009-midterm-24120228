import 'dart:math' as math;
import 'package:flutter/widgets.dart';

import '../data/mock_cinema_data.dart';
import '../models/filter_state.dart';
import '../models/seat_model.dart';

/// Lớp quản lý trạng thái trung tâm (Single Source of Truth) tách biệt hoàn toàn với lớp vẽ.
/// Đồng bộ thống nhất giữa Canvas, Bộ lọc/Tìm kiếm và Expandable Bottom Sheet.
class CinemaMapController extends ChangeNotifier {
  final List<CinemaSeat> _seats = MockCinemaData.generateSeats();
  late final Map<String, CinemaSeat> _seatById = {
    for (final seat in _seats) seat.id: seat,
  };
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

  // Lưu trạng thái cử chỉ Pan / Pinch-to-Zoom
  double _gestureStartScale = 1.0;
  Offset _lastFocalScreen = Offset.zero;

  // Trạng thái bộ lọc và tìm kiếm
  SeatFilterState _filterState = const SeatFilterState();
  bool _hideFilteredOutSeats = false; // false = làm mờ, true = ẩn hẳn

  // Đối tượng đang được xem chi tiết (chạm gần nhất) và đối tượng được định vị (Spotlight)
  CinemaSeat? _focusedSeat;
  String? _highlightedSeatId;

  // Danh sách ID ghế đang chọn (giữ thứ tự chọn, cam kết không bao giờ trùng lặp)
  final List<String> _selectedSeatIds = [];

  // Notifier phụ chỉ phát tín hiệu khi dữ liệu UI (ghế chọn, bộ lọc, tiêu điểm) thay đổi,
  // giúp cây Widget bên ngoài không bị dựng lại ở mỗi khung hình Pan/Zoom 60-120fps.
  final ChangeNotifier _uiNotifier = ChangeNotifier();

  // Getters
  late final List<CinemaSeat> seats = List.unmodifiable(_seats);
  Listenable get uiListenable => _uiNotifier;

  void _notifyUiAndCanvas() {
    _uiNotifier.notifyListeners();
    notifyListeners();
  }

  @override
  void dispose() {
    _uiNotifier.dispose();
    super.dispose();
  }
  double get scale => _scale;
  Offset get panOffset => _panOffset;
  Size get viewportSize => _viewportSize;
  SeatFilterState get filterState => _filterState;
  bool get hideFilteredOutSeats => _hideFilteredOutSeats;
  CinemaSeat? get focusedSeat => _focusedSeat;
  String? get highlightedSeatId => _highlightedSeatId;

  /// Tra cứu nhanh đối tượng ghế theo mã ID với độ phức tạp O(1)
  CinemaSeat? getSeatById(String id) => _seatById[id];

  /// Danh sách các đối tượng ghế đang được chọn (đồng bộ 2 chiều, không trùng lặp)
  List<CinemaSeat> get selectedSeats {
    return _selectedSeatIds
        .map((id) => _seatById[id])
        .whereType<CinemaSeat>()
        .where((seat) => seat.isSelected)
        .toList(growable: false);
  }

  /// Đặt vé giả lập trong phiên cho các ghế đang chọn
  List<String> bookSelectedSeats() {
    final seatsToBook = selectedSeats;
    if (seatsToBook.isEmpty) return const [];
    for (final seat in seatsToBook) {
      seat.status = SeatStatus.booked;
    }
    _selectedSeatIds.clear();
    _focusedSeat = null;
    _highlightedSeatId = null;
    _notifyUiAndCanvas();
    return [for (final seat in seatsToBook) seat.id];
  }

  /// Tổng giá vé giả lập của các ghế đang chọn (VNĐ)
  int get totalSelectedPrice =>
      selectedSeats.fold(0, (sum, seat) => sum + seat.price);

  /// Danh sách các ghế thỏa mãn bộ lọc/tìm kiếm hiện tại
  List<CinemaSeat> get matchingSeats =>
      _seats.where((s) => _filterState.matches(s)).toList(growable: false);

  /// Số lượng ghế khớp điều kiện lọc hiện tại
  int get matchingSeatCount =>
      _seats.where((s) => _filterState.matches(s)).length;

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
    final safeScale =
        (_scale <= 0 || _scale.isNaN || _scale.isInfinite) ? 1.0 : _scale;
    return Offset(
      (screenPoint.dx - _panOffset.dx) / safeScale,
      (screenPoint.dy - _panOffset.dy) / safeScale,
    );
  }

  /// Chuyển đổi hình chữ nhật từ World Coordinates sang Screen Coordinates
  Rect worldRectToScreenRect(Rect worldRect) {
    final topLeft = worldToScreen(worldRect.topLeft);
    final bottomRight = worldToScreen(worldRect.bottomRight);
    return Rect.fromPoints(topLeft, bottomRight);
  }

  /// Chuyển đổi hình chữ nhật từ Screen Coordinates sang World Coordinates
  Rect screenRectToWorldRect(Rect screenRect) {
    final topLeft = screenToWorld(screenRect.topLeft);
    final bottomRight = screenToWorld(screenRect.bottomRight);
    return Rect.fromPoints(topLeft, bottomRight);
  }

  // ===========================================================================
  // 2. KHỞI TẠO KHUNG NHÌN & GIỮ TRẠNG THÁI KHI XOAY MÀN HÌNH
  // ===========================================================================

  /// Cập nhật kích thước vùng hiển thị Canvas.
  /// Khi xoay màn hình (Portrait <-> Landscape), giữ nguyên tâm bản đồ đang nhìn
  /// và bảo toàn danh sách ghế đang chọn cùng bộ lọc.
  void updateViewportSize(Size newSize) {
    if (newSize.width <= 0 ||
        newSize.height <= 0 ||
        newSize.width.isNaN ||
        newSize.height.isNaN) {
      return;
    }

    if (!_hasInitializedViewport) {
      _viewportSize = newSize;
      _hasInitializedViewport = true;
      final defaultTransform = computeDefaultTransform();
      _scale = defaultTransform.$1;
      _panOffset = defaultTransform.$2;
      return;
    }

    if ((_viewportSize.width - newSize.width).abs() < 0.5 &&
        (_viewportSize.height - newSize.height).abs() < 0.5) {
      return;
    }

    final oldFit = computeDefaultTransform();
    final wasFitted = (_scale - oldFit.$1).abs() < 1e-6 &&
        (_panOffset - oldFit.$2).distance < 0.5;
    if (wasFitted) {
      _viewportSize = newSize;
      final nextFit = computeDefaultTransform();
      _scale = nextFit.$1;
      _panOffset = nextFit.$2;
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

    const paddingX = 6.0;
    const paddingY = 6.0;
    final availW = math.max(1.0, targetSize.width - paddingX * 2);
    final availH = math.max(1.0, targetSize.height - paddingY * 2);

    final scaleX = availW / MockCinemaData.worldWidth;
    final scaleY = availH / MockCinemaData.worldHeight;
    final fitScale = math.min(maxScale, math.min(scaleX, scaleY));

    final mapScreenW = MockCinemaData.worldWidth * fitScale;
    final mapScreenH = MockCinemaData.worldHeight * fitScale;

    final offsetX = (targetSize.width - mapScreenW) / 2.0;
    final offsetY = (targetSize.height - mapScreenH) / 2.0;

    return (fitScale, Offset(offsetX, offsetY));
  }

  double get _minimumScale => math.min(minScale, computeDefaultTransform().$1);

  /// Đặt lại góc nhìn về vị trí và tỷ lệ mặc định.
  /// Bảo toàn nguyên vẹn bộ lọc và danh sách đối tượng đang chọn (Mục 2.2).
  void resetViewToDefault() {
    _highlightedSeatId = null;
    _focusedSeat = null;
    final defaultTransform = computeDefaultTransform();
    _scale = defaultTransform.$1;
    _panOffset = defaultTransform.$2;
    _notifyUiAndCanvas();
  }

  /// Giới hạn phạm vi dịch chuyển (Pan Boundary Clamping) để sơ đồ không bị kéo hoàn toàn ra khỏi màn hình
  Offset clampPanOffset(Offset candidateOffset, double currentScale,
      [Size? size]) {
    final vp = size ?? _viewportSize;
    if (vp.width <= 0 || vp.height <= 0) return candidateOffset;

    final mapW = MockCinemaData.worldWidth * currentScale;
    final mapH = MockCinemaData.worldHeight * currentScale;

    // Luôn giữ ít nhất một phần bản đồ (35% khung nhìn hoặc 160-180px) nằm trong màn hình
    final marginX = math.min(vp.width * 0.35, 180.0);
    final marginY = math.min(vp.height * 0.35, 160.0);

    final minX = marginX - mapW;
    final maxX = vp.width - marginX;
    final minY = marginY - mapH;
    final maxY = vp.height - marginY;

    final safeDx = candidateOffset.dx.isNaN ? 0.0 : candidateOffset.dx;
    final safeDy = candidateOffset.dy.isNaN ? 0.0 : candidateOffset.dy;

    return Offset(
      safeDx.clamp(math.min(minX, maxX), math.max(minX, maxX)),
      safeDy.clamp(math.min(minY, maxY), math.max(minY, maxY)),
    );
  }

  // ===========================================================================
  // 3. XỬ LÝ CỬ CHỈ PAN & PINCH-TO-ZOOM QUANH TÂM HAI NGÓN TAY
  // ===========================================================================

  /// Bắt đầu cử chỉ kéo 1 ngón (Pan) hoặc thu phóng 2 ngón (Pinch-to-Zoom)
  void onScaleStart(Offset focalPointScreen) {
    _gestureStartScale = _scale;
    _lastFocalScreen = focalPointScreen;
  }

  /// Cập nhật liên tục khi Pan hoặc Pinch-to-Zoom quanh tâm hai ngón tay
  void onScaleUpdate({
    required Offset focalPointScreen,
    required double scaleFactor,
  }) {
    if (scaleFactor <= 0 || scaleFactor.isNaN || scaleFactor.isInfinite) {
      return;
    }

    final focalWorld = screenToWorld(_lastFocalScreen);
    _lastFocalScreen = focalPointScreen;

    final newScale =
        (_gestureStartScale * scaleFactor).clamp(_minimumScale, maxScale);

    final rawPanOffset = Offset(
      focalPointScreen.dx - focalWorld.dx * newScale,
      focalPointScreen.dy - focalWorld.dy * newScale,
    );

    final clampedOffset = clampPanOffset(rawPanOffset, newScale);

    if ((_scale - newScale).abs() > 1e-6 ||
        (_panOffset - clampedOffset).distanceSquared > 1e-5) {
      _scale = newScale;
      _panOffset = clampedOffset;
      notifyListeners();
    }
  }

  /// Thu phóng bằng nút bấm (+/-) hoặc con lăn chuột quanh một điểm tâm trên màn hình
  void zoomByFactor(double factor, {Offset? focalScreen}) {
    if (factor <= 0 || factor.isNaN || factor.isInfinite) return;

    final centerScreen = focalScreen ??
        Offset(_viewportSize.width / 2.0, _viewportSize.height / 2.0);
    final focalWorld = screenToWorld(centerScreen);
    final newScale = (_scale * factor).clamp(_minimumScale, maxScale);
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
    if (scale <= 0 || scale.isNaN || scale.isInfinite) return;
    final clampedScale = scale.clamp(_minimumScale, maxScale);
    _scale = clampedScale;
    _panOffset = clampPanOffset(panOffset, clampedScale);
    notifyListeners();
  }

  // ===========================================================================
  // 4. TAP / HIT-TESTING CHÍNH XÁC SAU PAN & ZOOM
  // ===========================================================================

  /// Kiểm tra điểm chạm trên màn hình (Screen Coordinates) có trúng đối tượng ghế nào không.
  CinemaSeat? hitTestAtScreenPoint(
    Offset screenPoint, {
    bool respectVisibility = true,
  }) {
    final worldPoint = screenToWorld(screenPoint);
    return hitTestAtWorldPoint(
      worldPoint,
      respectVisibility: respectVisibility,
    );
  }

  /// Kiểm tra điểm trong hệ tọa độ bản đồ (World Coordinates) khớp với `worldRRect`.
  CinemaSeat? hitTestAtWorldPoint(
    Offset worldPoint, {
    bool respectVisibility = true,
  }) {
    final checkHidden = respectVisibility &&
        _hideFilteredOutSeats &&
        _filterState.hasActiveFilter;

    for (int i = _seats.length - 1; i >= 0; i--) {
      final seat = _seats[i];
      if (!seat.worldRect.contains(worldPoint)) continue;
      final keepVisibleAsJustSelected =
          seat.isSelected && seat.id == _focusedSeat?.id;
      if (checkHidden &&
          seat.id != _highlightedSeatId &&
          !keepVisibleAsJustSelected &&
          !_filterState.matches(seat)) {
        continue;
      }

      if (seat.worldRRect.contains(worldPoint)) {
        return seat;
      }
    }
    return null;
  }

  /// Xử lý khi người dùng chạm (Tap) vào vị trí screenPoint trên Canvas
  CinemaSeat? handleCanvasTap(Offset screenPoint) {
    final hitSeat = hitTestAtScreenPoint(
      screenPoint,
      respectVisibility: true,
    );
    _highlightedSeatId = null;

    if (hitSeat == null) {
      if (_focusedSeat != null) {
        _focusedSeat = null;
        _notifyUiAndCanvas();
      } else {
        notifyListeners();
      }
      return null;
    }

    _focusedSeat = hitSeat;

    if (!hitSeat.isSelectable) {
      _notifyUiAndCanvas();
      return hitSeat;
    }

    toggleSeatSelectionById(hitSeat.id);
    return hitSeat;
  }

  // ===========================================================================
  // 5. ĐỒNG BỘ HAI CHIỀU VỚI EXPANDABLE BOTTOM SHEET
  // ===========================================================================

  /// Chuyển đổi chọn / bỏ chọn một ghế theo mã ID (dùng chung cho cả Canvas và Bottom Sheet).
  bool toggleSeatSelectionById(String seatId) {
    final seat = _seatById[seatId];
    if (seat == null || !seat.isSelectable) return false;

    _focusedSeat = seat;
    final isNowSelected = seat.toggleSelection();
    if (isNowSelected) {
      if (!_selectedSeatIds.contains(seat.id)) {
        _selectedSeatIds.add(seat.id);
      }
    } else {
      _selectedSeatIds.remove(seat.id);
      if (_highlightedSeatId == seat.id) {
        _highlightedSeatId = null;
      }
    }

    _notifyUiAndCanvas();
    return isNowSelected;
  }

  /// Xóa (bỏ chọn) một ghế từ danh sách trong Bottom Sheet -> cập nhật ngay trên Canvas
  void removeSelectedSeatById(String seatId) {
    final seat = _seatById[seatId];
    if (seat == null) return;
    seat.deselect();
    _selectedSeatIds.remove(seatId);
    if (_highlightedSeatId == seatId) {
      _highlightedSeatId = null;
    }
    if (_focusedSeat?.id == seatId) {
      _focusedSeat = null;
    }
    _notifyUiAndCanvas();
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
    _focusedSeat = null;
    _notifyUiAndCanvas();
  }

  /// Tính toán độ dịch chuyển cần thiết nếu ghế đang nằm ngoài vùng hiển thị hiện tại;
  /// trả về `null` nếu ghế đã nằm trọn trong khung nhìn (giữ nguyên góc nhìn).
  Offset? computePanToRevealSeat(CinemaSeat seat) {
    if (_viewportSize.isEmpty) return null;
    final rect = worldRectToScreenRect(seat.worldRect);
    final viewport = Offset.zero & _viewportSize;
    if (viewport.contains(rect.topLeft) &&
        viewport.contains(rect.bottomRight)) {
      return null;
    }
    return clampPanOffset(
      _panOffset + viewport.center - rect.center,
      _scale,
    );
  }

  /// Làm nổi bật ghế trên Canvas; nếu `immediatePan = true` và ghế ở ngoài khung nhìn
  /// sẽ dịch chuyển ngay tới ghế (hoặc nhường cho AnimationController của màn hình khi `immediatePan = false`).
  Offset? highlightSeat(CinemaSeat seat, {bool immediatePan = true}) {
    _focusedSeat = seat;
    _highlightedSeatId = seat.id;
    final targetPan = computePanToRevealSeat(seat);
    if (immediatePan && targetPan != null) {
      _panOffset = targetPan;
    }
    _notifyUiAndCanvas();
    return targetPan;
  }

  void clearHighlight() {
    if (_highlightedSeatId != null) {
      _highlightedSeatId = null;
      _notifyUiAndCanvas();
    }
  }

  // ===========================================================================
  // 6. BỘ LỌC & TÌM KIẾM (FILTER & SEARCH)
  // ===========================================================================

  void setZoneFilter(CinemaZone? zone) {
    _highlightedSeatId = null;
    _focusedSeat = null;
    _filterState = _filterState.copyWith(
      selectedZone: zone,
      clearZone: zone == null,
    );
    _notifyUiAndCanvas();
  }

  void setTypeFilter(SeatType? type) {
    _highlightedSeatId = null;
    _focusedSeat = null;
    _filterState = _filterState.copyWith(
      selectedType: type,
      clearType: type == null,
    );
    _notifyUiAndCanvas();
  }

  void setStatusFilter(SeatStatus? status) {
    _highlightedSeatId = null;
    _focusedSeat = null;
    _filterState = _filterState.copyWith(
      selectedStatus: status,
      clearStatus: status == null,
    );
    _notifyUiAndCanvas();
  }

  void setSearchQuery(String query) {
    _highlightedSeatId = null;
    _focusedSeat = null;
    _filterState = _filterState.copyWith(searchQuery: query);
    _notifyUiAndCanvas();
  }

  void toggleHideFilteredOutSeats() {
    _highlightedSeatId = null;
    _focusedSeat = null;
    _hideFilteredOutSeats = !_hideFilteredOutSeats;
    _notifyUiAndCanvas();
  }

  /// Xóa toàn bộ điều kiện lọc/tìm kiếm để trở về trạng thái hiển thị đầy đủ
  void clearFilters() {
    _focusedSeat = null;
    _filterState = const SeatFilterState();
    _notifyUiAndCanvas();
  }

  static String formatPrice(int amount) {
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
}
