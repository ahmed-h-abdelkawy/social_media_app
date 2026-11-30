import 'package:flutter/material.dart';
import 'package:social_media_app/core/utils/responsive.dart';

class ProfileDetailsTab extends StatelessWidget {
  const ProfileDetailsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(context.pagePadding, 16, context.pagePadding, 24),
      sliver: const SliverToBoxAdapter(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Details will be displayed here'),
          ),
        ),
      ),
    );
  }
}
