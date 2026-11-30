import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/theme/app_colors.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/stories/cubit/stories_cubit/stories_cubit.dart';
import 'package:social_media_app/features/stories/models/story_group.dart';
import 'package:social_media_app/features/stories/views/pages/story_viewer_page.dart';
import 'package:social_media_app/features/stories/views/widgets/add_story_button.dart';

class StoriesSection extends StatelessWidget {
  const StoriesSection({super.key});

  static const double _baseHeight = 112;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1.0, 1.4)
        .toDouble();

    return SizedBox(
      height: _baseHeight * textScale,
      child: BlocBuilder<StoriesCubit, StoriesState>(
        builder: (context, state) => switch (state) {
          StoriesInitial() => const SizedBox.shrink(),
          StoriesLoading() => const Center(
            child: CircularProgressIndicator.adaptive(),
          ),
          StoriesFailure(:final message) => _StoriesError(message: message),
          StoriesLoaded(:final groups) => _StoriesList(groups: groups),
        },
      ),
    );
  }
}

class _StoriesList extends StatelessWidget {
  final List<StoryGroup> groups;

  const _StoriesList({required this.groups});

  void _open(BuildContext context, StoryGroup group) {
    final index = groups.indexWhere((g) => g.authorId == group.authorId);
    if (index == -1) return;
    showStoryViewer(context, groups, index);
  }

  @override
  Widget build(BuildContext context) {
    final mine = groups.where((g) => g.isMine).firstOrNull;
    final others = [
      for (final group in groups)
        if (!group.isMine) group,
    ];

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
      itemCount: others.length + 1,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return mine == null
              ? _CreateStoryItem(onTap: () => openCreateStory(context))
              : _StoryRingItem(
                  label: 'Your story',
                  imageUrl: mine.authorImageUrl,
                  ringColor: AppColors.primary,
                  onTap: () => _open(context, mine),
                );
        }

        final group = others[index - 1];
        return _StoryRingItem(
          label: group.authorFirstName,
          imageUrl: group.authorImageUrl,
          ringColor: group.hasUnseen
              ? AppColors.primary
              : Theme.of(context).colorScheme.outline,
          onTap: () => _open(context, group),
        );
      },
    );
  }
}

const double _itemWidth = 80;
const double _avatarRadius = 30;
const double _ringPadding = 3;
const double _ringWidth = 2;

class _StoryLabel extends StatelessWidget {
  final String text;

  const _StoryLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w600),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _StoryRingItem extends StatelessWidget {
  final String label;
  final String? imageUrl;
  final Color ringColor;
  final VoidCallback onTap;

  const _StoryRingItem({
    required this.label,
    required this.imageUrl,
    required this.ringColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: _itemWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(_ringPadding),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ringColor, width: _ringWidth),
              ),
              child: UserAvatar(imageUrl: imageUrl, radius: _avatarRadius),
            ),
            const SizedBox(height: 6),
            _StoryLabel(label),
          ],
        ),
      ),
    );
  }
}

class _CreateStoryItem extends StatelessWidget {
  final VoidCallback onTap;

  const _CreateStoryItem({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: _itemWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(_ringPadding),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.transparent, width: _ringWidth),
              ),
              child: const CircleAvatar(
                radius: _avatarRadius,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.add, color: AppColors.white, size: 28),
              ),
            ),
            const SizedBox(height: 6),
            const _StoryLabel('Share Story'),
          ],
        ),
      ),
    );
  }
}

class _StoriesError extends StatelessWidget {
  final String message;

  const _StoriesError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(
            onPressed: () => context.read<StoriesCubit>().load(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
