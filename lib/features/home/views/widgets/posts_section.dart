import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/post_item_widget.dart';
import 'package:social_media_app/features/home/cubit/posts_cubit/posts_cubit.dart';

class PostsSection extends StatelessWidget {
  const PostsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostsCubit, PostsState>(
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
              return PostItemWidget(key: ValueKey(post.id), post: post);
            },
          ),
        ),
      },
    );
  }
}

class _PostsError extends StatelessWidget {
  final String message;

  const _PostsError({required this.message});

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
