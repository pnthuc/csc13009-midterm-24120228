import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Cụm điều khiển thu phóng (- / +) và Reset View nổi gọn ở góc dưới phải vùng bản đồ.
class MapFloatingControls extends StatelessWidget {
  final VoidCallback onResetView;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  const MapFloatingControls({
    super.key,
    required this.onResetView,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CinemaColors.backgroundSurface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: CinemaColors.border),
        boxShadow: CinemaColors.shadowLow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ControlIcon(
              tooltip: 'Thu nhỏ',
              icon: Icons.remove_rounded,
              onPressed: onZoomOut,
            ),
            Container(width: 1, height: 14, color: CinemaColors.border),
            _ControlIcon(
              tooltip: 'Phóng to',
              icon: Icons.add_rounded,
              onPressed: onZoomIn,
            ),
            Container(width: 1, height: 14, color: CinemaColors.border),
            _ControlIcon(
              tooltip: 'Xem toàn bộ phòng chiếu',
              icon: Icons.fullscreen_exit_rounded,
              onPressed: onResetView,
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlIcon extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  const _ControlIcon({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 33,
      height: 31,
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 16.5,
          color: CinemaColors.textSecondary,
        ),
      ),
    );
  }
}
