import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../painters/cinema_canvas_painter.dart';
import '../widgets/expandable_booking_sheet.dart';
import '../widgets/filter_search_bar.dart';
import '../widgets/map_floating_controls.dart';
import '../widgets/map_legend_bar.dart';

/// Màn hình chính của ứng dụng Sơ đồ phòng chiếu rạp phim tương tác (Giao diện Sáng hiện đại).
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
  bool _isSearchVisible = false;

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

  void _animateToTransform(double targetScale, Offset targetOffset) {
    _animController.stop();
    _animStartScale = _controller.scale;
    _animStartOffset = _controller.panOffset;
    _animEndScale = targetScale;
    _animEndOffset = targetOffset;
    _animController.forward(from: 0.0);
  }

  void _handleResetView() {
    _controller.clearHighlight();
    final defaultTransform = _controller.computeDefaultTransform();
    _animateToTransform(defaultTransform.$1, defaultTransform.$2);
  }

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
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        toolbarHeight: isLandscape ? 40 : 50,
        titleSpacing: 12,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFE2E8F0),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6.5),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: const Icon(
                Icons.theaters_rounded,
                color: Color(0xFF2563EB),
                size: 17,
              ),
            ),
            const SizedBox(width: 9),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'RẠP IMAX LASER 01',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Text(
                    '19:30 • 2D Phụ đề • 184 Ghế',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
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
              final searchActive = _isSearchVisible ||
                  _controller.filterState.searchQuery.isNotEmpty;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: searchActive
                        ? 'Ẩn thanh tìm ghế'
                        : 'Tìm mã ghế nhanh',
                    onPressed: () {
                      setState(() {
                        _isSearchVisible = !_isSearchVisible;
                      });
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: searchActive
                          ? const Color(0xFFDBEAFE)
                          : const Color(0xFFF1F5F9),
                      foregroundColor: searchActive
                          ? const Color(0xFF1D4ED8)
                          : const Color(0xFF475569),
                      minimumSize: const Size(32, 32),
                      padding: const EdgeInsets.all(6),
                    ),
                    icon: Icon(
                      searchActive ? Icons.close_rounded : Icons.search_rounded,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: OutlinedButton.icon(
                      onPressed: _handleResetView,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2563EB),
                        backgroundColor: const Color(0xFFF8FAFC),
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        minimumSize: const Size(0, 32),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      icon: const Icon(Icons.center_focus_strong_rounded,
                          size: 14),
                      label: const Text(
                        'Reset View',
                        style: TextStyle(
                            fontSize: 11.2, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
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
                // 1. Dải Chip lọc nhanh & Ô tìm kiếm ẩn/hiện gọn kiểu MoMo/CGV
                FilterSearchBar(
                  controller: _controller,
                  isSearchVisible: _isSearchVisible,
                  onQuickLocateSeat: _handleLocateSeat,
                ),

                // 2. Dải chú thích (Legend) tinh gọn liền mạch với nền sơ đồ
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

                          // Thông báo phản hồi nhanh dạng Pill sáng nổi ở góc trên Canvas
                          if (_controller.statusBannerMessage != null)
                            Positioned(
                              top: 10,
                              left: 12,
                              right: 12,
                              child: IgnorePointer(
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.96),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: const Color(0xFF93C5FD),
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x140F172A),
                                          blurRadius: 10,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      _controller.statusBannerMessage!,
                                      style: const TextStyle(
                                        color: Color(0xFF1E3A8A),
                                        fontSize: 11.8,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // Thanh Zoom & Reset View dạng Pill ngang ở góc dưới bên phải Canvas
                          Positioned(
                            right: 12,
                            bottom: 10,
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
