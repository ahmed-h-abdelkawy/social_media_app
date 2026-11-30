import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';
import 'package:social_media_app/core/views/widgets/theme_mode_sheet.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:social_media_app/features/follow/views/widgets/follow_button.dart';
import 'package:social_media_app/features/posts/cubit/posts_cubit/posts_cubit.dart';
import 'package:social_media_app/features/profile/cubit/profile_cubit/profile_cubit.dart';
import 'package:social_media_app/features/profile/models/profile_model.dart';

class ProfileActions extends StatelessWidget {
  final ProfileModel profile;

  const ProfileActions({super.key, required this.profile});

  Future<void> _edit(BuildContext context) async {
    final updated = await context.pushNamed<UserData>(
      AppRoutes.editProfileName,
      extra: profile.user,
    );
    if (updated == null || !context.mounted) return;

    context.read<ProfileCubit>().applyUpdatedUser(updated);
    context.read<PostsCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    if (!profile.isMe) {
      return FollowButton(
        minWidth: 160,
        isFollowing: profile.isFollowedByMe,
        onPressed: () => context.read<ProfileCubit>().toggleFollow(),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 200),
          child: OutlinedButton(
            onPressed: () => _edit(context),
            child: const Text('Edit Profile'),
          ),
        ),
        const SizedBox(width: 8),
        const _SettingsMenu(),
      ],
    );
  }
}

enum _ProfileMenuAction { theme, signOut }

class _SettingsMenu extends StatelessWidget {
  const _SettingsMenu();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_ProfileMenuAction>(
      tooltip: 'Settings',
      icon: const Icon(Icons.settings_outlined),
      onSelected: (action) {
        switch (action) {
          case _ProfileMenuAction.theme:
            showThemeModeSheet(context);
          case _ProfileMenuAction.signOut:
            context.read<ProfileCubit>().signOut();
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _ProfileMenuAction.theme,
          child: ListTile(
            leading: Icon(Icons.brightness_6_outlined),
            title: Text('Theme'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: _ProfileMenuAction.signOut,
          child: ListTile(
            leading: Icon(Icons.logout),
            title: Text('Sign out'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
