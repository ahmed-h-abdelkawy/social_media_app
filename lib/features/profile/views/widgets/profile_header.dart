import 'package:flutter/material.dart';
import 'package:social_media_app/core/theme/app_colors.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/profile/models/profile_model.dart';
import 'package:social_media_app/features/profile/views/widgets/profile_actions.dart';
import 'package:social_media_app/features/profile/views/widgets/profile_cover.dart';

class ProfileHeader extends StatelessWidget {
  final ProfileModel profile;

  const ProfileHeader({super.key, required this.profile});

  static const double _avatarRadius = 54;
  static const double _avatarBorder = 3;
  static const double _avatarPadding = 3;

  /// القطر الكلي للصورة (النص + البادينج + البوردر) = 120.
  static const double _avatarDiameter =
      2 * (_avatarRadius + _avatarPadding + _avatarBorder);

  /// نص الصورة بيطلع تحت الكفر.
  static const double _avatarOverlap = _avatarDiameter / 2;

  @override
  Widget build(BuildContext context) {
    final user = profile.user;
    final textTheme = Theme.of(context).textTheme;
    final title = user.title?.trim();

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            _Cover(imageUrl: user.coverUrl),
            Positioned(
              bottom: -_avatarOverlap,
              child: _AvatarFrame(imageUrl: user.imageUrl),
            ),
          ],
        ),
        const SizedBox(height: _avatarOverlap + 16),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
          child: Column(
            children: [
              Text(
                user.name.isEmpty ? 'Unknown' : user.name,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (title != null && title.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  title,
                  style: textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        ProfileActions(profile: profile),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  final String? imageUrl;

  const _Cover({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      child: ProfileCover(imageUrl: imageUrl),
    );
  }
}

class _AvatarFrame extends StatelessWidget {
  final String? imageUrl;

  const _AvatarFrame({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border.all(
          color: AppColors.primary,
          width: ProfileHeader._avatarBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(ProfileHeader._avatarPadding),
        child: UserAvatar(imageUrl: imageUrl, radius: ProfileHeader._avatarRadius),
      ),
    );
  }
}
