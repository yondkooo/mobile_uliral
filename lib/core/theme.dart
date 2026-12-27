import 'package:material_ui/material_ui.dart';

import '../models/parcel_status.dart';

/// Аппын өнгө: хар хөх суурь, улбар шар нь зөвхөн үндсэн үйлдэлд.
abstract final class AppColors {
  static const ink = Color(0xFF14213D);
  static const inkSoft = Color(0xFFB8C1D6);
  static const accent = Color(0xFFFF8A2A);
  static const paper = Color(0xFFF2F4F8);
  static const line = Color(0xFFDDE2EC);
  static const muted = Color(0xFF5B6475);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.ink).copyWith(
    primary: AppColors.ink,
    onPrimary: Colors.white,
    secondary: AppColors.accent,
    onSecondary: AppColors.ink,
    surface: Colors.white,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    outline: AppColors.muted,
    outlineVariant: AppColors.line,
  );
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border(AppColors.line),
      enabledBorder: border(AppColors.line),
      focusedBorder: border(AppColors.ink, 2),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.ink,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(120, 52),
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.ink),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.ink,
      extendedTextStyle: buttonText,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.ink,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// Трак код: тэмдэгт бүр ижил өргөнтэй тул 0/O, 1/I андуурахгүй.
const trackCodeStyle = TextStyle(
  fontFamily: 'monospace',
  fontSize: 17,
  fontWeight: FontWeight.w700,
  letterSpacing: 0.5,
  color: AppColors.ink,
);

extension ParcelStatusStyle on ParcelStatus {
  IconData get icon => switch (this) {
        ParcelStatus.registered => Icons.receipt_long_outlined,
        ParcelStatus.arrived => Icons.warehouse_outlined,
        ParcelStatus.inTransit => Icons.local_shipping_outlined,
        ParcelStatus.inUb => Icons.location_on_outlined,
        ParcelStatus.delivered => Icons.check_circle_outline,
      };

  Color get color => switch (this) {
        ParcelStatus.registered => const Color(0xFF5B6475),
        ParcelStatus.arrived => const Color(0xFF2459C4),
        ParcelStatus.inTransit => const Color(0xFFB8450A),
        ParcelStatus.inUb => const Color(0xFF7A3DB8),
        ParcelStatus.delivered => const Color(0xFF1B7F4B),
      };
}
