import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Khung giả lập Máy ảo Điện thoại Di động (Android Pixel 8 Pro Emulator) tông sáng hiện đại.
class MobileEmulatorFrame extends StatefulWidget {
  final Widget child;

  const MobileEmulatorFrame({
    super.key,
    required this.child,
  });

  @override
  State<MobileEmulatorFrame> createState() => _MobileEmulatorFrameState();
}

class _MobileEmulatorFrameState extends State<MobileEmulatorFrame> {
  bool _usePhoneBezel = true;
  bool _isLandscape = false;

  final GlobalKey _appContentKey = GlobalKey();

  static const double _phoneShortSide = 412.0;
  static const double _phoneLongSide = 880.0;

  @override
  Widget build(BuildContext context) {
    final outerMedia = MediaQuery.of(context);
    final isRealMobileScreen = outerMedia.size.shortestSide < 550;

    if (isRealMobileScreen) {
      return KeyedSubtree(
        key: _appContentKey,
        child: widget.child,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFE2E8F0),
      body: Column(
        children: [
          _buildEmulatorToolbar(),
          Expanded(
            child: _usePhoneBezel
                ? _buildPhoneBezelViewport(outerMedia)
                : KeyedSubtree(
                    key: _appContentKey,
                    child: widget.child,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmulatorToolbar() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFCBD5E1)),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.phone_android_rounded,
            color: Color(0xFF2563EB),
            size: 18,
          ),
          const SizedBox(width: 8),
          const Flexible(
            child: Text(
              'Android Emulator • Pixel 8 Pro (API 35)',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Text(
                _usePhoneBezel
                    ? (_isLandscape ? 'Ngang (880×412)' : 'Dọc (412×880)')
                    : 'Toàn cửa sổ',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF1D4ED8),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (_usePhoneBezel) ...[
            FilledButton.icon(
              onPressed: () {
                setState(() {
                  _isLandscape = !_isLandscape;
                });
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.screen_rotation_rounded, size: 15),
              label: Text(
                _isLandscape
                    ? 'Xoay về Dọc (Portrait)'
                    : 'Xoay Ngang (Landscape)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _usePhoneBezel = !_usePhoneBezel;
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF334155),
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: Icon(
              _usePhoneBezel
                  ? Icons.fullscreen_rounded
                  : Icons.smartphone_rounded,
              size: 16,
            ),
            label: Text(
              _usePhoneBezel ? 'Mở rộng Toàn cửa sổ' : 'Bật Khung Máy ảo',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneBezelViewport(MediaQueryData outerMedia) {
    final double deviceW = _isLandscape ? _phoneLongSide : _phoneShortSide;
    final double deviceH = _isLandscape ? _phoneShortSide : _phoneLongSide;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availW = math.max(200.0, constraints.maxWidth - 36.0);
        final availH = math.max(200.0, constraints.maxHeight - 28.0);

        final totalDeviceW = deviceW + 24.0;
        final totalDeviceH = deviceH + 24.0;
        final fitScale = math.min(
          1.0,
          math.min(availW / totalDeviceW, availH / totalDeviceH),
        );

        return Center(
          child: Transform.scale(
            scale: fitScale,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: totalDeviceW,
              height: totalDeviceH,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(42),
                border: Border.all(
                  color: const Color(0xFF64748B),
                  width: 2.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x330F172A),
                    blurRadius: 28,
                    spreadRadius: 2,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(31),
                child: MediaQuery(
                  data: outerMedia.copyWith(
                    size: Size(deviceW, deviceH),
                    padding: EdgeInsets.zero,
                    viewPadding: EdgeInsets.zero,
                  ),
                  child: Column(
                    children: [
                      // Thanh trạng thái Android sáng (Light Status Bar)
                      Container(
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        color: Colors.white,
                        child: Row(
                          children: [
                            const Text(
                              '9:41',
                              style: TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF0F172A),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.signal_cellular_alt_rounded,
                              size: 13,
                              color: Color(0xFF0F172A),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.wifi_rounded,
                              size: 13,
                              color: Color(0xFF0F172A),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.battery_full_rounded,
                              size: 13,
                              color: Color(0xFF059669),
                            ),
                          ],
                        ),
                      ),

                      // Nội dung ứng dụng Flutter chính
                      Expanded(
                        child: KeyedSubtree(
                          key: _appContentKey,
                          child: widget.child,
                        ),
                      ),

                      // Thanh điều hướng cử chỉ Android sáng ở đáy máy ảo
                      Container(
                        height: 14,
                        color: Colors.white,
                        alignment: Alignment.center,
                        child: Container(
                          width: 110,
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCBD5E1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
