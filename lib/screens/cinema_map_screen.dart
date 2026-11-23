import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../painters/cinema_canvas_painter.dart';
import '../widgets/expandable_booking_sheet.dart';
import '../widgets/filter_search_bar.dart';
import '../widgets/map_floating_controls.dart';
import '../widgets/map_legend_bar.dart';

/// Màn hình chính của ứng dụng Sơ đồ phòng chiếu rạp phim tương tác (Interactive Spatial Map).
/// Bảo toàn toàn bộ trạng thái khi xoay màn hình (Portrait & Landscape).
class CinemaMapScreen extends StatefulWidget {
  const CinemaMapScreen({super.key});

  @override
  State<CinemaMapScreen> createState() => _CinemaMapScreenState();
}

class _CinemaMapScreenState extends State<CinemaMapScreen>
    with SingleTickerProviderStateMixin {
  late final CinemaMapController _controller;
  late final AnimationController _animController;

  double _animStartScale = 1.0;
  double _animEndScale = 1.0;
  Offset _animStartOffset = Offset.zero;
  Offset _animEndOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = CinemaMapController();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(_onAnimationTick);
  }

  void _onAnimationTick() {
    final t = Curves.easeOutCubic.transform(_animController.value);
    final currentScale =
        _animStartScale + (_animEndScale - _animStartScale) * t;
    final currentOffset =
        Offset.lerp(_animStartOffset, _animEndOffset, t) ?? _animEndOffset;
    _controller.applyTransform(
      scale: currentScale,
      panOffset: currentOffset,
    );
  }

  /// Chuyển động mượt từ góc nhìn hiện tại tới (targetScale, targetOffset)
  void _animateToTransform(double targetScale, Offset targetOffset) {
    _animController.stop();
    _animStartScale = _controller.scale;
    _animStartOffset = _controller.panOffset;
    _animEndScale = targetScale;
    _animEndOffset = targetOffset;
    _animController.forward(from: 0.0);
  }

  /// Reset View: Đưa sơ đồ về vị trí và tỷ lệ mặc định bằng hiệu ứng mượt
  /// (Không tự động xóa bộ lọc hoặc danh sách ghế đang chọn)
  void _handleResetView() {
    _controller.clearHighlight();
    final defaultTransform = _controller.computeDefaultTransform();
    _animateToTransform(defaultTransform.$1, defaultTransform.$2);
  }

  /// Định vị & làm nổi bật một ghế từ Bottom Sheet hoặc thanh tìm kiếm
  void _handleLocateSeat(CinemaSeat seat) {
    final targetTransform = _controller.focusAndHighlightSeat(seat);
    _animateToTransform(targetTransform.$1, targetTransform.$2);
  }

  @override
  void dispose() {
    _animController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060B14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        toolbarHeight: 50,
        titleSpacing: 14,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0x2238BDF8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF0284C7)),
              ),
              child: const Icon(
                Icons.theaters_rounded,
                color: Color(0xFF38BDF8),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'RẠP IMAX LASER 01 • SƠ ĐỒ ĐẶT VÉ TƯƠNG TÁC',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    '184 Ghế (Khu A Standard • Khu B VIP • Khu C Sweetbox)',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: TextButton.icon(
                  onPressed: _handleResetView,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFFACC15),
                    backgroundColor: const Color(0xFF1E293B),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.center_focus_strong_rounded, size: 16),
                  label: const Text(
                    'Reset View',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Column(
              children: [
                // 1. Thanh Tìm kiếm & Bộ lọc đa tiêu chí
                FilterSearchBar(
                  controller: _controller,
                  onQuickLocateSeat: _handleLocateSeat,
                ),

                // 2. Bảng chú thích (Legend) thu gọn/mở rộng
                MapLegendBar(controller: _controller),

                // 3. Khu vực Bản đồ tương tác vẽ trên 1 bề mặt Canvas duy nhất
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final viewportSize = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      _controller.updateViewportSize(viewportSize);

                      return Stack(
                        children: [
                          // Lớp tương tác cử chỉ Pan, Pinch-to-Zoom, Tap/Hit-testing & Cuộn chuột
                          Positioned.fill(
                            child: Listener(
                              onPointerSignal: (event) {
                                if (event is PointerScrollEvent) {
                                  _animController.stop();
                                  final factor =
                                      event.scrollDelta.dy < 0 ? 1.12 : 0.89;
                                  _controller.zoomByFactor(
                                    factor,
                                    focalScreen: event.localPosition,
                                  );
                                }
                              },
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTapUp: (details) {
                                  _animController.stop();
                                  _controller
                                      .handleCanvasTap(details.localPosition);
                                },
                                onScaleStart: (details) {
                                  _animController.stop();
                                  _controller
                                      .onScaleStart(details.localFocalPoint);
                                },
                                onScaleUpdate: (details) {
                                  _controller.onScaleUpdate(
                                    focalPointScreen: details.localFocalPoint,
                                    scaleFactor: details.scale,
                                  );
                                },
                                child: ClipRect(
                                  child: CustomPaint(
                                    size: viewportSize,
                                    painter: CinemaCanvasPainter(
                                      controller: _controller,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Thông báo phản hồi nhanh ở góc trên Canvas khi chạm chọn/khóa/đặt
                          if (_controller.statusBannerMessage != null)
                            Positioned(
                              top: 10,
                              left: 14,
                              right: 76,
                              child: IgnorePointer(
                                child: Align(
                                  alignment: Alignment.topLeft,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xEE0F172A),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: const Color(0xFF38BDF8),
                                      ),
                                    ),
                                    child: Text(
                                      _controller.statusBannerMessage!,
                                      style: const TextStyle(
                                        color: Color(0xFFE0F2FE),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // Cụm nút Phóng to / Thu nhỏ / Reset View bên phải
                          Positioned(
                            right: 12,
                            bottom: 14,
                            child: MapFloatingControls(
                              currentScale: _controller.scale,
                              onZoomIn: () {
                                _animController.stop();
                                _controller.zoomByFactor(1.22);
                              },
                              onZoomOut: () {
                                _animController.stop();
                                _controller.zoomByFactor(0.82);
                              },
                              onResetView: _handleResetView,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // 4. Expandable Bottom Sheet đồng bộ 2 chiều
                ExpandableBookingSheet(
                  controller: _controller,
                  onLocateSeat: _handleLocateSeat,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
