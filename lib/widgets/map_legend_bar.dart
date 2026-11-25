import 'package:material_ui/material_ui.dart';
import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';
import '../theme/app_theme.dart';

/// Dải chú thích (ChartLegend / ChartSwatch) ở đầu Card sơ đồ:
/// Hiển thị đầy đủ cả 6 loại & trạng thái ghế (lưới 3×2 thẳng cột trên màn hình dọc,
/// 1 hàng ngang trên màn hình rộng) — không bị cắt chữ hay phải cuộn ngang.
class MapLegendBar extends StatefulWidget {
  final CinemaMapController controller;

  const MapLegendBar({
    super.key,
    required this.controller,
  });

  @override
  State<MapLegendBar> createState() => _MapLegendBarState();
}

class _MapLegendBarState extends State<MapLegendBar> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final tokens = AstryxTokens.of(context);
    final counts = widget.controller.statusCounts;

    final typeItems = [
      _SwatchData(
        fill: tokens.blueTone.bg,
        border: tokens.blueTone.border,
        accent: tokens.blueTone.accent,
        label: 'Thường',
        sub: '90k',
      ),
      _SwatchData(
        fill: tokens.orangeTone.bg,
        border: tokens.orangeTone.border,
        accent: tokens.orangeTone.accent,
        label: 'VIP',
        sub: '125k',
      ),
      _SwatchData(
        fill: tokens.pinkTone.bg,
        border: tokens.pinkTone.border,
        accent: tokens.pinkTone.accent,
        label: 'Đôi',
        sub: '240k',
        wide: true,
      ),
    ];

    final statusItems = [
      _SwatchData(
        fill: tokens.accent,
        border: tokens.accent,
        accent: tokens.onAccent,
        mark: Icons.check_rounded,
        markColor: tokens.onAccent,
        label: 'Đang chọn',
        sub: '${counts[SeatStatus.selected] ?? 0}',
      ),
      _SwatchData(
        fill: tokens.grayTone.bg,
        border: tokens.grayTone.border,
        accent: tokens.grayTone.border,
        mark: Icons.close_rounded,
        markColor: tokens.textDisabled,
        label: 'Đã đặt',
      ),
      _SwatchData(
        fill: tokens.errorTone.bg,
        border: tokens.errorTone.border,
        accent: tokens.errorTone.border,
        mark: Icons.priority_high_rounded,
        markColor: tokens.errorTone.accent,
        label: 'Bảo trì',
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: tokens.backgroundSurface,
        border: Border(bottom: BorderSide(color: tokens.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final singleRow = constraints.maxWidth >= 560;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: singleRow
                        ? Wrap(
                            spacing: 14,
                            runSpacing: 6,
                            children: [
                              for (final d in [...typeItems, ...statusItems])
                                _Swatch(data: d, tokens: tokens),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  for (final d in typeItems)
                                    Expanded(
                                      child: _Swatch(data: d, tokens: tokens),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  for (final d in statusItems)
                                    Expanded(
                                      child: _Swatch(data: d, tokens: tokens),
                                    ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: IconButton(
                      tooltip:
                          _isExpanded ? 'Ẩn giải thích' : 'Giải thích phân khu',
                      padding: EdgeInsets.zero,
                      onPressed: () =>
                          setState(() => _isExpanded = !_isExpanded),
                      color:
                          _isExpanded ? tokens.accent : tokens.textSecondary,
                      icon: Icon(
                        _isExpanded
                            ? Icons.expand_less_rounded
                            : Icons.info_outline_rounded,
                        size: 17,
                      ),
                    ),
                  ),
                ],
              ),
              if (_isExpanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 6, 2),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: tokens.backgroundMuted,
                      borderRadius: BorderRadius.circular(tokens.radiusElement),
                      border: Border.all(color: tokens.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DetailRow(
                          color: tokens.blueTone.accent,
                          title: 'Khu A',
                          desc: 'Hàng A–D · 72 ghế thường · 90.000 đ',
                          tokens: tokens,
                        ),
                        _DetailRow(
                          color: tokens.orangeTone.accent,
                          title: 'Khu B',
                          desc: 'Hàng E–I · 90 ghế VIP Atmos · 125.000 đ',
                          tokens: tokens,
                        ),
                        _DetailRow(
                          color: tokens.pinkTone.accent,
                          title: 'Khu C',
                          desc: 'Hàng J–K · 22 sofa đôi · 240.000 đ',
                          tokens: tokens,
                        ),
                        Text(
                          'Chạm ghế trống để chọn; chạm ghế đã đặt hoặc bảo trì để xem chi tiết.',
                          style: TextStyle(
                            color: tokens.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SwatchData {
  final Color fill;
  final Color border;
  final Color accent;
  final String label;
  final String? sub;
  final bool wide;
  final IconData? mark;
  final Color? markColor;

  const _SwatchData({
    required this.fill,
    required this.border,
    required this.accent,
    required this.label,
    this.sub,
    this.wide = false,
    this.mark,
    this.markColor,
  });
}

class _Swatch extends StatelessWidget {
  final _SwatchData data;
  final AstryxTokens tokens;

  const _Swatch({
    required this.data,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: data.wide ? 19 : 14,
          height: 14,
          decoration: BoxDecoration(
            color: data.fill,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: data.border, width: 1.1),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 1.5,
                right: 1.5,
                bottom: 1,
                height: 2.5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: data.accent,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
              if (data.mark != null)
                Align(
                  alignment: const Alignment(0, -0.45),
                  child: Icon(data.mark, size: 8.5, color: data.markColor),
                ),
            ],
          ),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: tokens.textPrimary,
              fontSize: 11.8,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (data.sub != null) ...[
          const SizedBox(width: 4),
          Text(
            data.sub!,
            maxLines: 1,
            style: TextStyle(
              color: tokens.textSecondary,
              fontSize: 11.8,
              fontFeatures: AppTheme.tabular,
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final Color color;
  final String title;
  final String desc;
  final AstryxTokens tokens;

  const _DetailRow({
    required this.color,
    required this.title,
    required this.desc,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$title  ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: desc,
                    style: TextStyle(color: tokens.textSecondary),
                  ),
                ],
              ),
              style: TextStyle(color: tokens.textPrimary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
