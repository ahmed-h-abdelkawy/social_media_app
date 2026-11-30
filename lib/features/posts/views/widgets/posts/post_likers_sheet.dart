import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/posts/cubit/post_liker_cubit/post_likers_cubit.dart';

Future<void> showPostLikersSheet(BuildContext context, String postId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: Breakpoints.contentMaxWidth),
    builder: (_) => BlocProvider(
      create: (_) => PostLikersCubit(postId: postId)..load(),
      child: const PostLikersSheet(),
    ),
  );
}

class PostLikersSheet extends StatelessWidget {
  const PostLikersSheet({super.key});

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
            child: Text('Liked by', style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: BlocBuilder<PostLikersCubit, PostLikersState>(
              builder: (context, state) => switch (state) {
                PostLikersLoading() => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator.adaptive()),
                ),
                PostLikersFailure(:final message) => _LikersError(message: message),
                PostLikersLoaded(:final likers) when likers.isEmpty => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text('No likes yet.')),
                ),
                PostLikersLoaded(:final likers) => ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
                  itemCount: likers.length,
                  itemBuilder: (context, index) {
                    final liker = likers[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: UserAvatar(imageUrl: liker.imageUrl),
                      title: Text(
                        liker.name.isEmpty ? 'Unknown' : liker.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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

class _LikersError extends StatelessWidget {
  final String message;

  const _LikersError({required this.message});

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
              onPressed: () => context.read<PostLikersCubit>().load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
