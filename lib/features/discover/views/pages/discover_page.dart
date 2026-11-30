import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/content_constrained.dart';
import 'package:social_media_app/features/discover/cubit/discover_cubit/discover_cubit.dart';
import 'package:social_media_app/features/discover/views/widgets/discover_user_tile.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DiscoverCubit()..load(),
      child: const _DiscoverView(),
    );
  }
}

class _DiscoverView extends StatelessWidget {
  const _DiscoverView();

  @override
  Widget build(BuildContext context) {
    final padding = context.pagePadding;

    return BlocListener<DiscoverCubit, DiscoverState>(
      listenWhen: (previous, current) =>
          previous is DiscoverLoaded &&
          current is DiscoverLoaded &&
          current.failedFollowCount > previous.failedFollowCount,
      listener: (context, _) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('Could not update follow. Please try again.'),
            ),
          );
      },
      child: SafeArea(
        bottom: false,
        child: ContentConstrained(
          child: RefreshIndicator(
            onRefresh: () => context.read<DiscoverCubit>().refresh(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(padding, 16, padding, 16),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Discover People',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                BlocBuilder<DiscoverCubit, DiscoverState>(
                  builder: (context, state) => switch (state) {
                    DiscoverInitial() => const SliverToBoxAdapter(
                      child: SizedBox.shrink(),
                    ),
                    DiscoverLoading() => const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator.adaptive()),
                    ),
                    DiscoverFailure(:final message) => SliverFillRemaining(
                      hasScrollBody: false,
                      child: _DiscoverError(message: message),
                    ),
                    DiscoverLoaded(:final users) when users.isEmpty =>
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text('No one to discover yet.')),
                      ),
                    DiscoverLoaded(:final users) => SliverPadding(
                      padding: EdgeInsets.fromLTRB(padding, 0, padding, 24),
                      sliver: SliverList.separated(
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return DiscoverUserTile(
                            key: ValueKey(user.id),
                            user: user,
                            onTap: () => context.pushNamed(
                              AppRoutes.userProfileName,
                              pathParameters: {'userId': user.id},
                            ),
                            onFollowTap: () =>
                                context.read<DiscoverCubit>().toggleFollow(user.id),
                          );
                        },
                      ),
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiscoverError extends StatelessWidget {
  final String message;

  const _DiscoverError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(
            onPressed: () => context.read<DiscoverCubit>().load(),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
