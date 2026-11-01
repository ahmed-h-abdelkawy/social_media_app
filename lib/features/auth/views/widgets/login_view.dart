import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';
import 'package:social_media_app/core/utils/validators.dart';
import 'package:social_media_app/core/views/widgets/main_button.dart';
import 'package:social_media_app/core/views/widgets/password_text_field.dart';
import 'package:social_media_app/features/auth/cubit/auth_cubit/auth_cubit.dart';
import 'package:social_media_app/features/auth/views/widgets/social_auth_section.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().signInWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 5),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  hintText: 'Enter your email',
                ),
                validator: Validators.email,
              ),
              const SizedBox(height: 25),
              PasswordTextField(
                controller: _passwordController,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                validator: (v) =>
                    Validators.notEmpty(v, 'Please enter your password'),
              ),
              Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: null, // هجيلك بعدين متقلقش
                  child: const Text('Forgot Password?'),
                ),
              ),
              const SizedBox(height: 15),
              BlocConsumer<AuthCubit, AuthState>(
                listenWhen: (_, current) =>
                    current is AuthSuccess || current is AuthFailure,
                listener: (context, state) {
                  if (state is AuthSuccess) {
                    context.goNamed(AppRoutes.homeName);
                  } else if (state is AuthFailure) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(state.error)));
                  }
                },
                builder: (context, state) => MainButton(
                  isLoading: state is AuthLoading,
                  onPressed: _submit,
                  child: const Text('Login'),
                ),
              ),
              const SizedBox(height: 20),
              const SocialAuthSection(title: 'Or sign in with'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account?", style: textTheme.titleMedium),
                  TextButton(
                    onPressed: () => DefaultTabController.of(context).animateTo(1),
                    child: const Text('Sign Up'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
