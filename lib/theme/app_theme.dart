import 'package:material_ui/material_ui.dart';

/// Các bộ chủ đề chính thức của hệ thống thiết kế Meta Astryx (`@astryxdesign`).
enum AstryxPreset {
  core('Astryx', 'Meta Blue'),
  neutral('Neutral', 'Monochrome'),
  matcha('Matcha', 'Botanical'),
  butter('Butter', 'Warm Gold');

  final String label;
  final String subtitle;
  const AstryxPreset(this.label, this.subtitle);
}

/// Bộ điều khiển cascade chủ đề kiểu Astryx: đổi `preset` hoặc `themeMode`
/// sẽ cập nhật tức thì toàn bộ token (UI + Canvas) ở thời điểm vẽ.
class AstryxThemeController extends ChangeNotifier {
  AstryxThemeController({
    AstryxPreset initialPreset = AstryxPreset.core,
    ThemeMode initialMode = ThemeMode.light,
  })  : _preset = initialPreset,
        _mode = initialMode;

  AstryxPreset _preset;
  ThemeMode _mode;

  AstryxPreset get preset => _preset;
  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void setPreset(AstryxPreset next) {
    if (_preset == next) return;
    _preset = next;
    notifyListeners();
  }

  void cyclePreset() {
    const values = AstryxPreset.values;
    _preset = values[(_preset.index + 1) % values.length];
    notifyListeners();
  }

  void toggleMode() {
    _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setMode(ThemeMode next) {
    if (_mode == next) return;
    _mode = next;
    notifyListeners();
  }
}

/// Cặp màu phân loại (Categorical / Status token) theo chuẩn `@astryxdesign/core`:
/// nền nhạt (`bg`), viền (`border`), biểu tượng/nhấn (`accent`), chữ (`text`).
@immutable
class AstryxTone {
  final Color bg;
  final Color border;
  final Color accent;
  final Color text;

  const AstryxTone({
    required this.bg,
    required this.border,
    required this.accent,
    required this.text,
  });

  static AstryxTone lerp(AstryxTone a, AstryxTone b, double t) => AstryxTone(
        bg: Color.lerp(a.bg, b.bg, t)!,
        border: Color.lerp(a.border, b.border, t)!,
        accent: Color.lerp(a.accent, b.accent, t)!,
        text: Color.lerp(a.text, b.text, t)!,
      );
}

/// Toàn bộ Design Tokens của Meta Astryx (`tokens.stylex.ts` & `@astryxdesign/themes/*`).
@immutable
class AstryxTokens extends ThemeExtension<AstryxTokens> {
  final String id;
  final bool isDark;

  // Surfaces & Backgrounds
  final Color backgroundBody;
  final Color backgroundSurface;
  final Color backgroundCard;
  final Color backgroundPopover;
  final Color backgroundMuted;
  final Color canvasFloor;
  final Color neutralTrack;

  // Accent & Brand
  final Color accent;
  final Color onAccent;
  final Color accentMuted;
  final Color selectionRing;

  // Text & Icons
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color textAccent;

  // Borders & Channels
  final Color border;
  final Color borderEmphasized;
  final Color track;
  final Color rimInset;

  // Semantic Status
  final Color success;
  final Color onSuccess;
  final Color error;
  final Color onError;
  final AstryxTone errorTone;
  final AstryxTone infoTone;
  final AstryxTone successTone;

  // Categorical Seat / Zone Tones (Blue = Standard, Orange = VIP, Pink = Sweetbox)
  final AstryxTone blueTone;
  final AstryxTone orangeTone;
  final AstryxTone pinkTone;
  final AstryxTone grayTone;

  // Radii (`--radius-*` + component overrides)
  final double radiusInner;
  final double radiusElement;
  final double radiusContainer;
  final double radiusPage;
  final double buttonRadius;

  // Shadows (`--shadow-low`, `--shadow-med`, `--shadow-high`)
  final List<BoxShadow> shadowLow;
  final List<BoxShadow> shadowMed;
  final List<BoxShadow> shadowHigh;

  const AstryxTokens({
    required this.id,
    required this.isDark,
    required this.backgroundBody,
    required this.backgroundSurface,
    required this.backgroundCard,
    required this.backgroundPopover,
    required this.backgroundMuted,
    required this.canvasFloor,
    required this.neutralTrack,
    required this.accent,
    required this.onAccent,
    required this.accentMuted,
    required this.selectionRing,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.textAccent,
    required this.border,
    required this.borderEmphasized,
    required this.track,
    required this.rimInset,
    required this.success,
    required this.onSuccess,
    required this.error,
    required this.onError,
    required this.errorTone,
    required this.infoTone,
    required this.successTone,
    required this.blueTone,
    required this.orangeTone,
    required this.pinkTone,
    required this.grayTone,
    required this.radiusInner,
    required this.radiusElement,
    required this.radiusContainer,
    required this.radiusPage,
    required this.buttonRadius,
    required this.shadowLow,
    required this.shadowMed,
    required this.shadowHigh,
  });

  static AstryxTokens of(BuildContext context) =>
      Theme.of(context).extension<AstryxTokens>() ??
      AstryxTokens.resolve(AstryxPreset.core, Brightness.light);

  /// Khởi tạo bộ token chính xác từ mã nguồn `meta/astryx`.
  static AstryxTokens resolve(AstryxPreset preset, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    switch (preset) {
      case AstryxPreset.core:
        return dark ? _coreDark : _coreLight;
      case AstryxPreset.neutral:
        return dark ? _neutralDark : _neutralLight;
      case AstryxPreset.matcha:
        return dark ? _matchaDark : _matchaLight;
      case AstryxPreset.butter:
        return dark ? _butterDark : _butterLight;
    }
  }

  // ===========================================================================
  // 1. ASTRYX CORE (Meta Default — `packages/core/src/theme/tokens.stylex.ts`)
  // ===========================================================================
  static const _coreLight = AstryxTokens(
    id: 'core_light',
    isDark: false,
    backgroundBody: Color(0xFFFAF8F5),
    backgroundSurface: Color(0xFFFFFFFF),
    backgroundCard: Color(0xFFFFFFFF),
    backgroundPopover: Color(0xFFFFFFFF),
    backgroundMuted: Color(0xFFF3EFEA),
    canvasFloor: Color(0xFFF5F2EC),
    neutralTrack: Color(0x17053659),
    accent: Color(0xFFA32543),
    onAccent: Color(0xFFFFFFFF),
    accentMuted: Color(0x19A32543),
    selectionRing: Color(0x77BF3656),
    textPrimary: Color(0xFF241E24),
    textSecondary: Color(0xFF655B60),
    textDisabled: Color(0xFF776F73),
    textAccent: Color(0xFFA32543),
    border: Color(0x23716162),
    borderEmphasized: Color(0xFFD7CCC9),
    track: Color(0xFFD7CCC9),
    rimInset: Colors.transparent,
    success: Color(0xFF0D8626),
    onSuccess: Color(0xFFFFFFFF),
    error: Color(0xFFE3193B),
    onError: Color(0xFFFFFFFF),
    errorTone: AstryxTone(
      bg: Color(0xFFF7EBEA),
      border: Color(0xFFF39AA8),
      accent: Color(0xFFE3193B),
      text: Color(0xFF8C081E),
    ),
    infoTone: AstryxTone(
      bg: Color(0xFFE6F1FE),
      border: Color(0xFF8CC0FA),
      accent: Color(0xFFA32543),
      text: Color(0xFF2C5059),
    ),
    successTone: AstryxTone(
      bg: Color(0xFFE5F6EA),
      border: Color(0xFF88D49B),
      accent: Color(0xFF0D8626),
      text: Color(0xFF09441F),
    ),
    blueTone: AstryxTone(
      bg: Color(0xFFD6EAEB),
      border: Color(0xFF6D9CA4),
      accent: Color(0xFF467B82),
      text: Color(0xFF2C5059),
    ),
    orangeTone: AstryxTone(
      bg: Color(0xFFFFE6C5),
      border: Color(0xFFC99763),
      accent: Color(0xFFA66B32),
      text: Color(0xFF6B2203),
    ),
    pinkTone: AstryxTone(
      bg: Color(0xFFEADFF1),
      border: Color(0xFFB593C4),
      accent: Color(0xFF815A8F),
      text: Color(0xFF543D62),
    ),
    grayTone: AstryxTone(
      bg: Color(0xFFE4E0DD),
      border: Color(0xFFC6C0BC),
      accent: Color(0xFF647685),
      text: Color(0xFF655D61),
    ),
    radiusInner: 6,
    radiusElement: 8,
    radiusContainer: 12,
    radiusPage: 24,
    buttonRadius: 8,
    shadowLow: [
      BoxShadow(color: Color(0x12053659), blurRadius: 3, offset: Offset(0, 1)),
      BoxShadow(color: Color(0x0D053659), blurRadius: 8, offset: Offset(0, 2)),
    ],
    shadowMed: [
      BoxShadow(color: Color(0x14053659), blurRadius: 4, offset: Offset(0, 1)),
      BoxShadow(color: Color(0x14053659), blurRadius: 12, offset: Offset(0, 4)),
    ],
    shadowHigh: [
      BoxShadow(color: Color(0x14053659), blurRadius: 6, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x1C053659), blurRadius: 24, offset: Offset(0, 8)),
    ],
  );

  static const _coreDark = AstryxTokens(
    id: 'core_dark',
    isDark: true,
    backgroundBody: Color(0xFF10121B),
    backgroundSurface: Color(0xFF191D29),
    backgroundCard: Color(0xFF131621),
    backgroundPopover: Color(0xFF28292C),
    backgroundMuted: Color(0xFF16171A),
    canvasFloor: Color(0xFF131621),
    neutralTrack: Color(0x28DFE2E5),
    accent: Color(0xFFF3C678),
    onAccent: Color(0xFF211C16),
    accentMuted: Color(0x35F3C678),
    selectionRing: Color(0xB8F3C678),
    textPrimary: Color(0xFFF6F3ED),
    textSecondary: Color(0xFFB7BBCC),
    textDisabled: Color(0xFF939AAC),
    textAccent: Color(0xFF86C8DF),
    border: Color(0x1FF2F4F6),
    borderEmphasized: Color(0xFF494D53),
    track: Color(0xFF5A5E66),
    rimInset: Color(0x1FFFFFFF),
    success: Color(0xFF26A756),
    onSuccess: Color(0xFF211C16),
    error: Color(0xFFF5394F),
    onError: Color(0xFF0A1317),
    errorTone: AstryxTone(
      bg: Color(0xFF351C21),
      border: Color(0xFFA83244),
      accent: Color(0xFFF5394F),
      text: Color(0xFFFFB2B8),
    ),
    infoTone: AstryxTone(
      bg: Color(0xFF192B42),
      border: Color(0xFF2678D9),
      accent: Color(0xFF86C8DF),
      text: Color(0xFFAFD7FF),
    ),
    successTone: AstryxTone(
      bg: Color(0xFF183022),
      border: Color(0xFF268B4C),
      accent: Color(0xFF26A756),
      text: Color(0xFFA5F690),
    ),
    blueTone: AstryxTone(
      bg: Color(0xFF254D64),
      border: Color(0xFF5996AD),
      accent: Color(0xFF86C8DF),
      text: Color(0xFFAFD7FF),
    ),
    orangeTone: AstryxTone(
      bg: Color(0xFF593739),
      border: Color(0xFFB16C60),
      accent: Color(0xFFE99B86),
      text: Color(0xFFFFC8B6),
    ),
    pinkTone: AstryxTone(
      bg: Color(0xFF493251),
      border: Color(0xFF996DAB),
      accent: Color(0xFFD8A9E1),
      text: Color(0xFFFEADE3),
    ),
    grayTone: AstryxTone(
      bg: Color(0xFF252834),
      border: Color(0xFF474B59),
      accent: Color(0xFF939AAC),
      text: Color(0xFF7B818A),
    ),
    radiusInner: 6,
    radiusElement: 8,
    radiusContainer: 12,
    radiusPage: 24,
    buttonRadius: 8,
    shadowLow: [
      BoxShadow(color: Color(0x44000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4)),
    ],
    shadowMed: [
      BoxShadow(color: Color(0x55000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x80000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
    shadowHigh: [
      BoxShadow(color: Color(0x80000000), blurRadius: 6, offset: Offset(0, 4)),
      BoxShadow(color: Color(0xB3000000), blurRadius: 24, offset: Offset(0, 12)),
    ],
  );

  // ===========================================================================
  // 2. ASTRYX NEUTRAL (`@astryxdesign/theme-neutral` — `neutralTheme.ts`)
  // ===========================================================================
  static const _neutralLight = AstryxTokens(
    id: 'neutral_light',
    isDark: false,
    backgroundBody: Color(0xFFF1F1F1),
    backgroundSurface: Color(0xFFFFFFFF),
    backgroundCard: Color(0xFFFFFFFF),
    backgroundPopover: Color(0xFFFFFFFF),
    backgroundMuted: Color(0xFFF1F1F1),
    canvasFloor: Color(0xFFF7F7F7),
    neutralTrack: Color(0x12000000),
    accent: Color(0xFF1B1B1B),
    onAccent: Color(0xFFFFFFFF),
    accentMuted: Color(0xFFD4D4D4),
    selectionRing: Color(0x660074E2),
    textPrimary: Color(0xFF111111),
    textSecondary: Color(0xFF525252),
    textDisabled: Color(0xFF919191),
    textAccent: Color(0xFF1B1B1B),
    border: Color(0x18000000),
    borderEmphasized: Color(0xFFD4D4D4),
    track: Color(0xFFD4D4D4),
    rimInset: Colors.transparent,
    success: Color(0xFF198100),
    onSuccess: Color(0xFFFFFFFF),
    error: Color(0xFFC9303A),
    onError: Color(0xFFFFFFFF),
    errorTone: AstryxTone(
      bg: Color(0xFFFFEAE8),
      border: Color(0xFFFFAEA7),
      accent: Color(0xFFC9303A),
      text: Color(0xFF76000C),
    ),
    infoTone: AstryxTone(
      bg: Color(0xFFE6F0FF),
      border: Color(0xFFA1CAFF),
      accent: Color(0xFF0074E2),
      text: Color(0xFF003978),
    ),
    successTone: AstryxTone(
      bg: Color(0xFFE4F4E4),
      border: Color(0xFFA4D6A3),
      accent: Color(0xFF198100),
      text: Color(0xFF00490B),
    ),
    blueTone: AstryxTone(
      bg: Color(0xFFE5F0FF),
      border: Color(0xFF7CB6FF),
      accent: Color(0xFF0067CE),
      text: Color(0xFF003978),
    ),
    orangeTone: AstryxTone(
      bg: Color(0xFFFFEFE3),
      border: Color(0xFFFFB27D),
      accent: Color(0xFFD96400),
      text: Color(0xFF622700),
    ),
    pinkTone: AstryxTone(
      bg: Color(0xFFFFE9F2),
      border: Color(0xFFFC96C2),
      accent: Color(0xFFD42C7B),
      text: Color(0xFF70003F),
    ),
    grayTone: AstryxTone(
      bg: Color(0xFFECECEC),
      border: Color(0xFFD4D4D4),
      accent: Color(0xFF6A6A6A),
      text: Color(0xFF6A6A6A),
    ),
    radiusInner: 6,
    radiusElement: 10,
    radiusContainer: 12,
    radiusPage: 28,
    buttonRadius: 10,
    shadowLow: [
      BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x18000000), blurRadius: 8, offset: Offset(0, 4)),
    ],
    shadowMed: [
      BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
    shadowHigh: [
      BoxShadow(color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 4)),
      BoxShadow(color: Color(0x26000000), blurRadius: 24, offset: Offset(0, 12)),
    ],
  );

  static const _neutralDark = AstryxTokens(
    id: 'neutral_dark',
    isDark: true,
    backgroundBody: Color(0xFF141414),
    backgroundSurface: Color(0xFF222222),
    backgroundCard: Color(0xFF1B1B1B),
    backgroundPopover: Color(0xFF262626),
    backgroundMuted: Color(0xFF1B1B1B),
    canvasFloor: Color(0xFF171717),
    neutralTrack: Color(0x24FFFFFF),
    accent: Color(0xFFF1F1F1),
    onAccent: Color(0xFF111111),
    accentMuted: Color(0xFF474747),
    selectionRing: Color(0x8088BCFF),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA8A8A8),
    textDisabled: Color(0xFF666666),
    textAccent: Color(0xFFF1F1F1),
    border: Color(0x1FFFFFFF),
    borderEmphasized: Color(0xFF525252),
    track: Color(0xFF525252),
    rimInset: Color(0x1FFFFFFF),
    success: Color(0xFF64AF4C),
    onSuccess: Color(0xFF111111),
    error: Color(0xFFFF705D),
    onError: Color(0xFF111111),
    errorTone: AstryxTone(
      bg: Color(0xFF3E2220),
      border: Color(0xFFBE5852),
      accent: Color(0xFFFF705D),
      text: Color(0xFFFFAEA7),
    ),
    infoTone: AstryxTone(
      bg: Color(0xFF1F324B),
      border: Color(0xFF5AA0F8),
      accent: Color(0xFF6D9CFE),
      text: Color(0xFFA1CAFF),
    ),
    successTone: AstryxTone(
      bg: Color(0xFF233623),
      border: Color(0xFF6AB26B),
      accent: Color(0xFF64AF4C),
      text: Color(0xFFAAD4A9),
    ),
    blueTone: AstryxTone(
      bg: Color(0xFF22354E),
      border: Color(0xFF5AA0F8),
      accent: Color(0xFF6D9CFE),
      text: Color(0xFFA1CAFF),
    ),
    orangeTone: AstryxTone(
      bg: Color(0xFF3E2A1E),
      border: Color(0xFFDF843F),
      accent: Color(0xFFDF843F),
      text: Color(0xFFFFB37E),
    ),
    pinkTone: AstryxTone(
      bg: Color(0xFF422230),
      border: Color(0xFFD96494),
      accent: Color(0xFFFD92BD),
      text: Color(0xFFFFA9CA),
    ),
    grayTone: AstryxTone(
      bg: Color(0xFF262626),
      border: Color(0xFF383838),
      accent: Color(0xFF787878),
      text: Color(0xFF888888),
    ),
    radiusInner: 6,
    radiusElement: 10,
    radiusContainer: 12,
    radiusPage: 28,
    buttonRadius: 10,
    shadowLow: [
      BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4)),
    ],
    shadowMed: [
      BoxShadow(color: Color(0x59000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x80000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
    shadowHigh: [
      BoxShadow(color: Color(0x80000000), blurRadius: 6, offset: Offset(0, 4)),
      BoxShadow(color: Color(0xB3000000), blurRadius: 24, offset: Offset(0, 12)),
    ],
  );

  // ===========================================================================
  // 3. ASTRYX MATCHA (`@astryxdesign/theme-matcha` — `matchaTheme.ts`)
  // ===========================================================================
  static const _matchaLight = AstryxTokens(
    id: 'matcha_light',
    isDark: false,
    backgroundBody: Color(0xFFF0F0E0),
    backgroundSurface: Color(0xFFFFFFFF),
    backgroundCard: Color(0xFFFFFFFF),
    backgroundPopover: Color(0xFFFFFFFF),
    backgroundMuted: Color(0xFFF0F0E0),
    canvasFloor: Color(0xFFF8F8EE),
    neutralTrack: Color(0x173E481D),
    accent: Color(0xFF3E481D),
    onAccent: Color(0xFFFFFFFF),
    accentMuted: Color(0x223E481D),
    selectionRing: Color(0x664D9900),
    textPrimary: Color(0xFF2D3612),
    textSecondary: Color(0xFF5A6B2A),
    textDisabled: Color(0xFF9AA680),
    textAccent: Color(0xFF3E481D),
    border: Color(0xFFD6DEC5),
    borderEmphasized: Color(0xFFB7C29E),
    track: Color(0xFFC0CBA9),
    rimInset: Colors.transparent,
    success: Color(0xFF4D9900),
    onSuccess: Color(0xFFFFFFFF),
    error: Color(0xFFCC2929),
    onError: Color(0xFFFFFFFF),
    errorTone: AstryxTone(
      bg: Color(0xFFFCE8E6),
      border: Color(0xFFE58C85),
      accent: Color(0xFFCC2929),
      text: Color(0xFF8C1414),
    ),
    infoTone: AstryxTone(
      bg: Color(0xFFE7EFF7),
      border: Color(0xFF7FA3C9),
      accent: Color(0xFF3A5E8C),
      text: Color(0xFF2E4A6E),
    ),
    successTone: AstryxTone(
      bg: Color(0xFFE7F3D8),
      border: Color(0xFF86B856),
      accent: Color(0xFF4D9900),
      text: Color(0xFF346A00),
    ),
    blueTone: AstryxTone(
      bg: Color(0xFFE6F0EC),
      border: Color(0xFF6BA693),
      accent: Color(0xFF2E6B5A),
      text: Color(0xFF245546),
    ),
    orangeTone: AstryxTone(
      bg: Color(0xFFFAF0DF),
      border: Color(0xFFD69B56),
      accent: Color(0xFFC47620),
      text: Color(0xFF6A5031),
    ),
    pinkTone: AstryxTone(
      bg: Color(0xFFF9EAEF),
      border: Color(0xFFD67E9A),
      accent: Color(0xFFC44A70),
      text: Color(0xFF7A2842),
    ),
    grayTone: AstryxTone(
      bg: Color(0xFFECEEE2),
      border: Color(0xFFD2D8C3),
      accent: Color(0xFF707E46),
      text: Color(0xFF6E7A4D),
    ),
    radiusInner: 6,
    radiusElement: 12,
    radiusContainer: 18,
    radiusPage: 32,
    buttonRadius: 999,
    shadowLow: [
      BoxShadow(color: Color(0x103E481D), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x183E481D), blurRadius: 8, offset: Offset(0, 4)),
    ],
    shadowMed: [
      BoxShadow(color: Color(0x123E481D), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x1C3E481D), blurRadius: 12, offset: Offset(0, 4)),
    ],
    shadowHigh: [
      BoxShadow(color: Color(0x1A3E481D), blurRadius: 6, offset: Offset(0, 4)),
      BoxShadow(color: Color(0x263E481D), blurRadius: 24, offset: Offset(0, 12)),
    ],
  );

  static const _matchaDark = AstryxTokens(
    id: 'matcha_dark',
    isDark: true,
    backgroundBody: Color(0xFF12140E),
    backgroundSurface: Color(0xFF1A1C14),
    backgroundCard: Color(0xFF1E2016),
    backgroundPopover: Color(0xFF24271B),
    backgroundMuted: Color(0xFF161811),
    canvasFloor: Color(0xFF161811),
    neutralTrack: Color(0x26C0CBA9),
    accent: Color(0xFFC0CBA9),
    onAccent: Color(0xFF252C10),
    accentMuted: Color(0x33C0CBA9),
    selectionRing: Color(0x8092AF6A),
    textPrimary: Color(0xFFDCE3CE),
    textSecondary: Color(0xFFA8BF6A),
    textDisabled: Color(0xFF5A6440),
    textAccent: Color(0xFFC0CBA9),
    border: Color(0x24C0CBA9),
    borderEmphasized: Color(0xFF5A6440),
    track: Color(0xFF5A6440),
    rimInset: Color(0x1EC0CBA9),
    success: Color(0xFF6DBF2A),
    onSuccess: Color(0xFF12140E),
    error: Color(0xFFFF5C5C),
    onError: Color(0xFF12140E),
    errorTone: AstryxTone(
      bg: Color(0xFF3A1E1E),
      border: Color(0xFFC44D4D),
      accent: Color(0xFFFF5C5C),
      text: Color(0xFFFF9E9E),
    ),
    infoTone: AstryxTone(
      bg: Color(0xFF1E2C3B),
      border: Color(0xFF6894BD),
      accent: Color(0xFF8DBCE0),
      text: Color(0xFFA7C9E3),
    ),
    successTone: AstryxTone(
      bg: Color(0xFF233318),
      border: Color(0xFF6DBF2A),
      accent: Color(0xFF80D43A),
      text: Color(0xFFB3E884),
    ),
    blueTone: AstryxTone(
      bg: Color(0xFF1C3029),
      border: Color(0xFF4CA387),
      accent: Color(0xFF5AB898),
      text: Color(0xFF8ADBC0),
    ),
    orangeTone: AstryxTone(
      bg: Color(0xFF362919),
      border: Color(0xFFC78636),
      accent: Color(0xFFD4903A),
      text: Color(0xFFF2BE79),
    ),
    pinkTone: AstryxTone(
      bg: Color(0xFF382028),
      border: Color(0xFFC96886),
      accent: Color(0xFFE07A9A),
      text: Color(0xFFF7A8C0),
    ),
    grayTone: AstryxTone(
      bg: Color(0xFF24271C),
      border: Color(0xFF383D2C),
      accent: Color(0xFF707E46),
      text: Color(0xFF828F5E),
    ),
    radiusInner: 6,
    radiusElement: 12,
    radiusContainer: 18,
    radiusPage: 32,
    buttonRadius: 999,
    shadowLow: [
      BoxShadow(color: Color(0x44000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4)),
    ],
    shadowMed: [
      BoxShadow(color: Color(0x55000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x80000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
    shadowHigh: [
      BoxShadow(color: Color(0x80000000), blurRadius: 6, offset: Offset(0, 4)),
      BoxShadow(color: Color(0xB3000000), blurRadius: 24, offset: Offset(0, 12)),
    ],
  );

  // ===========================================================================
  // 4. ASTRYX BUTTER (`@astryxdesign/theme-butter` — `butterTheme.ts`)
  // ===========================================================================
  static const _butterLight = AstryxTokens(
    id: 'butter_light',
    isDark: false,
    backgroundBody: Color(0xFFFDFBE4),
    backgroundSurface: Color(0xFFFFFFFF),
    backgroundCard: Color(0xFFFFFFFF),
    backgroundPopover: Color(0xFFFFFFFF),
    backgroundMuted: Color(0xFFF3F2E2),
    canvasFloor: Color(0xFFFAF8E8),
    neutralTrack: Color(0x161D1C11),
    accent: Color(0xFF225BFF),
    onAccent: Color(0xFFFFFFFF),
    accentMuted: Color(0x28225BFF),
    selectionRing: Color(0x66225BFF),
    textPrimary: Color(0xFF1D1C11),
    textSecondary: Color(0xFF605F52),
    textDisabled: Color(0xFFADAC9E),
    textAccent: Color(0xFF225BFF),
    border: Color(0xFFE5E3D4),
    borderEmphasized: Color(0xFFC7C4B2),
    track: Color(0xFFD6D3B8),
    rimInset: Colors.transparent,
    success: Color(0xFF2E7D32),
    onSuccess: Color(0xFFFFFFFF),
    error: Color(0xFFD84326),
    onError: Color(0xFFFFFFFF),
    errorTone: AstryxTone(
      bg: Color(0xFFFFECE7),
      border: Color(0xFFFFB09B),
      accent: Color(0xFFE56241),
      text: Color(0xFF6F1400),
    ),
    infoTone: AstryxTone(
      bg: Color(0xFFDBE1FF),
      border: Color(0xFF94A8FF),
      accent: Color(0xFF225BFF),
      text: Color(0xFF203A6C),
    ),
    successTone: AstryxTone(
      bg: Color(0xFFCAEEC8),
      border: Color(0xFF7BBF7A),
      accent: Color(0xFF2E7D32),
      text: Color(0xFF004A05),
    ),
    blueTone: AstryxTone(
      bg: Color(0xFFE4E9FF),
      border: Color(0xFF8EA2F8),
      accent: Color(0xFF225BFF),
      text: Color(0xFF203A6C),
    ),
    orangeTone: AstryxTone(
      bg: Color(0xFFFFF3BA),
      border: Color(0xFFDFCF5B),
      accent: Color(0xFF958500),
      text: Color(0xFF443C00),
    ),
    pinkTone: AstryxTone(
      bg: Color(0xFFFFE6FA),
      border: Color(0xFFE49CDC),
      accent: Color(0xFFB52B9E),
      text: Color(0xFF6C0A68),
    ),
    grayTone: AstryxTone(
      bg: Color(0xFFEFEEE0),
      border: Color(0xFFD8D6C5),
      accent: Color(0xFF79786A),
      text: Color(0xFF605F52),
    ),
    radiusInner: 6,
    radiusElement: 8,
    radiusContainer: 12,
    radiusPage: 24,
    buttonRadius: 8,
    shadowLow: [
      BoxShadow(color: Color(0x101D1C11), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x181D1C11), blurRadius: 8, offset: Offset(0, 4)),
    ],
    shadowMed: [
      BoxShadow(color: Color(0x121D1C11), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x1C1D1C11), blurRadius: 12, offset: Offset(0, 4)),
    ],
    shadowHigh: [
      BoxShadow(color: Color(0x1A1D1C11), blurRadius: 6, offset: Offset(0, 4)),
      BoxShadow(color: Color(0x261D1C11), blurRadius: 24, offset: Offset(0, 12)),
    ],
  );

  static const _butterDark = AstryxTokens(
    id: 'butter_dark',
    isDark: true,
    backgroundBody: Color(0xFF1C140E),
    backgroundSurface: Color(0xFF281D15),
    backgroundCard: Color(0xFF231912),
    backgroundPopover: Color(0xFF33251B),
    backgroundMuted: Color(0xFF1F1610),
    canvasFloor: Color(0xFF1F1711),
    neutralTrack: Color(0x24F3F2E2),
    accent: Color(0xFFFDEE8C),
    onAccent: Color(0xFF1D1C11),
    accentMuted: Color(0x3DFDEE8C),
    selectionRing: Color(0x80FDEE8C),
    textPrimary: Color(0xFFF3F2E2),
    textSecondary: Color(0xFFC2BFB0),
    textDisabled: Color(0xFF787365),
    textAccent: Color(0xFFFDEE8C),
    border: Color(0x26F3F2E2),
    borderEmphasized: Color(0xFF725538),
    track: Color(0xFF605F52),
    rimInset: Color(0x1FF3F2E2),
    success: Color(0xFF83BC82),
    onSuccess: Color(0xFF131107),
    error: Color(0xFFFF8A70),
    onError: Color(0xFF1D1C11),
    errorTone: AstryxTone(
      bg: Color(0xFF421F18),
      border: Color(0xFFC95A42),
      accent: Color(0xFFFF8A70),
      text: Color(0xFFFFC5B5),
    ),
    infoTone: AstryxTone(
      bg: Color(0xFF222D48),
      border: Color(0xFF648DF0),
      accent: Color(0xFF81A9FF),
      text: Color(0xFFDBE1FF),
    ),
    successTone: AstryxTone(
      bg: Color(0xFF1D331E),
      border: Color(0xFF6BA86A),
      accent: Color(0xFF83BC82),
      text: Color(0xFFCDEDCC),
    ),
    blueTone: AstryxTone(
      bg: Color(0xFF222E47),
      border: Color(0xFF688EE8),
      accent: Color(0xFF81A9FF),
      text: Color(0xFFDBE1FF),
    ),
    orangeTone: AstryxTone(
      bg: Color(0xFF3E3414),
      border: Color(0xFFCDBE59),
      accent: Color(0xFFEEDF75),
      text: Color(0xFFFDEE8C),
    ),
    pinkTone: AstryxTone(
      bg: Color(0xFF3F203C),
      border: Color(0xFFCC78C3),
      accent: Color(0xFFF0B3E8),
      text: Color(0xFFFFD5FB),
    ),
    grayTone: AstryxTone(
      bg: Color(0xFF2D231B),
      border: Color(0xFF45372C),
      accent: Color(0xFF8A8577),
      text: Color(0xFF9E998B),
    ),
    radiusInner: 6,
    radiusElement: 8,
    radiusContainer: 12,
    radiusPage: 24,
    buttonRadius: 8,
    shadowLow: [
      BoxShadow(color: Color(0x44000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 4)),
    ],
    shadowMed: [
      BoxShadow(color: Color(0x55000000), blurRadius: 4, offset: Offset(0, 2)),
      BoxShadow(color: Color(0x80000000), blurRadius: 12, offset: Offset(0, 4)),
    ],
    shadowHigh: [
      BoxShadow(color: Color(0x80000000), blurRadius: 6, offset: Offset(0, 4)),
      BoxShadow(color: Color(0xB3000000), blurRadius: 24, offset: Offset(0, 12)),
    ],
  );

  @override
  AstryxTokens copyWith({String? id}) => this;

  @override
  AstryxTokens lerp(covariant ThemeExtension<AstryxTokens>? other, double t) {
    if (other is! AstryxTokens) return this;
    double d(double a, double b) => a + (b - a) * t;
    return AstryxTokens(
      id: t < 0.5 ? id : other.id,
      isDark: t < 0.5 ? isDark : other.isDark,
      backgroundBody: Color.lerp(backgroundBody, other.backgroundBody, t)!,
      backgroundSurface:
          Color.lerp(backgroundSurface, other.backgroundSurface, t)!,
      backgroundCard: Color.lerp(backgroundCard, other.backgroundCard, t)!,
      backgroundPopover:
          Color.lerp(backgroundPopover, other.backgroundPopover, t)!,
      backgroundMuted: Color.lerp(backgroundMuted, other.backgroundMuted, t)!,
      canvasFloor: Color.lerp(canvasFloor, other.canvasFloor, t)!,
      neutralTrack: Color.lerp(neutralTrack, other.neutralTrack, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentMuted: Color.lerp(accentMuted, other.accentMuted, t)!,
      selectionRing: Color.lerp(selectionRing, other.selectionRing, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textAccent: Color.lerp(textAccent, other.textAccent, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderEmphasized:
          Color.lerp(borderEmphasized, other.borderEmphasized, t)!,
      track: Color.lerp(track, other.track, t)!,
      rimInset: Color.lerp(rimInset, other.rimInset, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorTone: AstryxTone.lerp(errorTone, other.errorTone, t),
      infoTone: AstryxTone.lerp(infoTone, other.infoTone, t),
      successTone: AstryxTone.lerp(successTone, other.successTone, t),
      blueTone: AstryxTone.lerp(blueTone, other.blueTone, t),
      orangeTone: AstryxTone.lerp(orangeTone, other.orangeTone, t),
      pinkTone: AstryxTone.lerp(pinkTone, other.pinkTone, t),
      grayTone: AstryxTone.lerp(grayTone, other.grayTone, t),
      radiusInner: d(radiusInner, other.radiusInner),
      radiusElement: d(radiusElement, other.radiusElement),
      radiusContainer: d(radiusContainer, other.radiusContainer),
      radiusPage: d(radiusPage, other.radiusPage),
      buttonRadius: d(buttonRadius, other.buttonRadius),
      shadowLow: t < 0.5 ? shadowLow : other.shadowLow,
      shadowMed: t < 0.5 ? shadowMed : other.shadowMed,
      shadowHigh: t < 0.5 ? shadowHigh : other.shadowHigh,
    );
  }
}

abstract final class AppTheme {
  static const fontFamily = 'BeVietnamPro';
  static const tabular = [FontFeature.tabularFigures()];

  /// Khởi tạo `ThemeData` từ cặp `(AstryxPreset, Brightness)` của Meta Astryx.
  static ThemeData build(AstryxPreset preset, Brightness brightness) {
    final tokens = AstryxTokens.resolve(preset, brightness);
    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      secondary: tokens.orangeTone.accent,
      onSecondary: tokens.onAccent,
      error: tokens.error,
      onError: tokens.onError,
      surface: tokens.backgroundSurface,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.backgroundMuted,
      outline: tokens.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: tokens.backgroundBody,
      splashFactory: NoSplash.splashFactory,
      dividerColor: tokens.border,
      extensions: [tokens],
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: tokens.textPrimary,
        displayColor: tokens.textPrimary,
        fontFamily: fontFamily,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tokens.isDark
              ? tokens.backgroundPopover
              : const Color(0xFF1B1F24),
          borderRadius: BorderRadius.circular(tokens.radiusInner),
          border: tokens.isDark ? Border.all(color: tokens.rimInset) : null,
          boxShadow: tokens.shadowLow,
        ),
        textStyle: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          fontFamily: fontFamily,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: tokens.accent,
        selectionColor: tokens.accentMuted,
      ),
    );
  }
}
