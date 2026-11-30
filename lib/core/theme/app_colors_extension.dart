import 'package:flutter/material.dart';
import 'package:social_media_app/core/theme/app_colors.dart';

@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color border;
  final Color grey;
  final Color mainIndicator;
  final Color babyBlue;
  final Color babyBlueSurface;
  final Color error;

  const AppColorsExtension({
    required this.border,
    required this.grey,
    required this.mainIndicator,
    required this.babyBlue,
    required this.babyBlueSurface,
    required this.error,
  });

  static const AppColorsExtension light = AppColorsExtension(
    border: AppColors.border,
    grey: AppColors.grey,
    mainIndicator: AppColors.mainIndicator,
    babyBlue: AppColors.babyBlue,
    babyBlueSurface: AppColors.babyBlueSurface,
    error: AppColors.error,
  );

  static const AppColorsExtension dark = AppColorsExtension(
    border: AppColors.darkBorder,
    grey: AppColors.darkGrey,
    mainIndicator: AppColors.darkMainIndicator,
    babyBlue: AppColors.darkBabyBlue,
    babyBlueSurface: AppColors.darkBabyBlueSurface,
    error: AppColors.darkError,
  );

  @override
  AppColorsExtension copyWith({
    Color? border,
    Color? grey,
    Color? mainIndicator,
    Color? babyBlue,
    Color? babyBlueSurface,
    Color? error,
  }) {
    return AppColorsExtension(
      border: border ?? this.border,
      grey: grey ?? this.grey,
      mainIndicator: mainIndicator ?? this.mainIndicator,
      babyBlue: babyBlue ?? this.babyBlue,
      babyBlueSurface: babyBlueSurface ?? this.babyBlueSurface,
      error: error ?? this.error,
    );
  }

  @override
  AppColorsExtension lerp(AppColorsExtension? other, double t) {
    if (other == null) return this;
    return AppColorsExtension(
      border: Color.lerp(border, other.border, t)!,
      grey: Color.lerp(grey, other.grey, t)!,
      mainIndicator: Color.lerp(mainIndicator, other.mainIndicator, t)!,
      babyBlue: Color.lerp(babyBlue, other.babyBlue, t)!,
      babyBlueSurface: Color.lerp(babyBlueSurface, other.babyBlueSurface, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColorsExtension get appColors =>
      Theme.of(this).extension<AppColorsExtension>()!;
}
