import 'package:flutter/material.dart';

class FollowButton extends StatelessWidget {
  const FollowButton({
    super.key,
    required this.isFollowing,
    required this.onPressed,
    this.minWidth = 104,
  });

  final bool isFollowing;
  final VoidCallback? onPressed;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final minimumSize = Size(minWidth, 40);

    return isFollowing
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(minimumSize: minimumSize),
            child: const Text('Following'),
          )
        : ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(minimumSize: minimumSize),
            child: const Text('Follow'),
          );
  }
}
