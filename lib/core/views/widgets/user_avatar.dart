import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;

  const UserAvatar({super.key, this.imageUrl, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;

    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      backgroundImage: url == null ? null : CachedNetworkImageProvider(url),
      child: url == null ? Icon(Icons.person, size: radius) : null,
    );
  }
}
