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
    return Material(
      color: CinemaColors.backgroundSurface,
      shape: const StadiumBorder(side: BorderSide(color: CinemaColors.border)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ControlIcon(
            tooltip: 'Thu nhỏ',
            icon: Icons.remove_rounded,
            onPressed: onZoomOut,
          ),
          _ControlIcon(
            tooltip: 'Phóng to',
            icon: Icons.add_rounded,
            onPressed: onZoomIn,
          ),
          Container(width: 1, height: 18, color: CinemaColors.borderEmphasized),
          _ControlIcon(
            tooltip: 'Xem toàn bộ phòng chiếu',
            icon: Icons.fit_screen_outlined,
            onPressed: onResetView,
          ),
        ],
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
      width: 44,
      height: 44,
      child: IconButton(
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(shape: const StadiumBorder()),
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 20,
          color: CinemaColors.textPrimary,
        ),
      ),
    );
  }
}
