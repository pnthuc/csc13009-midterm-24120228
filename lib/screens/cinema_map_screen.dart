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

/// Màn hình chính cấu trúc theo `AppShell` + `Card` của Meta Astryx.
/// Bảo toàn toàn bộ trạng thái khi xoay màn hình và khi đổi chủ đề Astryx.
class CinemaMapScreen extends StatefulWidget {
  final AstryxThemeController? themeController;

  const CinemaMapScreen({
    super.key,
    this.themeController,
  });

  @override
  State<CinemaMapScreen> createState() => _CinemaMapScreenState();
}

class _CinemaMapScreenState extends State<CinemaMapScreen>
    with TickerProviderStateMixin {
  late final CinemaMapController _controller;
  late final AnimationController _animController;

  late final AnimationController _seatFeedback = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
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
      duration: const Duration(milliseconds: 410),
    )..addListener(_onAnimationTick);
  }

  void _onAnimationTick() {
    final t = const Cubic(0.24, 1.0, 0.4, 1.0).transform(_animController.value);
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
      builder: (_) =>
          SingleChildScrollView(child: MapLegendBar(controller: _controller)),
    );
  }

  void _handleResetView() {
    _controller.clearHighlight();
    final defaultTransform = _controller.computeDefaultTransform();
    _animateToTransform(defaultTransform.$1, defaultTransform.$2);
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
        _unavailableNotice = 'Ghế ${hit.id} đang bảo trì';
      });
      _noticeTimer = Timer(const Duration(milliseconds: 2200), () {
        if (mounted) setState(() => _unavailableNotice = null);
      });
    } else if (hit != null &&
        hit.status == SeatStatus.booked &&
        _controller.selectedSeats.length == prevSelectedCount) {
      setState(() {
        _unavailableNotice = 'Ghế ${hit.id} đã có người đặt';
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
    final tokens = AstryxTokens.of(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: tokens.backgroundBody,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final available =
                _controller.statusCounts[SeatStatus.available] ?? 0;

            final wideHeader =
                isLandscape && MediaQuery.sizeOf(context).width >= 680;
            final header = _AstryxAppHeader(
              compact: isLandscape,
              searchActive: _isSearchVisible ||
                  _controller.filterState.searchQuery.isNotEmpty,
              themeController: widget.themeController,
              tokens: tokens,
              onFilters: () => showModalBottomSheet<void>(
                context: context,
                useSafeArea: true,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (_) => _FilterPanel(controller: _controller),
              ),
              onToggleSearch: () {
                if (_isSearchVisible) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  _controller.setSearchQuery('');
                }
                setState(() => _isSearchVisible = !_isSearchVisible);
              },
            );
            final toolbar = Padding(
              padding: EdgeInsets.fromLTRB(12, isLandscape ? 0 : 4, 8, 0),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Chọn ghế',
                          style: TextStyle(
                              color: tokens.textPrimary,
                              fontSize: isLandscape ? 16 : 21,
                              letterSpacing: -0.5,
                              fontWeight: FontWeight.w600)),
                      Tooltip(
                          message:
                              'Sức chứa phòng chiếu: ${_controller.seats.length} ghế',
                          child: Text('Còn $available ghế',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: tokens.textSecondary,
                                  fontFeatures: AppTheme.tabular))),
                    ],
                  ),
                ),
                MapFloatingControls(
                  onResetView: _handleResetView,
                  onZoomIn: () => _zoom(1.4),
                  onZoomOut: () => _zoom(1 / 1.4),
                ),
                if (MediaQuery.sizeOf(context).width < 376)
                  IconButton(
                      tooltip: 'Ký hiệu ghế',
                      onPressed: _showLegend,
                      icon: const Icon(Icons.chair_outlined))
                else
                  TextButton.icon(
                    onPressed: _showLegend,
                    icon: const Icon(Icons.chair_outlined, size: 17),
                    label: const Text('Ký hiệu ghế'),
                  ),
              ]),
            );
            return Column(
              children: [
                if (wideHeader && !keyboardOpen)
                  Row(children: [
                    Expanded(child: header),
                    Expanded(child: toolbar)
                  ])
                else if (!keyboardOpen || !isLandscape)
                  header,
                FilterSearchBar(
                    controller: _controller, isSearchVisible: _isSearchVisible),
                if (!keyboardOpen && !wideHeader) toolbar,
                // 3. Khung Card trung tâm chứa Sơ đồ Canvas đơn
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      6,
                      4,
                      6,
                      4,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: tokens.canvasFloor,
                        borderRadius:
                            BorderRadius.circular(tokens.radiusContainer),
                        border: Border.all(color: tokens.border),
                      ),
                      clipBehavior: Clip.antiAlias,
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
                                      final factor = event.scrollDelta.dy < 0
                                          ? 1.12
                                          : 0.89;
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
                                      _controller.onScaleStart(
                                          details.localFocalPoint);
                                    },
                                    onScaleUpdate: (details) {
                                      _controller.onScaleUpdate(
                                        focalPointScreen:
                                            details.localFocalPoint,
                                        scaleFactor: details.scale,
                                      );
                                    },
                                    child: ClipRect(
                                      child: CustomPaint(
                                        size: viewportSize,
                                        painter: CinemaCanvasPainter(
                                          feedback: _seatFeedback,
                                          feedbackSeatId: _feedbackSeatId,
                                          controller: _controller,
                                          tokens: tokens,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Chỉ hiện thông báo ngắn tự tắt khi người dùng bấm vào ghế bảo trì / đã đặt
                              if (_unavailableNotice != null)
                                Positioned(
                                  left: 10,
                                  bottom: 10,
                                  right: 54,
                                  child: IgnorePointer(
                                    child: Align(
                                      alignment: Alignment.bottomLeft,
                                      child: Container(
                                        height: 36,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        decoration: BoxDecoration(
                                          color: tokens.backgroundPopover,
                                          borderRadius: BorderRadius.circular(
                                              tokens.radiusElement),
                                          border: Border.all(
                                            color: tokens.isDark
                                                ? tokens.rimInset
                                                : tokens.border,
                                          ),
                                          boxShadow: tokens.shadowMed,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.info_outline_rounded,
                                              size: 15,
                                              color: tokens.errorTone.accent,
                                            ),
                                            const SizedBox(width: 7),
                                            Flexible(
                                              child: Text(
                                                _unavailableNotice!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: tokens.textPrimary,
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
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
                  ),
                ),

                if (!isLandscape && !keyboardOpen)
                  _SeatTypes(controller: _controller, tokens: tokens),
                // 4. Astryx BottomSheet đồng bộ 2 chiều
                Offstage(
                    offstage: keyboardOpen,
                    child: ExpandableBookingSheet(
                      controller: _controller,
                    )),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AstryxAppHeader extends StatelessWidget {
  final bool compact;
  final bool searchActive;
  final AstryxThemeController? themeController;
  final AstryxTokens tokens;
  final VoidCallback onToggleSearch;
  final VoidCallback onFilters;

  const _AstryxAppHeader({
    required this.compact,
    required this.searchActive,
    required this.themeController,
    required this.tokens,
    required this.onToggleSearch,
    required this.onFilters,
  });

  @override
  Widget build(BuildContext context) {
    final controls = [
      IconButton(
          tooltip: 'Bộ lọc ghế',
          icon: const Icon(Icons.tune_rounded),
          onPressed: onFilters),
      if (themeController != null)
        IconButton(
            tooltip: tokens.isDark ? 'Chuyển sang Sáng' : 'Chuyển sang Tối',
            icon: Icon(tokens.isDark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            onPressed: themeController!.toggleMode),
      IconButton(
          tooltip: searchActive ? 'Đóng tìm ghế' : 'Tìm mã ghế',
          color: searchActive ? tokens.accent : null,
          icon: Icon(searchActive ? Icons.close_rounded : Icons.search_rounded),
          onPressed: onToggleSearch),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(16, compact ? 2 : 14, 12, compact ? 2 : 12),
      child: Row(children: [
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
                header: true,
                child: Text('Rạp VGC',
                    style: TextStyle(
                        color: tokens.textPrimary,
                        fontSize: compact ? 20 : 30,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -1,
                        height: 1.14))),
            SizedBox(height: compact ? 1 : 5),
            Wrap(
                spacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Suất 19:30',
                      style: TextStyle(
                          color: tokens.textSecondary,
                          fontSize: 13,
                          fontFeatures: AppTheme.tabular)),
                  Text('2D',
                      style: TextStyle(
                          color: tokens.accent,
                          fontSize: 12,
                          letterSpacing: 0.2,
                          fontWeight: FontWeight.w600)),
                ]),
          ],
        )),
        IconButtonTheme(
            data: IconButtonThemeData(
                style: IconButton.styleFrom(
              foregroundColor: tokens.textSecondary,
              iconSize: 20,
              minimumSize: const Size(44, 44),
            )),
            child: Row(mainAxisSize: MainAxisSize.min, children: controls)),
      ]),
    );
  }
}

class _SeatTypes extends StatelessWidget {
  final CinemaMapController controller;
  final AstryxTokens tokens;
  const _SeatTypes({required this.controller, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      child: Row(children: [
        for (final type in SeatType.values)
          Expanded(child: Builder(builder: (context) {
            final active = controller.filterState.selectedType == type;
            final (label, tone) = switch (type) {
              SeatType.standard => ('Thường', tokens.blueTone),
              SeatType.vip => ('VIP', tokens.orangeTone),
              SeatType.couple => ('Ghế đôi', tokens.pinkTone),
            };
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Semantics(
                  button: true,
                  selected: active,
                  label: 'Lọc ghế $label',
                  child: Material(
                    color: active ? tone.bg : tokens.backgroundSurface,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () =>
                          controller.setTypeFilter(active ? null : type),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(
                                    active
                                        ? Icons.check_circle
                                        : Icons.event_seat,
                                    size: 15,
                                    color: tone.accent),
                                const SizedBox(width: 5),
                                Flexible(
                                    child: Text(label,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: tokens.textPrimary,
                                            fontWeight: FontWeight.w600))),
                              ]),
                              const SizedBox(height: 4),
                              Text(
                                  CinemaMapController.formatPrice(
                                      type.basePrice),
                                  style: TextStyle(
                                      color: tokens.textSecondary,
                                      fontSize: 12)),
                            ]),
                      ),
                    ),
                  )),
            );
          })),
      ]),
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
          Widget choices<T>(String title, List<T> values, T? current,
              String Function(T) label, ValueChanged<T?> update) {
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Wrap(spacing: 6, children: [
                    for (final option in values)
                      ChoiceChip(
                          label: Text(label(option)),
                          selected: current == option,
                          onSelected: (selected) =>
                              update(selected ? option : null)),
                  ]),
                  const SizedBox(height: 12),
                ]);
          }

          return SafeArea(
              child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Bộ lọc ghế',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  choices(
                      'Khu vực',
                      CinemaZone.values,
                      filter.selectedZone,
                      (z) => z.shortTitle.split(' (').first,
                      controller.setZoneFilter),
                  choices('Loại ghế', SeatType.values, filter.selectedType,
                      (t) => t.shortName, controller.setTypeFilter),
                  choices(
                      'Trạng thái',
                      SeatStatus.values,
                      filter.selectedStatus,
                      (s) => s.displayName,
                      controller.setStatusFilter),
                  Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        TextButton(
                            onPressed: filter.hasActiveFilter
                                ? controller.clearFilters
                                : null,
                            child: const Text('Xóa lọc')),
                        FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                                'Xem kết quả (${controller.matchingSeatCount})')),
                      ]),
                ]),
          ));
        });
  }
}
