import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/post_item_widget.dart';
import 'package:social_media_app/features/posts/cubit/posts_cubit/posts_cubit.dart';
import 'package:social_media_app/features/posts/views/widgets/comments/comments_sheet.dart';
import 'package:social_media_app/features/posts/views/widgets/posts/post_likers_sheet.dart';

class PostsSection extends StatelessWidget {
  const PostsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<PostsCubit, PostsState>(
      listenWhen: (previous, current) =>
          previous is PostsLoaded &&
          current is PostsLoaded &&
          current.failedLikeCount > previous.failedLikeCount,
      listener: (context, _) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Could not update your like. Please try again.'),
            ),
          );
      },
      child: BlocBuilder<PostsCubit, PostsState>(
        builder: (context, state) => switch (state) {
          PostsInitial() => const SliverToBoxAdapter(child: SizedBox.shrink()),
          PostsLoading() => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator.adaptive()),
            ),
          ),
          PostsFailure(:final message) => SliverToBoxAdapter(
            child: _PostsError(message: message),
          ),
          PostsLoaded(:final posts) when posts.isEmpty => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('No posts yet.')),
            ),
          ),
          PostsLoaded(:final posts) => SliverPadding(
            padding: EdgeInsets.fromLTRB(
              context.pagePadding,
              0,
              context.pagePadding,
              24,
            ),
            sliver: SliverList.separated(
              itemCount: posts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final post = posts[index];
                return PostItemWidget(
                  key: ValueKey(post.id),
                  post: post,
                  onLikeTap: () => context.read<PostsCubit>().toggleLike(post.id),
                  onLikesCountTap: post.likesCount == 0
                      ? null
                      : () => showPostLikersSheet(context, post.id),
                  onCommentsTap: () => showCommentsSheet(context, post.id),
                );
              },
            ),
          ),
        },
      ),
    );
  }
}

class _PostsError extends StatelessWidget {
  const _PostsError({required this.message});

  final String message;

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
              onPressed: () => context.read<PostsCubit>().fetchPosts(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
