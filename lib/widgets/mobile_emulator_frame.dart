import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Khung giả lập điện thoại trên màn hình rộng (bảo toàn trạng thái bằng GlobalKey).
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
  bool _usePhoneBezel = false;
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

    return Material(
      color: CinemaColors.backgroundMuted,
      child: Column(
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
    final sizeLabel =
        _usePhoneBezel ? (_isLandscape ? '880×412' : '412×880') : 'Toàn cửa sổ';

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: CinemaColors.backgroundSurface,
        border: Border(bottom: BorderSide(color: CinemaColors.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 720;

          return Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        _usePhoneBezel ? 'Khung điện thoại' : 'Bản xem thử',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CinemaColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isWide) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: CinemaColors.neutralTrack,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          sizeLabel,
                          style: const TextStyle(
                            color: CinemaColors.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            fontFeatures: AppTheme.tabular,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_usePhoneBezel) ...[
                    _toolbarBtn(
                      icon: Icons.screen_rotation_rounded,
                      label: _isLandscape ? 'Xoay dọc' : 'Xoay ngang',
                      primary: true,
                      onTap: () =>
                          setState(() => _isLandscape = !_isLandscape),
                    ),
                    const SizedBox(width: 8),
                  ],
                  _toolbarBtn(
                    icon: _usePhoneBezel
                        ? Icons.fullscreen_rounded
                        : Icons.smartphone_rounded,
                    label: _usePhoneBezel ? 'Toàn cửa sổ' : 'Khung máy ảo',
                    onTap: () =>
                        setState(() => _usePhoneBezel = !_usePhoneBezel),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _toolbarBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool primary = false,
  }) {
    final bg = primary ? CinemaColors.accent : CinemaColors.neutralTrack;
    final fg = primary ? CinemaColors.onAccent : CinemaColors.textPrimary;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          height: 31,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14.5, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneBezelViewport(MediaQueryData outerMedia) {
    final double deviceW = _isLandscape ? _phoneLongSide : _phoneShortSide;
    final double deviceH = _isLandscape ? _phoneShortSide : _phoneLongSide;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            width: deviceW + 24,
            height: deviceH + 24,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFF181C24),
              borderRadius: BorderRadius.circular(46),
              border: Border.all(
                color: const Color(0xFF323946),
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x280F172A),
                  blurRadius: 36,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: MediaQuery(
                data: outerMedia.copyWith(
                  size: Size(deviceW, deviceH),
                  padding: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                ),
                child: Column(
                  children: [
                    Container(
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      color: CinemaColors.backgroundBody,
                      child: Row(
                        children: [
                          const Text(
                            '9:41',
                            style: TextStyle(
                              color: CinemaColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFF11151C),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.signal_cellular_alt_rounded,
                            size: 13,
                            color: CinemaColors.textPrimary,
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.wifi_rounded,
                            size: 13,
                            color: CinemaColors.textPrimary,
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.battery_full_rounded,
                            size: 13,
                            color: CinemaColors.textPrimary,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: KeyedSubtree(
                        key: _appContentKey,
                        child: widget.child,
                      ),
                    ),
                    Container(
                      height: 16,
                      color: CinemaColors.backgroundSurface,
                      alignment: Alignment.center,
                      child: Container(
                        width: 112,
                        height: 4,
                        decoration: BoxDecoration(
                          color: CinemaColors.track,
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
      ),
    );
  }
}
