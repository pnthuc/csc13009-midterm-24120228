import 'package:flutter/material.dart';
import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';

/// Bảng chú thích (Legend) dạng Pill sáng tinh gọn, giải thích đầy đủ màu sắc, ký hiệu và trạng thái.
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
    final counts = widget.controller.statusCounts;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 5, 12, 4),
      color: const Color(0xFFF8FAFC),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Chú thích:',
                style: TextStyle(
                  color: Color(0xFF475569),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildLegendSwatch(
                        fillColor: const Color(0xFFDBEAFE),
                        borderColor: const Color(0xFF2563EB),
                        textColor: const Color(0xFF1E3A8A),
                        label: 'Thường 90k',
                      ),
                      const SizedBox(width: 10),
                      _buildLegendSwatch(
                        fillColor: const Color(0xFFFEF3C7),
                        borderColor: const Color(0xFFD97706),
                        textColor: const Color(0xFFB45309),
                        icon: Icons.star_rounded,
                        label: 'VIP 125k',
                      ),
                      const SizedBox(width: 10),
                      _buildLegendSwatch(
                        fillColor: const Color(0xFFFFE4E6),
                        borderColor: const Color(0xFFE11D48),
                        textColor: const Color(0xFFBE123C),
                        symbol: '••',
                        label: 'Đôi 240k',
                        isWide: true,
                      ),
                      const SizedBox(width: 10),
                      _buildLegendSwatch(
                        fillColor: const Color(0xFF10B981),
                        borderColor: const Color(0xFF047857),
                        textColor: Colors.white,
                        icon: Icons.check_rounded,
                        label:
                            'Đang chọn (${counts[SeatStatus.selected] ?? 0})',
                      ),
                      const SizedBox(width: 10),
                      _buildLegendSwatch(
                        fillColor: const Color(0xFFE2E8F0),
                        borderColor: const Color(0xFF94A3B8),
                        textColor: const Color(0xFF475569),
                        icon: Icons.close_rounded,
                        label: 'Đã đặt (${counts[SeatStatus.booked] ?? 0})',
                      ),
                      const SizedBox(width: 10),
                      _buildLegendSwatch(
                        fillColor: const Color(0xFFFEE2E2),
                        borderColor: const Color(0xFFEF4444),
                        textColor: const Color(0xFFB91C1C),
                        icon: Icons.priority_high_rounded,
                        label: 'Bảo trì (${counts[SeatStatus.locked] ?? 0})',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isExpanded ? 'Thu gọn' : 'Chi tiết',
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: const Color(0xFF2563EB),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_isExpanded) ...[
            const Divider(color: Color(0xFFE2E8F0), height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _buildDetailItem(
                  title: 'Khu A (Standard)',
                  desc: 'Hàng A–D (72 ghế đơn) • 90.000 ₫',
                  dotColor: const Color(0xFF2563EB),
                ),
                _buildDetailItem(
                  title: 'Khu B (VIP Atmos)',
                  desc: 'Hàng E–I (90 ghế VIP ★) • 125.000 ₫',
                  dotColor: const Color(0xFFD97706),
                ),
                _buildDetailItem(
                  title: 'Khu C (Sweetbox)',
                  desc: 'Hàng J–K (22 sofa đôi ••) • 240.000 ₫',
                  dotColor: const Color(0xFFE11D48),
                ),
                _buildDetailItem(
                  title: 'Tương tác',
                  desc: 'Chạm ghế trống để chọn (✓); chạm ghế Đã đặt (✕) hoặc Bảo trì (!) để xem thông tin',
                  dotColor: const Color(0xFF059669),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegendSwatch({
    required Color fillColor,
    required Color borderColor,
    required Color textColor,
    String symbol = '',
    IconData? icon,
    required String label,
    bool isWide = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isWide ? 22 : 16,
          height: 16,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 1.4),
          ),
          child: icon != null
              ? Icon(icon, size: 11, color: textColor)
              : (symbol.isNotEmpty
                  ? Text(
                      symbol,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    )
                  : null),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF334155),
            fontSize: 11.2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem({
    required String title,
    required String desc,
    required Color dotColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '$title: ',
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          desc,
          style: const TextStyle(
            color: Color(0xFF64748B),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
