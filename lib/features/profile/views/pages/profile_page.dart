import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/content_constrained.dart';
import 'package:social_media_app/features/posts/cubit/posts_cubit/posts_cubit.dart';
import 'package:social_media_app/features/posts/views/widgets/posts/posts_section.dart';
import 'package:social_media_app/features/profile/cubit/profile_cubit/profile_cubit.dart';
import 'package:social_media_app/features/profile/models/profile_model.dart';
import 'package:social_media_app/features/profile/views/widgets/profile_details_tab.dart';
import 'package:social_media_app/features/profile/views/widgets/profile_header.dart';
import 'package:social_media_app/features/profile/views/widgets/profile_stats.dart';
import 'package:social_media_app/features/profile/views/widgets/profile_tab_bar.dart';

class ProfilePage extends StatelessWidget {
  final String? userId;

  const ProfilePage({super.key, this.userId});

  @override
  Widget build(BuildContext context) {
    const view = _ProfileView();

    return BlocProvider(
      create: (_) => ProfileCubit(userId: userId)..load(),
      child: userId == null
          ? view
          : Scaffold(
              appBar: AppBar(title: const Text('Profile')),
              body: view,
            ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              previous is ProfileLoaded &&
              current is ProfileLoaded &&
              current.signOutFailures > previous.signOutFailures,
          listener: (context, _) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Could not sign out. Please try again.'),
                ),
              );
          },
        ),
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (previous, current) =>
              previous is ProfileLoaded &&
              current is ProfileLoaded &&
              current.followFailures > previous.followFailures,
          listener: (context, _) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Could not update follow. Please try again.'),
                ),
              );
          },
        ),
      ],
      child: SafeArea(
        bottom: false,
        child: ContentConstrained(
          child: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) => switch (state) {
              ProfileInitial() => const SizedBox.shrink(),
              ProfileLoading() => const Center(
                child: CircularProgressIndicator.adaptive(),
              ),
              ProfileFailure(:final message) => _ProfileError(message: message),
              ProfileLoaded(:final profile) => _ProfileContent(profile: profile),
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  final ProfileModel profile;

  const _ProfileContent({required this.profile});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PostsCubit(authorId: profile.user.id)..fetchPosts(),
      child: _ProfileScroll(profile: profile),
    );
  }
}

class _ProfileScroll extends StatefulWidget {
  final ProfileModel profile;

  const _ProfileScroll({required this.profile});

  @override
  State<_ProfileScroll> createState() => _ProfileScrollState();
}

class _ProfileScrollState extends State<_ProfileScroll> {
  int _tabIndex = 0;

  void _onTabTap(int index) {
    if (index != _tabIndex) setState(() => _tabIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    return DefaultTabController(
      length: 2,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: ProfileHeader(profile: profile)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
            sliver: SliverToBoxAdapter(
              child: ProfileStats(
                postsCount: profile.postsCount,
                followersCount: profile.followersCount,
                followingCount: profile.followingCount,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          SliverPersistentHeader(
            pinned: true,
            delegate: ProfileTabBarDelegate(onTap: _onTabTap),
          ),
          switch (_tabIndex) {
            0 => const ProfileDetailsTab(),
            _ => const PostsSection(),
          },
        ],
      ),
    );
  }
}

class _ProfileError extends StatelessWidget {
  final String message;

  const _ProfileError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(
            onPressed: () => context.read<ProfileCubit>().load(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
