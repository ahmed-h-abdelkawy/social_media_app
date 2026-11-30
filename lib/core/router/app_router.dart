import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';
import 'package:social_media_app/core/views/pages/not_found_page.dart';
import 'package:social_media_app/core/views/widgets/main_shell.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:social_media_app/features/auth/views/pages/auth_page.dart';
import 'package:social_media_app/features/discover/views/pages/discover_page.dart';
import 'package:social_media_app/features/home/views/pages/create_post_page.dart';
import 'package:social_media_app/features/home/views/pages/home_page.dart';
import 'package:social_media_app/features/profile/views/pages/edit_profile_page.dart';
import 'package:social_media_app/features/profile/views/pages/profile_page.dart';
import 'package:social_media_app/features/stories/views/pages/create_story_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.homePage,
    refreshListenable: _AuthRefreshNotifier(
      Supabase.instance.client.auth.onAuthStateChange,
    ),
    redirect: _guard,
    routes: [
      GoRoute(
        path: AppRoutes.authPage,
        name: AppRoutes.authName,
        builder: (context, state) => const AuthPage(),
      ),
      GoRoute(
        path: AppRoutes.createPostPage,
        name: AppRoutes.createPostName,
        pageBuilder: (context, state) => const MaterialPage<bool>(
          fullscreenDialog: true,
          child: CreatePostPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.createStoryPage,
        name: AppRoutes.createStoryName,
        pageBuilder: (context, state) => const MaterialPage<bool>(
          fullscreenDialog: true,
          child: CreateStoryPage(),
        ),
      ),
      GoRoute(
        path: AppRoutes.editProfilePage,
        name: AppRoutes.editProfileName,
        redirect: (context, state) =>
            state.extra is UserData ? null : AppRoutes.profilePage,
        pageBuilder: (context, state) => MaterialPage<UserData>(
          key: state.pageKey,
          child: EditProfilePage(user: state.extra! as UserData),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.homePage,
                name: AppRoutes.homeName,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.discoverPage,
                name: AppRoutes.discoverName,
                builder: (context, state) => const DiscoverPage(),
                routes: [
                  GoRoute(
                    path: AppRoutes.userProfileSubPath,
                    name: AppRoutes.userProfileName,
                    builder: (context, state) {
                      final userId = state.pathParameters['userId']!;
                      return ProfilePage(key: ValueKey(userId), userId: userId);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profilePage,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const NotFoundPage(),
  );

  static String? _guard(BuildContext context, GoRouterState state) {
    final isLoggedIn = Supabase.instance.client.auth.currentSession != null;
    final isOnAuthPage = state.matchedLocation == AppRoutes.authPage;

    if (!isLoggedIn && !isOnAuthPage) return AppRoutes.authPage;
    if (isLoggedIn && isOnAuthPage) return AppRoutes.homePage;
    return null;
  }
}

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
