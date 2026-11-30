import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/auth/cubit/auth_cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:social_media_app/core/constants/app_assets.dart';

class SocialAuthSection extends StatelessWidget {
  const SocialAuthSection({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLoading = context.select(
      (AuthCubit cubit) => cubit.state is AuthLoading,
    );

    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(endIndent: 20)),
            Text(title, style: textTheme.titleSmall),
            const Expanded(child: Divider(indent: 20)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: isLoading
                  ? null
                  : () => context.read<AuthCubit>().signInWithGoogle(),
              icon: Image.asset(AppAssets.google, height: 50, width: 50),
              tooltip: 'Google',
            ),
            IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sign in with Facebook is coming soon'),
                  ),
                );
              },
              icon: Image.asset(AppAssets.facebook, height: 60, width: 60),
              tooltip: 'Facebook',
            ),
            IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sign in with Apple is coming soon')),
                );
              },
              icon: Image.asset(
                AppAssets.apple,
                height: 55,
                width: 55,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              tooltip: 'Apple',
            ),
          ],
        ),
      ],
    );
  }
}
