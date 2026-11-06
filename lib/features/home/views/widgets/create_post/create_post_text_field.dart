import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:social_media_app/features/home/cubit/create_post_cubit/create_post_cubit.dart';

class CreatePostTextField extends StatelessWidget {
  final TextEditingController controller;

  const CreatePostTextField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      minLines: 5,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: [
        LengthLimitingTextInputFormatter(CreatePostCubit.maxTextLength),
      ],
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: const InputDecoration(
        hintText: "What's on your mind?",
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
