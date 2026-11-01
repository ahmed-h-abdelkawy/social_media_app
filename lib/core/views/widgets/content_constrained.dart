import 'package:flutter/material.dart';
import 'package:social_media_app/core/utils/responsive.dart';

class ContentConstrained extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ContentConstrained({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.contentMaxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
