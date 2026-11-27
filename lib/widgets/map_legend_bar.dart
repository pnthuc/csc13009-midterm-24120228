import 'package:material_ui/material_ui.dart';
import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../theme/app_theme.dart';
import 'seat_glyph.dart';

/// Bảng chú thích Ký hiệu ghế & Sơ đồ phòng chiếu (mở trong Modal Bottom Sheet).
class MapLegendBar extends StatelessWidget {
  final CinemaMapController controller;

  const MapLegendBar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final counts = controller.statusCounts;

    final typeItems = [
      _SwatchData(
        fill: CinemaColors.standardTone.bg,
        border: CinemaColors.standardTone.border,
        back: CinemaColors.standardTone.accent,
        label: 'Ghế thường',
        sub: '90.000 đ',
      ),
      _SwatchData(
        fill: CinemaColors.vipTone.bg,
        border: CinemaColors.vipTone.border,
        back: CinemaColors.vipTone.accent,
        label: 'Ghế VIP',
        sub: '125.000 đ',
      ),
      _SwatchData(
        fill: CinemaColors.coupleTone.bg,
        border: CinemaColors.coupleTone.border,
        back: CinemaColors.coupleTone.accent,
        label: 'Ghế đôi',
        sub: '240.000 đ',
        isCouple: true,
      ),
    ];

    final selectedHeadrest =
        Color.lerp(CinemaColors.accent, Colors.black, 0.18)!;

    final statusItems = [
      _SwatchData(
        fill: CinemaColors.standardTone.bg,
        border: CinemaColors.standardTone.border,
        back: CinemaColors.standardTone.accent,
        label: 'Còn trống',
        sub: '${counts[SeatStatus.available] ?? 0} ghế',
      ),
      _SwatchData(
        fill: CinemaColors.accent,
        border: CinemaColors.accent,
        back: selectedHeadrest,
        showBorder: false,
        mark: SeatGlyphMark.check,
        markColor: CinemaColors.onAccent,
        label: 'Đang chọn',
        sub: '${counts[SeatStatus.selected] ?? 0} ghế',
      ),
      _SwatchData(
        fill: CinemaColors.bookedTone.bg,
        border: CinemaColors.bookedTone.border,
        back: CinemaColors.bookedTone.accent,
        showBorder: false,
        mark: SeatGlyphMark.cross,
        markColor: CinemaColors.bookedTone.text,
        label: 'Đã đặt',
        sub: '${counts[SeatStatus.booked] ?? 0} ghế',
      ),
      _SwatchData(
        fill: CinemaColors.lockedTone.bg,
        border: CinemaColors.lockedTone.border,
        back: CinemaColors.lockedTone.border,
        mark: SeatGlyphMark.alert,
        markColor: CinemaColors.lockedTone.text,
        label: 'Bảo trì',
        sub: '${counts[SeatStatus.locked] ?? 0} ghế',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Ký hiệu ghế & phân khu',
                  style: TextStyle(
                    color: CinemaColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: CinemaColors.neutralTrack,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '184 ghế',
                  style: TextStyle(
                    color: CinemaColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppTheme.tabular,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Hạng ghế',
            style: TextStyle(
              color: CinemaColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final item in typeItems)
                Expanded(child: _LegendTile(data: item)),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Trạng thái trên sơ đồ',
            style: TextStyle(
              color: CinemaColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _LegendTile(data: statusItems[0])),
              Expanded(child: _LegendTile(data: statusItems[1])),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _LegendTile(data: statusItems[2])),
              Expanded(child: _LegendTile(data: statusItems[3])),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: CinemaColors.backgroundCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: CinemaColors.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ZoneGuideRow(
                  title: 'Khu A (Hàng A–D)',
                  desc: '72 ghế thường gần màn hình, chia 3 khối qua 2 lối đi dọc',
                ),
                SizedBox(height: 8),
                _ZoneGuideRow(
                  title: 'Khu B (Hàng E–I)',
                  desc: '90 ghế VIP trung tâm phòng chiếu, góc nhìn trực diện',
                ),
                SizedBox(height: 8),
                _ZoneGuideRow(
                  title: 'Khu C (Hàng J–K)',
                  desc: '22 ghế đôi hai gối tựa lưng ở hàng cuối phòng chiếu',
                ),
                SizedBox(height: 8),
                _ZoneGuideRow(
                  title: 'Lối đi, EXIT & Minimap',
                  desc: '2 lối đi dọc, 2 cửa thoát hiểm EXIT xanh lá và khung radar góc trên phải khi phóng to',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwatchData {
  final Color fill;
  final Color border;
  final Color back;
  final String label;
  final String sub;
  final bool isCouple;
  final bool showBorder;
  final SeatGlyphMark mark;
  final Color? markColor;

  const _SwatchData({
    required this.fill,
    required this.border,
    required this.back,
    required this.label,
    required this.sub,
    this.isCouple = false,
    this.showBorder = true,
    this.mark = SeatGlyphMark.none,
    this.markColor,
  });
}

class _LegendTile extends StatelessWidget {
  final _SwatchData data;

  const _LegendTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: CinemaColors.backgroundCard,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: CinemaColors.border),
        ),
        child: Row(
          children: [
            SeatGlyph(
              cushionColor: data.fill,
              backColor: data.back,
              borderColor: data.border,
              markColor: data.markColor,
              isCouple: data.isCouple,
              showBorder: data.showBorder,
              mark: data.mark,
              height: 18,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CinemaColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    data.sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CinemaColors.textSecondary,
                      fontSize: 11,
                      fontFeatures: AppTheme.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoneGuideRow extends StatelessWidget {
  final String title;
  final String desc;

  const _ZoneGuideRow({
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$title  ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: desc,
            style: const TextStyle(color: CinemaColors.textSecondary),
          ),
        ],
      ),
      style: const TextStyle(
        color: CinemaColors.textPrimary,
        fontSize: 12,
        height: 1.35,
      ),
    );
  }
}
