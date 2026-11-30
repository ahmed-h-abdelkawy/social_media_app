import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';
import 'package:social_media_app/core/theme/app_colors_extension.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/auth/cubit/current_user_cubit/current_user_cubit.dart';
import 'package:social_media_app/features/posts/cubit/posts_cubit/posts_cubit.dart';

class PostWritingCard extends StatelessWidget {
  const PostWritingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CurrentUserCubit()..load(),
      child: const _PostWritingCardView(),
    );
  }
}

class _PostWritingCardView extends StatelessWidget {
  const _PostWritingCardView();

  Future<void> _openCreatePost(BuildContext context) async {
    final posted = await context.pushNamed<bool>(AppRoutes.createPostName);
    if (posted == true && context.mounted) {
      context.read<PostsCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hintStyle = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(color: colors.grey);
    final imageUrl = context.select<CurrentUserCubit, String?>(
      (cubit) => switch (cubit.state) {
        CurrentUserLoaded(:final user) => user.imageUrl,
        _ => null,
      },
    );

    return Material(
      color: colors.babyBlueSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openCreatePost(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  UserAvatar(imageUrl: imageUrl),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "What's on your mind?",
                      style: hintStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  _ActionLabel(icon: Icons.image, label: 'Photo', style: hintStyle),
                  _ActionLabel(
                    icon: Icons.video_call_rounded,
                    label: 'Video',
                    style: hintStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextStyle? style;

  const _ActionLabel({required this.icon, required this.label, required this.style});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: context.appColors.babyBlue),
        const SizedBox(width: 5),
        Text(label, style: style),
      ],
    );
  }
}
