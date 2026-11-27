import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../theme/app_theme.dart';

/// Thanh đặt vé thu gọn / mở rộng tối giản, đồng bộ hai chiều với Canvas.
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
    if (widget.onLocateSeat != null) {
      widget.onLocateSeat!(seat);
    } else {
      widget.controller.highlightSeat(seat);
    }
  }

  SeatTone _toneForSeat(CinemaSeat seat) {
    return switch (seat.type) {
      SeatType.standard => CinemaColors.standardTone,
      SeatType.vip => CinemaColors.vipTone,
      SeatType.couple => CinemaColors.coupleTone,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final seats = c.selectedSeats;
    final focused = c.focusedSeat;
    final unavailable = focused != null && !focused.isSelectable;
    final total = CinemaMapController.formatPrice(c.totalSelectedPrice);
    final media = MediaQuery.of(context);
    final duration = media.disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 260);
    final tight = media.orientation == Orientation.landscape;
    final headerHeight = tight ? 54.0 : 66.0;

    final emptyHint = unavailable
        ? 'Ghế ${focused.id} (${focused.type.shortName}): ${focused.status.displayName}'
        : 'Chạm vào ghế trống trên sơ đồ để chọn';

    final collapsedSummary = seats.isEmpty
        ? emptyHint
        : seats.length == 1
            ? '1 ghế: ${seats.single.id} (${seats.single.type.shortName})'
            : '${seats.length} ghế: ${seats.take(4).map((s) => s.id).join(', ')}${seats.length > 4 ? ' (+${seats.length - 4})' : ''}';

    final hasClearBar = seats.length >= 2;
    final itemRowHeight = tight ? 56.0 : 62.0;
    final detailContentHeight = seats.isEmpty
        ? 52.0
        : (hasClearBar ? 36.0 : 0.0) +
            itemRowHeight * seats.length +
            (unavailable ? 38.0 : 0.0);
    final maxDetailHeight =
        math.max(52.0, media.size.height * 0.44 - headerHeight);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: CinemaColors.backgroundSurface,
        border: Border(top: BorderSide(color: CinemaColors.border)),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragEnd: (details) {
                final vy = details.primaryVelocity ?? 0;
                if (vy < -120 && !_expanded) {
                  setState(() => _expanded = true);
                } else if (vy > 120 && _expanded) {
                  setState(() => _expanded = false);
                }
              },
              child: InkWell(
                key: const ValueKey('sheet-toggle'),
                onTap: () => setState(() => _expanded = !_expanded),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: headerHeight),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!tight)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, bottom: 2),
                            child: Container(
                              width: 28,
                              height: 3.5,
                              decoration: BoxDecoration(
                                color: CinemaColors.track,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  expanded: _expanded,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        seats.isEmpty
                                            ? 'Chưa chọn ghế'
                                            : total,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize:
                                              seats.isEmpty ? 14.5 : 18.5,
                                          fontWeight: seats.isEmpty
                                              ? FontWeight.w600
                                              : FontWeight.w700,
                                          letterSpacing: -0.35,
                                          color: CinemaColors.textPrimary,
                                          fontFeatures: AppTheme.tabular,
                                        ),
                                      ),
                                      if (!_expanded &&
                                          (seats.isNotEmpty || !tight)) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          collapsedSummary,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: unavailable && seats.isEmpty
                                                ? CinemaColors.lockedTone.text
                                                : CinemaColors.textSecondary,
                                            fontFeatures: AppTheme.tabular,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              AnimatedRotation(
                                turns: _expanded ? 0.5 : 0,
                                duration: duration,
                                curve: Curves.easeOutCubic,
                                child: const SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: Icon(
                                    Icons.keyboard_arrow_up_rounded,
                                    size: 20,
                                    color: CinemaColors.textSecondary,
                                  ),
                                ),
                              ),
                              if (seats.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: CinemaColors.accent,
                                    foregroundColor: CinemaColors.onAccent,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    textStyle: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  onPressed: _bookSeats,
                                  child: Text('Đặt ${seats.length} ghế'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: _expanded ? 1.0 : 0.0),
              duration: duration,
              curve: Curves.easeOutCubic,
              builder: (context, progress, child) => progress == 0
                  ? const SizedBox.shrink()
                  : ClipRect(
                      child: Align(
                        alignment: Alignment.topCenter,
                        heightFactor: progress,
                        child: IgnorePointer(
                          ignoring: !_expanded,
                          child: child,
                        ),
                      ),
                    ),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: CinemaColors.border)),
                ),
                child: SizedBox(
                  height: math.min(maxDetailHeight, detailContentHeight),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      if (hasClearBar)
                        Container(
                          height: 36,
                          padding: const EdgeInsets.fromLTRB(16, 0, 10, 0),
                          color: CinemaColors.backgroundMuted,
                          child: Row(
                            children: [
                              Text(
                                'Ghế đang giữ (${seats.length})',
                                style: const TextStyle(
                                  color: CinemaColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const Spacer(),
                              InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: c.clearAllSelectedSeats,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    'Bỏ chọn tất cả',
                                    style: TextStyle(
                                      color: CinemaColors.lockedTone.accent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (seats.isEmpty || unavailable)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Text(
                            emptyHint,
                            style: TextStyle(
                              color: unavailable
                                  ? CinemaColors.lockedTone.text
                                  : CinemaColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      for (int i = 0; i < seats.length; i++)
                        Builder(
                          builder: (context) {
                            final seat = seats[i];
                            final tone = _toneForSeat(seat);
                            final isHighlighted =
                                c.highlightedSeatId == seat.id;
                            return Material(
                              color: isHighlighted
                                  ? CinemaColors.accentMuted
                                  : Colors.transparent,
                              child: InkWell(
                                onTap: () => _locateSeat(seat),
                                child: Container(
                                  height: itemRowHeight,
                                  padding: const EdgeInsets.only(
                                    left: 16,
                                    right: 6,
                                  ),
                                  decoration: i > 0 || hasClearBar
                                      ? const BoxDecoration(
                                          border: Border(
                                            top: BorderSide(
                                              color: CinemaColors.border,
                                            ),
                                          ),
                                        )
                                      : null,
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 32,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: tone.bg,
                                          borderRadius:
                                              BorderRadius.circular(7),
                                          border: isHighlighted
                                              ? Border.all(
                                                  color: CinemaColors.accent,
                                                  width: 1.4,
                                                )
                                              : null,
                                        ),
                                        child: Text(
                                          seat.id,
                                          style: TextStyle(
                                            color: tone.text,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: AppTheme.tabular,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${seat.type.shortName}, ${seat.zone.shortTitle.split(' (').first} (${seat.wing.label})',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: CinemaColors.textPrimary,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (!tight) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                seat.viewNote,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color:
                                                      CinemaColors.textSecondary,
                                                  fontSize: 11.5,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        CinemaMapController.formatPrice(
                                          seat.price,
                                        ),
                                        style: const TextStyle(
                                          color: CinemaColors.textPrimary,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          fontFeatures: AppTheme.tabular,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Xóa ghế ${seat.id}',
                                        visualDensity: VisualDensity.compact,
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: CinemaColors.textSecondary,
                                        ),
                                        onPressed: () =>
                                            c.removeSelectedSeatById(seat.id),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
