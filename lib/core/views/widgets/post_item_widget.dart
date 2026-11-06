import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:social_media_app/core/models/post_model.dart';

class PostItemWidget extends StatelessWidget {
  const PostItemWidget({
    super.key,
    required this.post,
    this.onLikeTap,
    this.onLikesCountTap,
    this.onCommentsTap,
  });

  final PostModel post;
  final VoidCallback? onLikeTap;
  final VoidCallback? onLikesCountTap;
  final VoidCallback? onCommentsTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PostHeader(post: post),
            const SizedBox(height: 12),
            Text(post.text, style: textTheme.bodyLarge),
            if (post.imageUrl case final url?) ...[
              const SizedBox(height: 12),
              _PostImage(url: url),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                _LikeAction(
                  isLiked: post.isLikedByMe,
                  count: post.likesCount,
                  onLikeTap: onLikeTap,
                  onCountTap: onLikesCountTap,
                ),
                const SizedBox(width: 8),
                _PostStat(
                  icon: Icons.mode_comment_outlined,
                  count: post.commentsCount,
                  label: 'comments',
                  onTap: onCommentsTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PostHeader extends StatelessWidget {
  const _PostHeader({required this.post});

  final PostModel post;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final avatarUrl = post.authorImageUrl;
    final name = post.authorName.isEmpty ? 'Unknown' : post.authorName;

    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: colorScheme.surfaceContainerHighest,
          backgroundImage: avatarUrl == null
              ? null
              : CachedNetworkImageProvider(avatarUrl),
          child: avatarUrl == null ? const Icon(Icons.person) : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                DateFormat.jm().format(post.createdAt.toLocal()),
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PostImage extends StatelessWidget {
  const _PostImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final placeholderColor = Theme.of(context).colorScheme.surfaceContainerHighest;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.cover,
          memCacheWidth: 1080,
          placeholder: (_, _) => ColoredBox(color: placeholderColor),
          errorWidget: (_, _, _) => ColoredBox(
            color: placeholderColor,
            child: const Center(child: Icon(Icons.broken_image_outlined)),
          ),
        ),
      ),
    );
  }
}

/// نقطتين ضغط منفصلتين: الأيقونة بتعمل لايك/شيل لايك، والرقم بيفتح قايمة الناس.
class _LikeAction extends StatelessWidget {
  const _LikeAction({
    required this.isLiked,
    required this.count,
    this.onLikeTap,
    this.onCountTap,
  });

  final bool isLiked;
  final int count;
  final VoidCallback? onLikeTap;
  final VoidCallback? onCountTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = NumberFormat.decimalPattern().format(count);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: isLiked ? 'Unlike' : 'Like',
          isSelected: isLiked,
          onPressed: onLikeTap,
          icon: const Icon(Icons.thumb_up_alt_outlined),
          selectedIcon: Icon(Icons.thumb_up_alt, color: theme.colorScheme.primary),
        ),
        InkWell(
          onTap: onCountTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Text(formatted, style: theme.textTheme.bodyLarge),
          ),
        ),
      ],
    );
  }
}

class _PostStat extends StatelessWidget {
  const _PostStat({
    required this.icon,
    required this.count,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final int count;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final formatted = NumberFormat.decimalPattern().format(count);

    return Semantics(
      label: '$formatted $label',
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22),
              const SizedBox(width: 6),
              Text(formatted, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ),
    );
  }
}
