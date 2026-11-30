import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:social_media_app/core/views/widgets/user_avatar.dart';
import 'package:social_media_app/features/discover/models/discover_user.dart';
import 'package:social_media_app/features/follow/views/widgets/follow_button.dart';

class DiscoverUserTile extends StatelessWidget {
  final DiscoverUser user;
  final VoidCallback onTap;
  final VoidCallback onFollowTap;

  const DiscoverUserTile({
    super.key,
    required this.user,
    required this.onTap,
    required this.onFollowTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = user.name.isEmpty ? 'Unknown' : user.name;
    final title = user.title?.trim();
    final followers = NumberFormat.compact().format(user.followersCount);
    final label = user.followersCount == 1 ? 'follower' : 'followers';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              UserAvatar(imageUrl: user.imageUrl, radius: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (title != null && title.isNotEmpty)
                      Text(
                        title,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 2),
                    Text(
                      '$followers $label',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FollowButton(isFollowing: user.isFollowedByMe, onPressed: onFollowTap),
            ],
          ),
        ),
      ),
    );
  }
}
