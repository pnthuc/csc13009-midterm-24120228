import 'package:flutter/material.dart';
import '../controllers/cinema_map_controller.dart';
import '../models/seat_model.dart';

/// Bảng chú thích (Legend) giải thích đầy đủ màu sắc, ký hiệu, hình dạng và trạng thái.
/// Thiết kế gọn gàng, dễ truy cập, có thể thu gọn/mở rộng để không che khuất vùng bản đồ.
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
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xE60F172A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: Color(0xFF38BDF8),
              ),
              const SizedBox(width: 6),
              const Text(
                'Chú thích:',
                style: TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCompactLegendItem(
                        fillColor: const Color(0xFF172554),
                        borderColor: const Color(0xFF38BDF8),
                        symbol: '',
                        label: 'Thường (90k)',
                      ),
                      const SizedBox(width: 10),
                      _buildCompactLegendItem(
                        fillColor: const Color(0xFF451A03),
                        borderColor: const Color(0xFFF59E0B),
                        symbol: '★',
                        label: 'VIP (125k)',
                      ),
                      const SizedBox(width: 10),
                      _buildCompactLegendItem(
                        fillColor: const Color(0xFF500724),
                        borderColor: const Color(0xFFFB7185),
                        symbol: '••',
                        label: 'Ghế Đôi (240k)',
                        isWide: true,
                      ),
                      const SizedBox(width: 10),
                      _buildCompactLegendItem(
                        fillColor: const Color(0xFF059669),
                        borderColor: const Color(0xFF6EE7B7),
                        symbol: '✓',
                        label:
                            'Đang chọn (${counts[SeatStatus.selected] ?? 0})',
                      ),
                      const SizedBox(width: 10),
                      _buildCompactLegendItem(
                        fillColor: const Color(0xFF1E293B),
                        borderColor: const Color(0xFF475569),
                        symbol: '✕',
                        label: 'Đã đặt (${counts[SeatStatus.booked] ?? 0})',
                      ),
                      const SizedBox(width: 10),
                      _buildCompactLegendItem(
                        fillColor: const Color(0xFF281317),
                        borderColor: const Color(0xFF991B1B),
                        symbol: '!',
                        label: 'Bảo trì (${counts[SeatStatus.locked] ?? 0})',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(8),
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
                          color: Color(0xFF38BDF8),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: const Color(0xFF38BDF8),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_isExpanded) ...[
            const Divider(color: Color(0xFF1E293B), height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _buildDetailedExplanation(
                  title: 'Ghế Thường (Khu A)',
                  desc: 'Viền xanh Cyan • Hàng A–D • 90.000 đ/ghế',
                  color: const Color(0xFF38BDF8),
                ),
                _buildDetailedExplanation(
                  title: 'Ghế VIP Atmos (Khu B)',
                  desc: 'Viền vàng Gold + chấm ★ • Hàng E–I • 125.000 đ/ghế',
                  color: const Color(0xFFF59E0B),
                ),
                _buildDetailedExplanation(
                  title: 'Ghế Đôi Sweetbox (Khu C)',
                  desc: 'Sofa rộng gấp đôi + chấm đôi • Hàng J–K • 240.000 đ',
                  color: const Color(0xFFFB7185),
                ),
                _buildDetailedExplanation(
                  title: 'Đang chọn (✓)',
                  desc: 'Nền xanh lục bảo phát sáng + dấu tick ✓',
                  color: const Color(0xFF10B981),
                ),
                _buildDetailedExplanation(
                  title: 'Đã đặt (✕) & Bảo trì (!)',
                  desc: 'Không thể đặt; chạm để xem chi tiết vị trí',
                  color: const Color(0xFF94A3B8),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompactLegendItem({
    required Color fillColor,
    required Color borderColor,
    required String symbol,
    required String label,
    bool isWide = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isWide ? 24 : 16,
          height: 16,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(5),
              topRight: Radius.circular(5),
              bottomLeft: Radius.circular(3),
              bottomRight: Radius.circular(3),
            ),
            border: Border.all(color: borderColor, width: 1.5),
          ),
          child: symbol.isNotEmpty
              ? Text(
                  symbol,
                  style: TextStyle(
                    color: borderColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedExplanation({
    required String title,
    required String desc,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$title: ',
          style: const TextStyle(
            color: Color(0xFFF1F5F9),
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          desc,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}
