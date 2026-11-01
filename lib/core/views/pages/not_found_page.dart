import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 100,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 20),
            Text('404 - Page Not Found', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => context.goNamed(AppRoutes.authName),
              child: const Text('Go to login'),
            ),
          ],
        ),
      ),
    );
  }
}
