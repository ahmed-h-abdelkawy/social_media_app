import 'package:flutter/material.dart';
import 'package:social_media_app/core/theme/app_colors.dart';
import 'package:social_media_app/core/theme/app_colors_extension.dart';

abstract final class AppTheme {
  static const BorderRadius _borderRadius = BorderRadius.all(Radius.circular(8));

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: _borderRadius,
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static final ThemeData lightTheme = _build(
    scheme: ColorScheme.fromSeed(seedColor: AppColors.primary)
        .copyWith(surface: AppColors.white, onSurface: AppColors.black),
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    background: AppColors.background,
    colors: AppColorsExtension.light,
  );

  static final ThemeData darkTheme = _build(
    scheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.darkPrimary,
          surface: AppColors.darkSurface,
          onSurface: AppColors.white,
        ),
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.white,
    background: AppColors.darkBackground,
    colors: AppColorsExtension.dark,
  );

  static ThemeData _build({
    required ColorScheme scheme,
    required Color primary,
    required Color onPrimary,
    required Color background,
    required AppColorsExtension colors,
  }) {
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      extensions: [colors],

      inputDecorationTheme: InputDecorationTheme(
        border: _border(colors.border),
        enabledBorder: _border(colors.border),
        focusedBorder: _border(primary, width: 2),
        errorBorder: _border(colors.error),
        focusedErrorBorder: _border(colors.error, width: 2),
        disabledBorder: _border(colors.border),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected) ? primary : colors.grey,
          );
        }),
        backgroundColor: scheme.surface,
        indicatorColor: primary.withValues(alpha: 0.12),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        height: 64,
      ),

      navigationRailTheme: NavigationRailThemeData(
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: IconThemeData(color: colors.grey),
        backgroundColor: scheme.surface,
        indicatorColor: primary.withValues(alpha: 0.12),
      ),

      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
    );
  }
}
