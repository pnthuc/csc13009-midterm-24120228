import 'package:material_ui/material_ui.dart';

/// Nút đặt lại góc nhìn (Reset View) chuẩn `IconButton` nổi của Meta Astryx.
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
      type: MaterialType.transparency,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
            tooltip: 'Thu nhỏ',
            onPressed: onZoomOut,
            icon: const Icon(Icons.remove, size: 18)),
        IconButton(
            tooltip: 'Phóng to',
            onPressed: onZoomIn,
            icon: const Icon(Icons.add, size: 18)),
        IconButton(
            tooltip: 'Xem toàn bộ phòng chiếu',
            onPressed: onResetView,
            icon: const Icon(Icons.center_focus_strong_outlined, size: 19)),
      ]),
    );
  }
}
