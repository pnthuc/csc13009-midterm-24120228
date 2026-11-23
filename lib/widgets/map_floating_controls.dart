import 'package:flutter/material.dart';

/// Thanh điều khiển Zoom & Reset View dạng Pill ngang nhỏ gọn (+ | 100% | − | Reset)
/// theo đúng thiết kế Mockup mới, không che khuất các cột ghế bên phải Canvas.
class MapFloatingControls extends StatelessWidget {
  final double currentScale;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetView;

  const MapFloatingControls({
    super.key,
    required this.currentScale,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetView,
  });

  @override
  Widget build(BuildContext context) {
    final zoomPercent = (currentScale * 100).round();

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFCBD5E1)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x180F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildButton(
            icon: Icons.remove_rounded,
            tooltip: 'Thu nhỏ (Zoom Out)',
            onTap: onZoomOut,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$zoomPercent%',
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _buildButton(
            icon: Icons.add_rounded,
            tooltip: 'Phóng to (Zoom In)',
            onTap: onZoomIn,
          ),
          Container(
            width: 1,
            height: 18,
            color: const Color(0xFFE2E8F0),
            margin: const EdgeInsets.symmetric(horizontal: 4),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onResetView,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(
                'Reset',
                style: TextStyle(
                  color: Color(0xFF2563EB),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            icon,
            size: 18,
            color: const Color(0xFF1E293B),
          ),
        ),
      ),
    );
  }
}
