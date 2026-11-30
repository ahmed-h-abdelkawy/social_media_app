import 'package:flutter/material.dart';
import 'package:social_media_app/core/constants/app_assets.dart';

class AppLogo extends StatelessWidget {
  final double? height;

  const AppLogo({super.key, this.height});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Image.asset(
        isDark ? AppAssets.logoDark : AppAssets.logoLight,
        key: ValueKey<bool>(isDark),
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
