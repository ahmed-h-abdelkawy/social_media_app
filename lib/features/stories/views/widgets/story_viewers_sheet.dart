import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/utils/time_ago.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/stories/cubit/story_viewers_cubit/story_viewers_cubit.dart';

Future<void> showStoryViewersSheet(BuildContext context, String storyId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: Breakpoints.contentMaxWidth),
    builder: (_) => BlocProvider(
      create: (_) => StoryViewersCubit(storyId: storyId)..load(),
      child: const StoryViewersSheet(),
    ),
  );
}

class StoryViewersSheet extends StatelessWidget {
  const StoryViewersSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.6;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
            child: Text('Seen by', style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: BlocBuilder<StoryViewersCubit, StoryViewersState>(
              builder: (context, state) => switch (state) {
                StoryViewersLoading() => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator.adaptive()),
                ),
                StoryViewersFailure(:final message) => _ViewersError(
                  message: message,
                ),
                StoryViewersLoaded(:final viewers) when viewers.isEmpty =>
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: Text('No views yet.')),
                  ),
                StoryViewersLoaded(:final viewers) => ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
                  itemCount: viewers.length,
                  itemBuilder: (context, index) {
                    final viewer = viewers[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: UserAvatar(imageUrl: viewer.imageUrl),
                      title: Text(
                        viewer.name.isEmpty ? 'Unknown' : viewer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        shortTimeAgo(viewer.viewedAt),
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    );
                  },
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewersError extends StatelessWidget {
  final String message;

  const _ViewersError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => context.read<StoryViewersCubit>().load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
