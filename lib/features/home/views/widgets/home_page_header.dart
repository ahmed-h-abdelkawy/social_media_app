import 'package:flutter/material.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/app_logo.dart';
import 'package:social_media_app/features/stories/views/widgets/add_story_button.dart';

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
            child: AppLogo(height: logoHeight),
          ),
        ),
        const AddStoryButton(),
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
