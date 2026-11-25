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
  static const Color backgroundBody = Color(0xFFF3F5F9);
  static const Color canvasFloor = Color(0xFFF3F5F9);
  static const Color backgroundSurface = Color(0xFFFFFFFF);
  static const Color backgroundCard = Color(0xFFF8FAFC);
  static const Color backgroundMuted = Color(0xFFEBEEF4);
  static const Color neutralTrack = Color(0x120F172A);

  // Điểm nhấn chính (Đỏ vé rạp phim - chỉ dùng cho ghế đang chọn & nút hành động chính)
  static const Color accent = Color(0xFFC81E3C);
  static const Color onAccent = Color(0xFFFFFFFF);
  static const Color accentMuted = Color(0x16C81E3C);
  static const Color selectionRing = Color(0x4DC81E3C);

  // Màn hình chiếu xám bạc kiến trúc (không tranh chấp màu với ghế đang chọn)
  static const Color screenSlateDark = Color(0xFF334155);
  static const Color screenSlateLight = Color(0xFF94A3B8);

  // Chữ & Biểu tượng
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF526075);
  static const Color textDisabled = Color(0xFF8E9BB0);

  // Đường viền & Phân tách
  static const Color border = Color(0x160F172A);
  static const Color borderEmphasized = Color(0xFFD0D8E5);
  static const Color track = Color(0xFFCBD4E1);

  // Trạng thái ngữ nghĩa
  static const Color error = Color(0xFFD62839);

  static const SeatTone lockedTone = SeatTone(
    bg: Color(0xFFF2E6E8),
    border: Color(0xFFD9ABB2),
    accent: Color(0xFFB83B4A),
    text: Color(0xFF7D1D28),
  );

  static const SeatTone exitTone = SeatTone(
    bg: Color(0xFFE3F4EC),
    border: Color(0xFF94D1B2),
    accent: Color(0xFF128047),
    text: Color(0xFF0B4F2B),
  );

  // Hạng ghế: Thường (Xanh thép), VIP (Nâu hổ phách), Ghế đôi (Hồng rượu vang), Đã đặt (Xám chìm)
  static const SeatTone standardTone = SeatTone(
    bg: Color(0xFFDCE9FB),
    border: Color(0xFF8EB4E6),
    accent: Color(0xFF3B6DB3),
    text: Color(0xFF163560),
  );

  static const SeatTone vipTone = SeatTone(
    bg: Color(0xFFFDE6C8),
    border: Color(0xFFE0A460),
    accent: Color(0xFFB8681E),
    text: Color(0xFF592B04),
  );

  static const SeatTone coupleTone = SeatTone(
    bg: Color(0xFFF9DBE5),
    border: Color(0xFFDE8AA5),
    accent: Color(0xFFA8365C),
    text: Color(0xFF5C132C),
  );

  static const SeatTone bookedTone = SeatTone(
    bg: Color(0xFFE4E8F0),
    border: Color(0xFFD8DEE9),
    accent: Color(0xFFCBD3E1),
    text: Color(0xFF94A0B4),
  );

  static const List<BoxShadow> shadowLow = [
    BoxShadow(color: Color(0x0D0F172A), blurRadius: 8, offset: Offset(0, 2)),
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
