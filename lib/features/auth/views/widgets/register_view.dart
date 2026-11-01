import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/router/app_routes.dart';
import 'package:social_media_app/core/utils/validators.dart';
import 'package:social_media_app/core/views/widgets/main_button.dart';
import 'package:social_media_app/core/views/widgets/password_text_field.dart';
import 'package:social_media_app/features/auth/cubit/auth_cubit/auth_cubit.dart';
import 'package:social_media_app/features/auth/views/widgets/social_auth_section.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().signUpWithEmail(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              const SizedBox(height: 5),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter your name',
                ),
                validator: (v) => Validators.notEmpty(v, 'Please enter your name'),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'Enter your email',
                ),
                validator: Validators.email,
              ),
              const SizedBox(height: 15),
              PasswordTextField(
                controller: _passwordController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
              ),
              const SizedBox(height: 15),
              PasswordTextField(
                controller: _confirmPasswordController,
                label: 'Confirm password',
                hint: 'Confirm your password',
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) =>
                    v == _passwordController.text ? null : 'Passwords do not match',
              ),
              const SizedBox(height: 30),
              BlocConsumer<AuthCubit, AuthState>(
                listenWhen: (_, current) =>
                    current is AuthSuccess ||
                    current is AuthEmailConfirmationRequired ||
                    current is AuthFailure,
                listener: (context, state) {
                  final messenger = ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar();
                  if (state is AuthSuccess) {
                    context.goNamed(AppRoutes.homeName);
                  } else if (state is AuthEmailConfirmationRequired) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Check your email to confirm your account'),
                      ),
                    );
                  } else if (state is AuthFailure) {
                    messenger.showSnackBar(SnackBar(content: Text(state.error)));
                  }
                },
                builder: (context, state) => MainButton(
                  isLoading: state is AuthLoading,
                  onPressed: _submit,
                  child: const Text('Sign Up'),
                ),
              ),
              const SizedBox(height: 30),
              const SocialAuthSection(title: 'Or sign up with'),
            ],
          ),
        ),
      ),
    );
  }
}
