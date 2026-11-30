import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/features/posts/cubit/comments_cubit/comments_cubit.dart';
import 'package:social_media_app/features/posts/cubit/posts_cubit/posts_cubit.dart';

class CommentComposer extends StatefulWidget {
  final String postId;

  const CommentComposer({super.key, required this.postId});

  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => context.read<CommentsCubit>().submit(_controller.text);

  void _onSubmitStatusChanged(BuildContext context, CommentsState state) {
    if (state.submitStatus == CommentSubmitStatus.success) {
      _controller.clear();
      context.read<PostsCubit>().commentAdded(widget.postId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.select<CommentsCubit, bool>(
      (cubit) => cubit.state.isSubmitting,
    );

    return BlocListener<CommentsCubit, CommentsState>(
      listenWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus,
      listener: _onSubmitStatusChanged,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(context.pagePadding, 8, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SubmitError(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      readOnly: isSubmitting,
                      minLines: 1,
                      maxLines: 4,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                          CommentsCubit.maxTextLength,
                        ),
                      ],
                      decoration: const InputDecoration(
                        hintText: 'Write a comment...',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _SendButton(controller: _controller, onSend: _submit),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _SendButton({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.select<CommentsCubit, bool>(
      (cubit) => cubit.state.isSubmitting,
    );

    if (isSubmitting) {
      return const SizedBox.square(
        dimension: 48,
        child: Padding(
          padding: EdgeInsets.all(14),
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
    }

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return IconButton(
          tooltip: 'Send',
          onPressed: value.text.trim().isEmpty ? null : onSend,
          icon: const Icon(Icons.send_rounded),
        );
      },
    );
  }
}

class _SubmitError extends StatelessWidget {
  const _SubmitError();

  @override
  Widget build(BuildContext context) {
    final message = context.select<CommentsCubit, String?>(
      (cubit) => cubit.state.submitStatus == CommentSubmitStatus.failure
          ? cubit.state.submitError
          : null,
    );

    if (message == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
