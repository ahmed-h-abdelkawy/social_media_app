import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/theme/app_colors.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/features/home/cubit/stories_cubit/stories_cubit.dart';

class StoriesSection extends StatelessWidget {
  const StoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StoriesCubit()..fetchStories(),
      child: const _StoriesView(),
    );
  }
}

class _StoriesView extends StatelessWidget {
  const _StoriesView();

  static const double _baseHeight = 110;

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
          StoriesLoaded(:final stories) => ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
            itemCount: stories.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return StoryItem.create(onTap: () {});
              }
              final story = stories[index - 1];
              return StoryItem(
                label: story.authorFirstName,
                imageUrl: story.imageUrl,
                onTap: () {},
              );
            },
          ),
        },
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
            onPressed: () => context.read<StoriesCubit>().fetchStories(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class StoryItem extends StatelessWidget {
  final String label;
  final String? imageUrl;
  final bool isCreate;
  final VoidCallback? onTap;

  const StoryItem({
    super.key,
    required this.label,
    required String this.imageUrl,
    this.onTap,
  }) : isCreate = false;

  const StoryItem.create({super.key, this.onTap})
    : label = 'Share Story',
      imageUrl = null,
      isCreate = true;

  static const double _diameter = 70;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_diameter / 2),
      child: SizedBox(
        width: _diameter + 10,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _diameter,
              height: _diameter,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: CircleAvatar(
                backgroundColor: isCreate ? AppColors.primary : null,
                backgroundImage: url == null
                    ? null
                    : CachedNetworkImageProvider(url),
                child: isCreate
                    ? const Icon(Icons.add, color: AppColors.white, size: 28)
                    : null,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
