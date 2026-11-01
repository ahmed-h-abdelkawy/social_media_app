import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/constants/app_assets.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/content_constrained.dart';
import 'package:social_media_app/features/auth/cubit/auth_cubit/auth_cubit.dart';
import 'package:social_media_app/features/auth/views/widgets/login_view.dart';
import 'package:social_media_app/features/auth/views/widgets/register_view.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  static const List<Tab> _tabs = [Tab(text: 'Sign In'), Tab(text: 'Sign Up')];

  @override
  Widget build(BuildContext context) {
    return const AuthView(tabs: _tabs);
  }
}

class AuthView extends StatelessWidget {
  final List<Tab> tabs;

  const AuthView({super.key, required this.tabs});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        body: SafeArea(
          child: ContentConstrained(
            maxWidth: Breakpoints.formMaxWidth,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.pagePadding,
                vertical: 20,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 35),
                  Image.asset(AppAssets.logo, height: 48, fit: BoxFit.contain),
                  const SizedBox(height: 35),
                  TabBar(
                    tabs: tabs,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                  ),
                  const SizedBox(height: 50),
                  Expanded(
                    child: TabBarView(
                      children: [
                        BlocProvider(
                          create: (_) => AuthCubit(),
                          child: const LoginView(),
                        ),
                        BlocProvider(
                          create: (_) => AuthCubit(),
                          child: const RegisterView(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
