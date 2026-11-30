import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:social_media_app/features/posts/models/post_liker_model.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/posts/cubit/post_liker_cubit/post_likers_cubit.dart';
import 'package:social_media_app/features/posts/cubit/posts_cubit/posts_cubit.dart';
import 'package:social_media_app/features/posts/views/widgets/posts/post_likers_sheet.dart';

class CommentsLikesSection extends StatelessWidget {
  final String postId;

  const CommentsLikesSection({super.key, required this.postId});

  static const int _previewLimit = 5;

  @override
  Widget build(BuildContext context) {
    final likesCount = context.select<PostsCubit, int>(
      (cubit) => switch (cubit.state) {
        PostsLoaded(:final posts) =>
          posts.where((p) => p.id == postId).firstOrNull?.likesCount ?? 0,
        _ => 0,
      },
    );

    if (likesCount == 0) return const SizedBox.shrink();

    return BlocProvider(
      create: (_) => PostLikersCubit(postId: postId, limit: _previewLimit)..load(),
      child: _LikesPreview(postId: postId, totalCount: likesCount),
    );
  }
}

class _LikesPreview extends StatelessWidget {
  const _LikesPreview({required this.postId, required this.totalCount});

  final String postId;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final formatted = NumberFormat.decimalPattern().format(totalCount);

    return BlocBuilder<PostLikersCubit, PostLikersState>(
      builder: (context, state) {
        final likers = state is PostLikersLoaded
            ? state.likers
            : const <PostLikerModel>[];
        final extra = totalCount - likers.length;

        return InkWell(
          onTap: () => showPostLikersSheet(context, postId),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: context.pagePadding,
              vertical: 12,
            ),
            child: Row(
              children: [
                Text(
                  '$formatted likes',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final liker in likers)
                        UserAvatar(imageUrl: liker.imageUrl, radius: 14),
                      if (likers.isNotEmpty && extra > 0)
                        Text('+$extra', style: textTheme.bodyMedium),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        );
      },
    );
  }
}
