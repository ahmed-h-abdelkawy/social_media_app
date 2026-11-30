import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/theme/app_colors.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/utils/time_ago.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/posts/cubit/comments_cubit/comments_cubit.dart';
import 'package:social_media_app/features/posts/models/comment_model.dart';

class CommentsListSection extends StatelessWidget {
  const CommentsListSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CommentsCubit, CommentsState>(
      buildWhen: (previous, current) =>
          previous.loadStatus != current.loadStatus ||
          previous.comments != current.comments ||
          previous.loadError != current.loadError,
      builder: (context, state) => switch (state.loadStatus) {
        CommentsLoadStatus.loading => const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator.adaptive()),
          ),
        ),
        CommentsLoadStatus.failure => SliverToBoxAdapter(
          child: _CommentsError(message: state.loadError ?? ''),
        ),
        CommentsLoadStatus.loaded when state.comments.isEmpty =>
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('No comments yet. Be the first!')),
            ),
          ),
        CommentsLoadStatus.loaded => SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: context.pagePadding,
            vertical: 12,
          ),
          sliver: SliverList.separated(
            itemCount: state.comments.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final comment = state.comments[index];
              return _CommentTile(key: ValueKey(comment.id), comment: comment);
            },
          ),
        ),
      },
    );
  }
}

class _CommentTile extends StatelessWidget {
  final CommentModel comment;

  const _CommentTile({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = comment.authorName.isEmpty ? 'Unknown' : comment.authorName;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UserAvatar(imageUrl: comment.authorImageUrl),
        const SizedBox(width: 12),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.babyBlueSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(comment.text, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    formatPostTime(comment.createdAt),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CommentsError extends StatelessWidget {
  final String message;

  const _CommentsError({required this.message});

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
              onPressed: () => context.read<CommentsCubit>().load(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
