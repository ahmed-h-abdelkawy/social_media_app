import 'package:flutter/material.dart';

class ProfileTabBarDelegate extends SliverPersistentHeaderDelegate {
  final ValueChanged<int> onTap;

  ProfileTabBarDelegate({required this.onTap});

  static const double _height = kTextTabBarHeight;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: TabBar(
        onTap: onTap,
        tabs: const [
          Tab(text: 'Details'),
          Tab(text: 'Posts'),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant ProfileTabBarDelegate oldDelegate) => false;
}
