import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppColors {
  const AppColors._();

  static const leaf = Color(0xFF2F9E4F);
  static const leafDark = Color(0xFF1F6E37);
  static const mint = Color(0xFFE6F6EA);
  static const blob = Color(0xFFC9EBD2);
  static const lime = Color(0xFFD4F06A);
  static const limeHover = Color(0xFFDCF57B);
  static const cream = Color(0xFFFFFAF0);
  static const border = Color(0xFFD6ECDB);
  static const ink = Color(0xFF173A24);
  static const muted = Color(0xFF5D7A66);
}

class AppRadius {
  const AppRadius._();

  static const double xl = 32;
  static const double lg = 22;
  static const double button = 20;
  static const double md = 16;
  static const double pill = 999;
}

class AppBreakpoints {
  const AppBreakpoints._();

  static const double mobileMax = 600;
  static const double tabletMax = 1024;
}

class AppShadows {
  const AppShadows._();

  static const card = [
    BoxShadow(
      color: Color(0x451F6E37),
      blurRadius: 24,
      spreadRadius: -12,
      offset: Offset(0, 8),
    ),
  ];

  static const button = [
    BoxShadow(color: AppColors.leafDark, offset: Offset(0, 4)),
  ];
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
