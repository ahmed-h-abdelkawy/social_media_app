import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/home/cubit/create_post_cubit/create_post_cubit.dart';

class CreatePostSubmitButton extends StatelessWidget {
  const CreatePostSubmitButton({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final status = context.select<CreatePostCubit, CreatePostStatus>(
      (cubit) => cubit.state.status,
    );
    final isBusy = context.select<CreatePostCubit, bool>(
      (cubit) => cubit.state.isBusy,
    );

    if (status == CreatePostStatus.submitting) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Center(
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final canPost = value.text.trim().isNotEmpty && !isBusy;

        return TextButton(
          onPressed: canPost
              ? () {
                  FocusScope.of(context).unfocus();
                  context.read<CreatePostCubit>().submit(value.text);
                }
              : null,
          child: const Text('Post'),
        );
      },
    );
  }
}
