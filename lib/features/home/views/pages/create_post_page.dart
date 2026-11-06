import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/content_constrained.dart';
import 'package:social_media_app/features/auth/cubit/current_user_cubit/current_user_cubit.dart';
import 'package:social_media_app/features/home/cubit/create_post_cubit/create_post_cubit.dart';
import 'package:social_media_app/features/home/views/widgets/create_post/create_post_actions.dart';
import 'package:social_media_app/features/home/views/widgets/create_post/create_post_attachments.dart';
import 'package:social_media_app/features/home/views/widgets/create_post/create_post_author_row.dart';
import 'package:social_media_app/features/home/views/widgets/create_post/create_post_submit_button.dart';
import 'package:social_media_app/features/home/views/widgets/create_post/create_post_text_field.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onStateChanged(BuildContext context, CreatePostState state) {
    switch (state.status) {
      case CreatePostStatus.success:
        context.pop(true);
      case CreatePostStatus.failure:
        final message = state.errorMessage;
        if (message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      case CreatePostStatus.idle ||
          CreatePostStatus.picking ||
          CreatePostStatus.submitting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => CreatePostCubit()),
        BlocProvider(create: (_) => CurrentUserCubit()..load()),
      ],
      child: BlocListener<CreatePostCubit, CreatePostState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStateChanged,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close),
              onPressed: () => context.pop(),
            ),
            title: const Text('Create Post'),
            actions: [
              CreatePostSubmitButton(controller: _textController),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: ContentConstrained(
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          const CreatePostAuthorRow(),
                          const SizedBox(height: 8),
                          CreatePostTextField(controller: _textController),
                          const CreatePostAttachments(),
                          const Spacer(),
                          const Divider(height: 1),
                          const CreatePostActions(),
                        ],
                      ),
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
