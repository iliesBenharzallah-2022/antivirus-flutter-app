import 'package:material_ui/material_ui.dart';

class ShieldColors {
  ShieldColors._();

  static const Color primaryDark = Color(0xFF22D3EE);
  static const Color primaryLight = Color(0xFF0891B2);

  static const Color safe = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);

  static const Color darkBg = Color(0xFF09101C);
  static const Color darkSurface = Color(0xFF111A2B);
  static const Color darkSurfaceAlt = Color(0xFF18243A);
  static const Color darkBorder = Color(0xFF24344F);

  static const Color lightBg = Color(0xFFF2F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEAF0F6);
  static const Color lightBorder = Color(0xFFD5DFEB);
}

class AppTheme {
  AppTheme._();

  static ThemeData dark() {
    final scheme = ColorScheme.dark(
      primary: ShieldColors.primaryDark,
      onPrimary: const Color(0xFF04222B),
      secondary: ShieldColors.safe,
      onSecondary: const Color(0xFF042318),
      error: ShieldColors.danger,
      onError: Colors.white,
      surface: ShieldColors.darkSurface,
      onSurface: const Color(0xFFEBF2FA),
      onSurfaceVariant: const Color(0xFF94A7C2),
      outline: ShieldColors.darkBorder,
      surfaceContainerHighest: ShieldColors.darkSurfaceAlt,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: ShieldColors.darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: ShieldColors.darkBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFFEBF2FA),
        ),
      ),
      cardTheme: CardThemeData(
        color: ShieldColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: ShieldColors.darkBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ShieldColors.darkSurface,
        indicatorColor: ShieldColors.primaryDark.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? ShieldColors.primaryDark : const Color(0xFF94A7C2),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? ShieldColors.primaryDark : const Color(0xFF94A7C2),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ShieldColors.darkSurfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ShieldColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ShieldColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ShieldColors.primaryDark, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      dividerColor: ShieldColors.darkBorder,
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.light(
      primary: ShieldColors.primaryLight,
      onPrimary: Colors.white,
      secondary: ShieldColors.safe,
      onSecondary: Colors.white,
      error: ShieldColors.danger,
      onError: Colors.white,
      surface: ShieldColors.lightSurface,
      onSurface: const Color(0xFF0F1D2E),
      onSurfaceVariant: const Color(0xFF53667D),
      outline: ShieldColors.lightBorder,
      surfaceContainerHighest: ShieldColors.lightSurfaceAlt,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: ShieldColors.lightBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: ShieldColors.lightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F1D2E),
        ),
      ),
      cardTheme: CardThemeData(
        color: ShieldColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: ShieldColors.lightBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ShieldColors.lightSurface,
        indicatorColor: ShieldColors.primaryLight.withValues(alpha: 0.14),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? ShieldColors.primaryLight : const Color(0xFF53667D),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? ShieldColors.primaryLight : const Color(0xFF53667D),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ShieldColors.lightSurfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ShieldColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ShieldColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ShieldColors.primaryLight, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      dividerColor: ShieldColors.lightBorder,
    );
  }
}
