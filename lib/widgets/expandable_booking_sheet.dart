import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../theme/app_theme.dart';

class ExpandableBookingSheet extends StatefulWidget {
  final CinemaMapController controller;
  const ExpandableBookingSheet({super.key, required this.controller});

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
      ..showSnackBar(SnackBar(
          content: Text(
        ids.length <= 4
            ? 'Đã đặt ghế ${ids.join(', ')}'
            : 'Đã đặt ${ids.length} ghế',
      )));
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final seats = c.selectedSeats;
    final tokens = AstryxTokens.of(context);
    final focused = c.focusedSeat;
    final unavailable = focused != null && !focused.isSelectable;
    final total = CinemaMapController.formatPrice(c.totalSelectedPrice);
    final media = MediaQuery.of(context);
    final duration = media.disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 280);
    final tight = media.orientation == Orientation.landscape;
    final headerHeight = tight ? 52.0 : 70.0;
    final hint = unavailable
        ? 'Ghế ${focused.id} · ${focused.status.displayName}'
        : 'Chạm ghế trống trên sơ đồ để chọn';
    final detailHeight = seats.isEmpty ? 56.0 : 56.0 * seats.length;
    final maxDetailHeight =
        math.max(48.0, media.size.height * 0.44 - headerHeight);

    return Material(
      color: tokens.backgroundSurface,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Divider(height: 1, color: tokens.border),
        InkWell(
          key: const ValueKey('sheet-toggle'),
          onTap: () => setState(() => _expanded = !_expanded),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: headerHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Expanded(
                    child: Semantics(
                        expanded: _expanded,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(seats.isEmpty ? 'Vé của bạn' : total,
                                style: TextStyle(
                                    fontSize: seats.isEmpty ? 15 : 18,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.textPrimary)),
                            if (seats.isNotEmpty || (!_expanded && !tight))
                              Text(
                                  seats.isEmpty
                                      ? hint
                                      : '${seats.length} ghế đang chọn',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: tokens.textSecondary)),
                          ],
                        ))),
                AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    child:
                        Icon(Icons.expand_less, color: tokens.textSecondary)),
                if (seats.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  FilledButton(
                      onPressed: _bookSeats,
                      child: Text('Đặt ${seats.length} ghế')),
                ],
              ]),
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
                      child:
                          IgnorePointer(ignoring: !_expanded, child: child))),
          child: SizedBox(
              height: math.min(maxDetailHeight,
                  detailHeight + (unavailable && seats.isNotEmpty ? 42 : 0)),
              child: ListView(padding: EdgeInsets.zero, children: [
                if (seats.isEmpty || unavailable)
                  Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Text(hint,
                          style: TextStyle(color: tokens.textSecondary))),
                for (final seat in seats)
                  Material(
                      color: c.highlightedSeatId == seat.id
                          ? tokens.accentMuted
                          : tokens.backgroundSurface,
                      child: InkWell(
                          onTap: () => c.highlightSeat(seat),
                          child: Container(
                            height: 56,
                            padding: const EdgeInsets.only(left: 16, right: 6),
                            decoration: BoxDecoration(
                                border: Border(
                                    top: BorderSide(color: tokens.border))),
                            child: Row(children: [
                              SizedBox(
                                  width: 46,
                                  child: Text(seat.id,
                                      style: TextStyle(
                                          color: tokens.textPrimary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700))),
                              Expanded(
                                  child: Text(
                                      seat.type == SeatType.standard
                                          ? 'Ghế thường'
                                          : seat.type.shortName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: tokens.textSecondary))),
                              Text(CinemaMapController.formatPrice(seat.price),
                                  style: TextStyle(color: tokens.textPrimary)),
                              IconButton(
                                  tooltip: 'Xóa ghế ${seat.id}',
                                  icon: const Icon(Icons.close, size: 17),
                                  onPressed: () =>
                                      c.removeSelectedSeatById(seat.id)),
                            ]),
                          ))),
              ])),
        ),
      ]),
    );
  }
}
