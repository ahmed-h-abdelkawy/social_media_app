import 'package:flutter/material.dart';
import 'package:social_media_app/core/constants/app_assets.dart';
import 'package:social_media_app/core/utils/responsive.dart';

class HomePageHeader extends StatelessWidget {
  const HomePageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final logoHeight = context.isCompact ? 32.0 : 40.0;

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Image.asset(
              AppAssets.logo,
              height: logoHeight,
              fit: BoxFit.contain,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Search',
          onPressed: () {},
          iconSize: 30,
          icon: const Icon(Icons.search),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {},
          iconSize: 30,
          icon: const Icon(Icons.notifications_none_outlined),
        ),
      ],
    );
  }
}
