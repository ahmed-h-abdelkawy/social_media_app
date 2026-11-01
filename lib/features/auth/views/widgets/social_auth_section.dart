import 'package:flutter/material.dart';
import 'package:social_media_app/core/constants/app_assets.dart';

class SocialAuthSection extends StatelessWidget {
  const SocialAuthSection({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(endIndent: 20)),
            Text(title, style: textTheme.titleSmall),
            const Expanded(child: Divider(indent: 20)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: null,
              icon: Image.asset(AppAssets.google, height: 50, width: 50),
              tooltip: 'Google',
            ),
            IconButton(
              onPressed: null,
              icon: Image.asset(AppAssets.facebook, height: 60, width: 60),
              tooltip: 'Facebook',
            ),
            IconButton(
              onPressed: null,
              icon: Image.asset(AppAssets.apple, height: 55, width: 55),
              tooltip: 'Apple',
            ),
          ],
        ),
      ],
    );
  }
}
