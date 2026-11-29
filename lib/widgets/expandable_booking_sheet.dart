import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../theme/app_theme.dart';

class ExpandableBookingSheet extends StatefulWidget {
  final CinemaMapController controller;
  final ValueChanged<CinemaSeat>? onLocateSeat;

  const ExpandableBookingSheet({
    super.key,
    required this.controller,
    this.onLocateSeat,
  });

  @override
  State<ExpandableBookingSheet> createState() => _ExpandableBookingSheetState();
}

class _ExpandableBookingSheetState extends State<ExpandableBookingSheet> {
  bool _expanded = false;

  void _bookSeats() {
    final ids = widget.controller.bookSelectedSeats();
    if (ids.isEmpty) return;
    setState(() => _expanded = false);
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            ids.length <= 4
                ? 'Đã đặt ghế ${ids.join(', ')}'
                : 'Đã đặt ${ids.length} ghế thành công',
          ),
        ),
      );
  }

  void _locateSeat(CinemaSeat seat) {
    final locate = widget.onLocateSeat ?? widget.controller.highlightSeat;
    locate(seat);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final seats = c.selectedSeats;
    final focus = c.focusedSeat;
    final notice = focus != null && !focus.isSelectable
        ? 'Ghế ${focus.id} · ${focus.status.displayName}'
        : null;
    final media = MediaQuery.of(context);
    final tight = media.orientation == Orientation.landscape;
    final duration = media.disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 250);
    final headerHeight = tight ? 54.0 : 68.0;
    final rowHeight = math.max(54.0, media.textScaler.scale(38) + 14);
    final clearBar = seats.length > 1;
    final detailsHeight =
        seats.length * rowHeight +
        (clearBar ? 44 : 0) +
        ((seats.isEmpty || notice != null) ? 52 : 0);
    final maxHeight = math.max(52.0, media.size.height * 0.44 - headerHeight);

    return Material(
      color: CinemaColors.backgroundSurface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1, color: CinemaColors.border),
          GestureDetector(
            onVerticalDragEnd: (details) {
              final velocity = details.primaryVelocity ?? 0;
              if (velocity.abs() > 120) {
                setState(() => _expanded = velocity < 0);
              }
            },
            child: InkWell(
              key: const ValueKey('sheet-toggle'),
              onTap: () => setState(() => _expanded = !_expanded),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: headerHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tight ? 18 : 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      if (seats.isEmpty) ...[
                        const Icon(
                          Icons.confirmation_number_outlined,
                          size: 23,
                          color: CinemaColors.textSecondary,
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Semantics(
                          expanded: _expanded,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (seats.isNotEmpty)
                                const Text(
                                  'Tạm tính',
                                  style: TextStyle(
                                    color: CinemaColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              Text(
                                seats.isEmpty
                                    ? 'Vé của bạn'
                                    : CinemaMapController.formatPrice(
                                        c.totalSelectedPrice,
                                      ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: seats.isEmpty ? 16 : 21,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.6,
                                  height: 1.3,
                                  color: CinemaColors.textPrimary,
                                  fontFeatures: AppTheme.tabular,
                                ),
                              ),
                              if (seats.isEmpty &&
                                  !_expanded &&
                                  (!tight || notice != null))
                                Text(
                                  notice ?? 'Chọn ghế trên sơ đồ',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: notice == null
                                        ? CinemaColors.textSecondary
                                        : CinemaColors.lockedTone.text,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        child: const Icon(
                          Icons.keyboard_arrow_up_rounded,
                          size: 21,
                          color: CinemaColors.textSecondary,
                        ),
                      ),
                      if (seats.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: Size(92, tight ? 36 : 42),
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            backgroundColor: CinemaColors.accent,
                            foregroundColor: CinemaColors.onAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: _bookSeats,
                          child: Text('Đặt ${seats.length} ghế'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: _expanded ? 1 : 0),
            duration: duration,
            curve: Curves.easeOutCubic,
            builder: (context, progress, child) => progress == 0
                ? const SizedBox.shrink()
                : ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: progress,
                      child: IgnorePointer(ignoring: !_expanded, child: child),
                    ),
                  ),
            child: SizedBox(
              height: math.min(detailsHeight, maxHeight),
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  if (clearBar)
                    Container(
                      height: 44,
                      padding: const EdgeInsets.only(left: 16, right: 8),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: CinemaColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Ghế đã chọn',
                              style: TextStyle(
                                color: CinemaColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: c.clearAllSelectedSeats,
                            child: const Text('Bỏ chọn tất cả'),
                          ),
                        ],
                      ),
                    ),
                  if (seats.isEmpty || notice != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      child: Text(
                        notice ?? 'Chọn ghế trên sơ đồ',
                        style: TextStyle(
                          fontSize: 13,
                          color: notice == null
                              ? CinemaColors.textSecondary
                              : CinemaColors.lockedTone.text,
                        ),
                      ),
                    ),
                  for (final seat in seats)
                    _SeatLine(
                      seat: seat,
                      height: rowHeight,
                      highlighted: seat.id == c.highlightedSeatId,
                      onTap: () => _locateSeat(seat),
                      onRemove: () => c.removeSelectedSeatById(seat.id),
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

class _SeatLine extends StatelessWidget {
  final CinemaSeat seat;
  final double height;
  final bool highlighted;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _SeatLine({
    required this.seat,
    required this.height,
    required this.highlighted,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final tone = switch (seat.type) {
      SeatType.standard => CinemaColors.standardTone,
      SeatType.vip => CinemaColors.vipTone,
      SeatType.couple => CinemaColors.coupleTone,
    };
    return Material(
      color: highlighted
          ? CinemaColors.accentMuted
          : CinemaColors.backgroundSurface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.only(left: 16, right: 4),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: CinemaColors.border)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                alignment: Alignment.centerLeft,
                child: Text(
                  seat.id,
                  style: TextStyle(
                    color: tone.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    fontFeatures: AppTheme.tabular,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      seat.type.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${seat.zone.shortTitle.split(' (').first} · ${seat.wing.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CinemaColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                CinemaMapController.formatPrice(seat.price),
                style: const TextStyle(
                  color: CinemaColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontFeatures: AppTheme.tabular,
                ),
              ),
              IconButton(
                tooltip: 'Xóa ghế ${seat.id}',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 17,
                  color: CinemaColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
