import 'package:flutter/material.dart';

/// Cụm nút điều khiển nổi trên bản đồ: Phóng to (+), Thu nhỏ (-),
/// Hiển thị tỷ lệ % Zoom hiện tại, và nút Reset View (đưa sơ đồ về góc nhìn mặc định mượt mà).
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
      decoration: BoxDecoration(
        color: const Color(0xEB0F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIconButton(
            icon: Icons.add_rounded,
            tooltip: 'Phóng to (Zoom In)',
            onTap: onZoomIn,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: const BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: Color(0xFF1E293B)),
              ),
            ),
            child: Text(
              '$zoomPercent%',
              style: const TextStyle(
                color: Color(0xFF38BDF8),
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _buildIconButton(
            icon: Icons.remove_rounded,
            tooltip: 'Thu nhỏ (Zoom Out)',
            onTap: onZoomOut,
          ),
          const Divider(color: Color(0xFF1E293B), height: 1),
          Tooltip(
            message:
                'Reset View: Đưa về vị trí & tỷ lệ mặc định (giữ nguyên bộ lọc & ghế đang chọn)',
            child: InkWell(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
              onTap: onResetView,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.center_focus_strong_rounded,
                      size: 18,
                      color: Color(0xFFFACC15),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Reset',
                      style: TextStyle(
                        color: Color(0xFFFDE047),
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(
            icon,
            size: 20,
            color: const Color(0xFFE2E8F0),
          ),
        ),
      ),
    );
  }
}
