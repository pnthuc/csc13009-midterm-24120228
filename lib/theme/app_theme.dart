import 'package:material_ui/material_ui.dart';

/// Nhóm màu ngữ nghĩa cho từng hạng ghế và trạng thái:
/// nền đệm (`bg`), viền mảnh (`border`), tựa lưng/tay vịn (`accent`), chữ (`text`).
@immutable
class SeatTone {
  final Color bg;
  final Color border;
  final Color accent;
  final Color text;

  const SeatTone({
    required this.bg,
    required this.border,
    required this.accent,
    required this.text,
  });
}

/// Hệ thống màu sắc Sáng duy nhất, tinh gọn cho sơ đồ phòng chiếu rạp phim.
abstract final class CinemaColors {
  // Bề mặt & Mặt sàn khán phòng tràn viền liền mạch
  static const Color backgroundBody = Color(0xFFF6F4F0);
  static const Color canvasFloor = Color(0xFFF6F4F0);
  static const Color backgroundSurface = Color(0xFFFFFFFF);
  static const Color backgroundCard = Color(0xFFFBFAF8);
  static const Color backgroundMuted = Color(0xFFF0EDE8);
  static const Color neutralTrack = Color(0x12292227);

  // Điểm nhấn chính (Đỏ vé rạp phim - chỉ dùng cho ghế đang chọn & nút hành động chính)
  static const Color accent = Color(0xFFA62546);
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color accentMuted = Color(0x15A62546);
  static const Color selectionRing = Color(0x4DA62546);

  // Màn hình chiếu xám bạc kiến trúc (không tranh chấp màu với ghế đang chọn)
  static const Color screenSlateDark = Color(0xFF424450);
  static const Color screenSlateLight = Color(0xFF9BA0A6);

  // Chữ & Biểu tượng
  static const Color textPrimary = Color(0xFF272329);
  static const Color textSecondary = Color(0xFF625E65);
  static const Color textDisabled = Color(0xFF777179);

  // Đường viền & Phân tách
  static const Color border = Color(0x23292327);
  static const Color borderEmphasized = Color(0xFFD7D1CC);
  static const Color track = Color(0xFFC6BEBB);

  // Trạng thái ngữ nghĩa
  static const Color error = Color(0xFFA72839);

  static const SeatTone lockedTone = SeatTone(
    bg: Color(0xFFFFEBE5),
    border: Color(0xFFD59588),
    accent: Color(0xFFA63C31),
    text: Color(0xFF762B22),
  );

  static const SeatTone exitTone = SeatTone(
    bg: Color(0xFFE3F4EC),
    border: Color(0xFF94D1B2),
    accent: Color(0xFF128047),
    text: Color(0xFF0B4F2B),
  );

  // Hạng ghế: Thường (Xanh thép), VIP (Nâu hổ phách), Ghế đôi (Tím mận), Đã đặt (Xám chìm)
  static const SeatTone standardTone = SeatTone(
    bg: Color(0xFFDDEBF0),
    border: Color(0xFF83A6B3),
    accent: Color(0xFF47798B),
    text: Color(0xFF203F4B),
  );

  static const SeatTone vipTone = SeatTone(
    bg: Color(0xFFF7E3C3),
    border: Color(0xFFD4A063),
    accent: Color(0xFFA4672D),
    text: Color(0xFF5C391C),
  );

  static const SeatTone coupleTone = SeatTone(
    bg: Color(0xFFEEDFED),
    border: Color(0xFFBA97BC),
    accent: Color(0xFF805A87),
    text: Color(0xFF503454),
  );

  static const SeatTone bookedTone = SeatTone(
    bg: Color(0xFFE4E1DC),
    border: Color(0xFFD0CAC6),
    accent: Color(0xFFB1AAA5),
    text: Color(0xFF65605F),
  );

  static const List<BoxShadow> shadowLow = [
    BoxShadow(color: Color(0x0D302726), blurRadius: 8, offset: Offset(0, 2)),
  ];
}

abstract final class AppTheme {
  static const fontFamily = 'BeVietnamPro';
  static const tabular = [FontFeature.tabularFigures()];

  static ThemeData build() {
    final scheme = ColorScheme.light(
      primary: CinemaColors.accent,
      onPrimary: CinemaColors.onAccent,
      secondary: CinemaColors.vipTone.accent,
      onSecondary: Colors.white,
      error: CinemaColors.error,
      onError: Colors.white,
      surface: CinemaColors.backgroundSurface,
      onSurface: CinemaColors.textPrimary,
      surfaceContainerHighest: CinemaColors.backgroundCard,
      outline: CinemaColors.border,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: CinemaColors.backgroundBody,
      splashFactory: InkSparkle.splashFactory,
      dividerColor: CinemaColors.border,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: CinemaColors.textPrimary,
        displayColor: CinemaColors.textPrimary,
        fontFamily: fontFamily,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: CinemaColors.backgroundSurface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: CinemaColors.backgroundSurface,
        dragHandleColor: CinemaColors.track,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: CinemaColors.backgroundCard,
        selectedColor: CinemaColors.accentMuted,
        side: const BorderSide(color: CinemaColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          color: CinemaColors.textPrimary,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CinemaColors.textPrimary,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: CinemaColors.textPrimary,
          borderRadius: BorderRadius.circular(6),
          boxShadow: CinemaColors.shadowLow,
        ),
        textStyle: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          fontFamily: fontFamily,
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: CinemaColors.accent,
        selectionColor: CinemaColors.accentMuted,
      ),
    );
  }
}
