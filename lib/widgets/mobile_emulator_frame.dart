import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Khung giả lập điện thoại (Pixel 8 Pro) tích hợp thanh đổi chủ đề Meta Astryx trên Desktop.
class MobileEmulatorFrame extends StatefulWidget {
  final Widget child;
  final AstryxThemeController? themeController;

  const MobileEmulatorFrame({
    super.key,
    required this.child,
    this.themeController,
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

    final tokens = AstryxTokens.of(context);

    return Material(
      color: tokens.backgroundBody,
      child: Column(
        children: [
          _buildEmulatorToolbar(tokens),
          Expanded(
            child: _usePhoneBezel
                ? _buildPhoneBezelViewport(outerMedia, tokens)
                : KeyedSubtree(
                    key: _appContentKey,
                    child: widget.child,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmulatorToolbar(AstryxTokens tokens) {
    final tc = widget.themeController;
    final sizeLabel =
        _usePhoneBezel ? (_isLandscape ? '880×412' : '412×880') : 'Toàn cửa sổ';

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: tokens.backgroundSurface,
        border: Border(bottom: BorderSide(color: tokens.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 960;

          return Row(
            children: [
              Icon(
                Icons.layers_outlined,
                color: tokens.accent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        _usePhoneBezel ? 'Khung điện thoại' : 'Bản xem thử',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: tokens.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isWide) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: tokens.neutralTrack,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          sizeLabel,
                          style: TextStyle(
                            color: tokens.textSecondary,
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
              Flexible(
                flex: 0,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (tc != null) ...[
                        _toolbarBtn(
                          icon: tokens.isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          label: tokens.isDark ? 'Sáng' : 'Tối',
                          tokens: tokens,
                          onTap: tc.toggleMode,
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (_usePhoneBezel) ...[
                        _toolbarBtn(
                          icon: Icons.screen_rotation_rounded,
                          label: _isLandscape ? 'Xoay dọc' : 'Xoay ngang',
                          primary: true,
                          tokens: tokens,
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
                        tokens: tokens,
                        onTap: () =>
                            setState(() => _usePhoneBezel = !_usePhoneBezel),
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

  Widget _toolbarBtn({
    required IconData icon,
    required String label,
    required AstryxTokens tokens,
    required VoidCallback onTap,
    bool primary = false,
  }) {
    final bg = primary ? tokens.accent : tokens.neutralTrack;
    final fg = primary ? tokens.onAccent : tokens.textPrimary;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(tokens.buttonRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(tokens.buttonRadius),
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: fg),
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

  Widget _buildPhoneBezelViewport(
    MediaQueryData outerMedia,
    AstryxTokens tokens,
  ) {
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
              color: const Color(0xFF14161A),
              borderRadius: BorderRadius.circular(44),
              border: Border.all(
                color: tokens.isDark
                    ? const Color(0xFF32363F)
                    : const Color(0xFF3E4450),
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 36,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(33),
              child: MediaQuery(
                data: outerMedia.copyWith(
                  size: Size(deviceW, deviceH),
                  padding: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                ),
                child: Column(
                  children: [
                    // Thanh trạng thái đồng bộ sáng/tối với Astryx Surface
                    Container(
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      color: tokens.backgroundSurface,
                      child: Row(
                        children: [
                          Text(
                            '9:41',
                            style: TextStyle(
                              color: tokens.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xFF0A0B0E),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.signal_cellular_alt_rounded,
                              size: 13, color: tokens.textPrimary),
                          const SizedBox(width: 4),
                          Icon(Icons.wifi_rounded,
                              size: 13, color: tokens.textPrimary),
                          const SizedBox(width: 4),
                          Icon(Icons.battery_full_rounded,
                              size: 13, color: tokens.textPrimary),
                        ],
                      ),
                    ),

                    Expanded(
                      child: KeyedSubtree(
                        key: _appContentKey,
                        child: widget.child,
                      ),
                    ),

                    // Thanh cử chỉ đáy
                    Container(
                      height: 16,
                      color: tokens.backgroundSurface,
                      alignment: Alignment.center,
                      child: Container(
                        width: 110,
                        height: 4,
                        decoration: BoxDecoration(
                          color: tokens.track,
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
