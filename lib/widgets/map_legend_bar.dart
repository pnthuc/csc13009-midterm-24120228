import 'package:material_ui/material_ui.dart';

import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../theme/app_theme.dart';
import 'seat_glyph.dart';

class MapLegendBar extends StatelessWidget {
  final CinemaMapController controller;

  const MapLegendBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final counts = controller.statusCounts;
    final types = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Hạng ghế'),
        for (final type in SeatType.values) _TierLine(type: type),
      ],
    );
    final statuses = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Trạng thái'),
        for (final status in SeatStatus.values)
          _StatusLine(status: status, count: counts[status] ?? 0),
      ],
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Ký hiệu ghế',
                    style: TextStyle(
                      color: CinemaColors.textPrimary,
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.65,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Đóng bảng ký hiệu',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, size: 19),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >=
                    440 * MediaQuery.textScalerOf(context).scale(1)) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: types),
                      const SizedBox(width: 24),
                      Expanded(flex: 4, child: statuses),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    types,
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(color: CinemaColors.border, height: 1),
                    ),
                    statuses,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      title,
      style: const TextStyle(
        color: CinemaColors.textSecondary,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _TierLine extends StatelessWidget {
  final SeatType type;
  const _TierLine({required this.type});

  @override
  Widget build(BuildContext context) {
    final (tone, location) = switch (type) {
      SeatType.standard => (CinemaColors.standardTone, 'Khu A · Hàng A–D'),
      SeatType.vip => (CinemaColors.vipTone, 'Khu B · Hàng E–I'),
      SeatType.couple => (CinemaColors.coupleTone, 'Khu C · Hàng J–K'),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Center(
              child: SeatGlyph(
                cushionColor: tone.bg,
                backColor: tone.accent,
                borderColor: tone.border,
                isCouple: type == SeatType.couple,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.displayName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  location,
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
            CinemaMapController.formatPrice(type.basePrice),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              fontFeatures: AppTheme.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  final SeatStatus status;
  final int count;
  const _StatusLine({required this.status, required this.count});

  @override
  Widget build(BuildContext context) {
    final selected = status == SeatStatus.selected;
    final tone = switch (status) {
      SeatStatus.booked => CinemaColors.bookedTone,
      SeatStatus.locked => CinemaColors.lockedTone,
      _ => CinemaColors.standardTone,
    };
    final mark = switch (status) {
      SeatStatus.available => SeatGlyphMark.none,
      SeatStatus.selected => SeatGlyphMark.check,
      SeatStatus.booked => SeatGlyphMark.cross,
      SeatStatus.locked => SeatGlyphMark.alert,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Center(
              child: SeatGlyph(
                cushionColor: selected ? CinemaColors.accent : tone.bg,
                backColor: selected
                    ? Color.lerp(CinemaColors.accent, Colors.black, .18)!
                    : tone.accent,
                borderColor: selected ? CinemaColors.accent : tone.border,
                markColor: selected ? CinemaColors.onAccent : tone.text,
                showBorder: !selected && status != SeatStatus.booked,
                mark: mark,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              status.displayName,
              style: const TextStyle(fontSize: 13.5),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count ghế',
            style: const TextStyle(
              color: CinemaColors.textSecondary,
              fontSize: 12,
              fontFeatures: AppTheme.tabular,
            ),
          ),
        ],
      ),
    );
  }
}
