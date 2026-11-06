import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/features/home/cubit/comments_cubit/comments_cubit.dart';
import 'package:social_media_app/features/home/cubit/posts_cubit/posts_cubit.dart';
import 'package:social_media_app/features/home/views/widgets/comments/comment_composer.dart';
import 'package:social_media_app/features/home/views/widgets/comments/comments_likes_section.dart';
import 'package:social_media_app/features/home/views/widgets/comments/comments_list_section.dart';

/// الشيت بتتفتح فوق الـ Navigator، فمش تحت BlocProvider بتاع الصفحة.
/// عشان كده بنعدّي PostsCubit بـ BlocProvider.value.
Future<void> showCommentsSheet(BuildContext context, String postId) {
  final postsCubit = context.read<PostsCubit>();

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: Breakpoints.contentMaxWidth),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: postsCubit),
        BlocProvider(create: (_) => CommentsCubit(postId: postId)..load()),
      ],
      child: CommentsSheet(postId: postId),
    ),
  );
}

class CommentsSheet extends StatelessWidget {
  const CommentsSheet({super.key, required this.postId});

  final String postId;

  static const double _heightFactor = 0.85;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * _heightFactor;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.pagePadding,
                0,
                context.pagePadding,
                12,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'Comments',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: CommentsLikesSection(postId: postId)),
                  const CommentsListSection(),
                ],
              ),
            ),
            const Divider(height: 1),
            CommentComposer(postId: postId),
          ],
        ),
      ),
    );
  }
}
