import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

export 'app_tokens.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final baseTextTheme = GoogleFonts.nunitoTextTheme().apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );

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
      textTheme: baseTextTheme,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: GoogleFonts.nunito(
          color: AppColors.cream,
          fontWeight: FontWeight.w700,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
