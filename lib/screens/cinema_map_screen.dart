import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../painters/cinema_canvas_painter.dart';
import '../theme/app_theme.dart';
import '../widgets/expandable_booking_sheet.dart';
import '../widgets/filter_search_bar.dart';
import '../widgets/map_floating_controls.dart';
import '../widgets/map_legend_bar.dart';
import '../widgets/seat_glyph.dart';

/// Màn hình chính đặt ghế phòng chiếu Rạp VGC.
/// Bảo toàn toàn bộ trạng thái khi xoay dọc/ngang.
class CinemaMapScreen extends StatefulWidget {
  const CinemaMapScreen({super.key});

  @override
  State<CinemaMapScreen> createState() => _CinemaMapScreenState();
}

class _CinemaMapScreenState extends State<CinemaMapScreen>
    with TickerProviderStateMixin {
  late final CinemaMapController _controller;
  late final AnimationController _animController;

  late final AnimationController _seatFeedback = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  String? _feedbackSeatId;

  double _animStartScale = 1.0;
  double _animEndScale = 1.0;
  Offset _animStartOffset = Offset.zero;
  Offset _animEndOffset = Offset.zero;
  bool _isSearchVisible = false;
  String? _unavailableNotice;
  Timer? _noticeTimer;

  @override
  void initState() {
    super.initState();
    _controller = CinemaMapController();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..addListener(_onAnimationTick);
  }

  void _onAnimationTick() {
    final t =
        const Cubic(0.22, 1.0, 0.36, 1.0).transform(_animController.value);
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
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.applyTransform(scale: targetScale, panOffset: targetOffset);
      return;
    }
    _animStartScale = _controller.scale;
    _animStartOffset = _controller.panOffset;
    _animEndScale = targetScale;
    _animEndOffset = targetOffset;
    _animController.forward(from: 0.0);
  }

  void _zoom(double factor) {
    _animController.stop();
    _controller.zoomByFactor(factor);
  }

  void _showLegend() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) =>
          SingleChildScrollView(child: MapLegendBar(controller: _controller)),
    );
  }

  void _showFilters() {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _FilterPanel(controller: _controller),
    );
  }

  void _handleResetView() {
    _controller.clearHighlight();
    final defaultTransform = _controller.computeDefaultTransform();
    _animateToTransform(defaultTransform.$1, defaultTransform.$2);
  }

  void _handleLocateSeatFromSheet(CinemaSeat seat) {
    final targetPan = _controller.highlightSeat(seat, immediatePan: false);
    if (targetPan != null) {
      _animateToTransform(_controller.scale, targetPan);
    }
  }

  void _handleCanvasTap(Offset localPosition) {
    _animController.stop();
    final prevSelectedCount = _controller.selectedSeats.length;
    final hit = _controller.handleCanvasTap(localPosition);

    _feedbackSeatId = hit?.isSelectable == true ? hit!.id : null;
    if (_feedbackSeatId != null && !MediaQuery.disableAnimationsOf(context)) {
      _seatFeedback.forward(from: 0);
    } else {
      _seatFeedback.value = 1;
    }

    _noticeTimer?.cancel();
    if (hit != null && hit.status == SeatStatus.locked) {
      setState(() {
        _unavailableNotice = 'Ghế ${hit.id} đang tạm khóa bảo trì';
      });
      _noticeTimer = Timer(const Duration(milliseconds: 2200), () {
        if (mounted) setState(() => _unavailableNotice = null);
      });
    } else if (hit != null &&
        hit.status == SeatStatus.booked &&
        _controller.selectedSeats.length == prevSelectedCount) {
      setState(() {
        _unavailableNotice = 'Ghế ${hit.id} đã có khách đặt';
      });
      _noticeTimer = Timer(const Duration(milliseconds: 2000), () {
        if (mounted) setState(() => _unavailableNotice = null);
      });
    } else if (_unavailableNotice != null) {
      setState(() => _unavailableNotice = null);
    }
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _seatFeedback.dispose();
    _animController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: CinemaColors.backgroundBody,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller.uiListenable,
          builder: (context, _) {
            final available =
                _controller.statusCounts[SeatStatus.available] ?? 0;

            return Column(
              children: [
                if (!keyboardOpen || !isLandscape)
                  _CinemaMasthead(
                    compact: isLandscape,
                    availableSeats: available,
                    totalSeats: _controller.seats.length,
                    filterActive: _controller.filterState.hasCriteriaFilter,
                    searchActive: _isSearchVisible ||
                        _controller.filterState.searchQuery.isNotEmpty,
                    onShowFilters: _showFilters,
                    onToggleSearch: () {
                      if (_isSearchVisible) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        _controller.setSearchQuery('');
                      }
                      setState(() => _isSearchVisible = !_isSearchVisible);
                    },
                  ),
                FilterSearchBar(
                  controller: _controller,
                  isSearchVisible: _isSearchVisible,
                ),

                // Khán phòng tràn viền liền mạch chứa duy nhất 1 bề mặt Canvas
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
                                onTapUp: (details) =>
                                    _handleCanvasTap(details.localPosition),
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
                                child: RepaintBoundary(
                                  child: ClipRect(
                                    child: CustomPaint(
                                      size: viewportSize,
                                      painter: CinemaCanvasPainter(
                                        feedback: _seatFeedback,
                                        feedbackSeatId: _feedbackSeatId,
                                        controller: _controller,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          if (!keyboardOpen)
                            Positioned(
                              left: 16,
                              top: 8,
                              child: _FloatingLegendButton(
                                onTap: _showLegend,
                                compact: screenSize.width < 340,
                              ),
                            ),

                          if (!keyboardOpen)
                            Positioned(
                              right: 16,
                              bottom: 10,
                              child: MapFloatingControls(
                                onResetView: _handleResetView,
                                onZoomIn: () => _zoom(1.4),
                                onZoomOut: () => _zoom(1 / 1.4),
                              ),
                            ),

                          if (_unavailableNotice != null)
                            Positioned(
                              left: 16,
                              bottom: 10,
                              right: 132,
                              child: IgnorePointer(
                                child: Align(
                                  alignment: Alignment.bottomLeft,
                                  child: Container(
                                    height: 34,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: CinemaColors.backgroundSurface
                                          .withValues(alpha: 0.96),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: CinemaColors.borderEmphasized,
                                      ),
                                      boxShadow: CinemaColors.shadowLow,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            _unavailableNotice!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: CinemaColors.textPrimary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),

                if (!isLandscape && !keyboardOpen)
                  _CinemaTierBar(controller: _controller),

                Offstage(
                  offstage: keyboardOpen,
                  child: ExpandableBookingSheet(
                    controller: _controller,
                    onLocateSeat: _handleLocateSeatFromSheet,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CinemaMasthead extends StatelessWidget {
  final bool compact;
  final int availableSeats;
  final int totalSeats;
  final bool filterActive;
  final bool searchActive;
  final VoidCallback onShowFilters;
  final VoidCallback onToggleSearch;

  const _CinemaMasthead({
    required this.compact,
    required this.availableSeats,
    required this.totalSeats,
    required this.filterActive,
    required this.searchActive,
    required this.onShowFilters,
    required this.onToggleSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, compact ? 4 : 10, 8, compact ? 2 : 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Rạp VGC',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: CinemaColors.textPrimary,
                            fontSize: compact ? 17 : 18.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            height: 1.15,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Container(
                        width: 1,
                        height: 12,
                        color: CinemaColors.borderEmphasized,
                      ),
                    ),
                    const Flexible(
                      child: Text(
                        'Phòng 04 (2D)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: CinemaColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Suất 19:30',
                      style: TextStyle(
                        color: CinemaColors.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        fontFeatures: AppTheme.tabular,
                      ),
                    ),
                    Tooltip(
                      message: 'Sức chứa phòng chiếu: $totalSeats ghế',
                      child: Text(
                        'Còn $availableSeats ghế',
                        style: const TextStyle(
                          color: CinemaColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          fontFeatures: AppTheme.tabular,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButtonTheme(
            data: IconButtonThemeData(
              style: IconButton.styleFrom(
                foregroundColor: CinemaColors.textSecondary,
                iconSize: 19,
                minimumSize: const Size(38, 38),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Bộ lọc ghế',
                  onPressed: onShowFilters,
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        color: filterActive ? CinemaColors.accent : null,
                      ),
                      if (filterActive)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: CinemaColors.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: searchActive ? 'Đóng tìm ghế' : 'Tìm mã ghế',
                  color: searchActive ? CinemaColors.accent : null,
                  icon: Icon(
                    searchActive ? Icons.close_rounded : Icons.search_rounded,
                  ),
                  onPressed: onToggleSearch,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingLegendButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool compact;

  const _FloatingLegendButton({
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Ký hiệu ghế',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: CinemaColors.backgroundSurface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: CinemaColors.border),
          boxShadow: CinemaColors.shadowLow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 9 : 10,
                vertical: 6,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: CinemaColors.textSecondary,
                  ),
                  SizedBox(width: 5.5),
                  Text(
                    'Ký hiệu ghế',
                    style: TextStyle(
                      color: CinemaColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CinemaTierBar extends StatelessWidget {
  final CinemaMapController controller;

  const _CinemaTierBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CinemaColors.backgroundBody,
        border: Border(top: BorderSide(color: CinemaColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          for (final type in SeatType.values)
            Expanded(
              child: Builder(
                builder: (context) {
                  final active = controller.filterState.selectedType == type;
                  final (label, priceShort, tone, isTwin) = switch (type) {
                    SeatType.standard => (
                        'Thường',
                        '90k',
                        CinemaColors.standardTone,
                        false,
                      ),
                    SeatType.vip => (
                        'VIP',
                        '125k',
                        CinemaColors.vipTone,
                        false,
                      ),
                    SeatType.couple => (
                        'Ghế đôi',
                        '240k',
                        CinemaColors.coupleTone,
                        true,
                      ),
                  };

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Semantics(
                      button: true,
                      selected: active,
                      label: 'Lọc ghế $label',
                      child: Material(
                        color: active ? tone.bg : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () =>
                              controller.setTypeFilter(active ? null : type),
                          child: Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: active
                                ? BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: tone.border,
                                      width: 1.0,
                                    ),
                                  )
                                : null,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SeatGlyph(
                                  cushionColor: tone.bg,
                                  backColor: tone.accent,
                                  borderColor: tone.border,
                                  isCouple: isTwin,
                                  height: 14,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: '$label ',
                                          style: TextStyle(
                                            color: active
                                                ? tone.text
                                                : CinemaColors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        TextSpan(
                                          text: priceShort,
                                          style: TextStyle(
                                            color: active
                                                ? tone.text
                                                : CinemaColors.textSecondary,
                                            fontWeight: FontWeight.w400,
                                            fontFeatures: AppTheme.tabular,
                                          ),
                                        ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterPanel extends StatelessWidget {
  final CinemaMapController controller;
  const _FilterPanel({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final filter = controller.filterState;
        Widget choices<T>(
          String title,
          List<T> values,
          T? current,
          String Function(T) label,
          ValueChanged<T?> update,
        ) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: CinemaColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final option in values)
                    ChoiceChip(
                      label: Text(label(option)),
                      selected: current == option,
                      onSelected: (selected) =>
                          update(selected ? option : null),
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          );
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Bộ lọc ghế',
                  style: TextStyle(
                    color: CinemaColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 16),
                choices(
                  'Khu vực khán phòng',
                  CinemaZone.values,
                  filter.selectedZone,
                  (z) => z.shortTitle,
                  controller.setZoneFilter,
                ),
                choices(
                  'Hạng ghế',
                  SeatType.values,
                  filter.selectedType,
                  (t) => t.displayName,
                  controller.setTypeFilter,
                ),
                choices(
                  'Trạng thái',
                  SeatStatus.values,
                  filter.selectedStatus,
                  (s) => s.displayName,
                  controller.setStatusFilter,
                ),
                Material(
                  color: CinemaColors.backgroundCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: CinemaColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile.adaptive(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    title: const Text(
                      'Ẩn hẳn ghế ngoài bộ lọc',
                      style: TextStyle(
                        color: CinemaColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Mặc định làm mờ ghế không khớp để giữ cấu trúc phòng',
                      style: TextStyle(
                        color: CinemaColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                    value: controller.hideFilteredOutSeats,
                    onChanged: (_) => controller.toggleHideFilteredOutSeats(),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: filter.hasActiveFilter
                          ? controller.clearFilters
                          : null,
                      child: const Text('Xóa lọc'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: CinemaColors.accent,
                        foregroundColor: CinemaColors.onAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Xem kết quả (${controller.matchingSeatCount})',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
