import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';
import 'package:social_media_app/core/views/pages/not_found_page.dart';
import 'package:social_media_app/core/views/widgets/main_shell.dart';
import 'package:social_media_app/features/auth/views/pages/auth_page.dart';
import 'package:social_media_app/features/discover/views/pages/discover_page.dart';
import 'package:social_media_app/features/home/views/pages/create_post_page.dart';
import 'package:social_media_app/features/home/views/pages/home_page.dart';
import 'package:social_media_app/features/profile/views/pages/profile_page.dart';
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
  late final StreamSubscription<dynamic> _sub;

  _AuthRefreshNotifier(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
