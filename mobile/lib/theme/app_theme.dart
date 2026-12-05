import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppColors {
  static const leaf = Color(0xFF2F9E4F);
  static const leafDark = Color(0xFF1F6E37);
  static const mint = Color(0xFFE6F6EA);
  static const lime = Color(0xFFD4F06A);
  static const cream = Color(0xFFFFFAF0);
  static const ink = Color(0xFF173A24);
  static const muted = Color(0xFF5D7A66);
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.mint,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.leaf,
        primary: AppColors.leaf,
        secondary: AppColors.lime,
        surface: AppColors.cream,
        onSurface: AppColors.ink,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: GoogleFonts.nunito(color: AppColors.cream),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

TextStyle displayStyle({
  double size = 19,
  FontWeight weight = FontWeight.w700,
  Color color = AppColors.ink,
  double? height,
}) {
  return GoogleFonts.baloo2(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}

TextStyle bodyStyle({
  double size = 15,
  FontWeight weight = FontWeight.w600,
  Color color = AppColors.ink,
  double? height,
}) {
  return GoogleFonts.nunito(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}
