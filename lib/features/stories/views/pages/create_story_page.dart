import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/utils/responsive.dart';
import 'package:social_media_app/core/views/widgets/content_constrained.dart';
import 'package:social_media_app/core/views/widgets/main_button.dart';
import 'package:social_media_app/features/stories/cubit/create_story_cubit/create_story_cubit.dart';

class CreateStoryPage extends StatelessWidget {
  const CreateStoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateStoryCubit(),
      child: const _CreateStoryView(),
    );
  }
}

class _CreateStoryView extends StatelessWidget {
  const _CreateStoryView();

  void _onStateChanged(BuildContext context, CreateStoryState state) {
    switch (state.status) {
      case CreateStoryStatus.success:
        context.pop(true);
      case CreateStoryStatus.failure:
        final message = state.errorMessage;
        if (message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      case CreateStoryStatus.idle ||
          CreateStoryStatus.picking ||
          CreateStoryStatus.publishing:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPublishing = context.select<CreateStoryCubit, bool>(
      (cubit) => cubit.state.status == CreateStoryStatus.publishing,
    );
    final padding = context.pagePadding;

    return BlocListener<CreateStoryCubit, CreateStoryState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onStateChanged,
      child: PopScope(
        // مينفعش نخرج في نص الرفع.
        canPop: !isPublishing,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close),
              onPressed: isPublishing ? null : () => context.pop(),
            ),
            title: const Text('New Story'),
          ),
          body: SafeArea(
            child: ContentConstrained(
              child: Padding(
                padding: EdgeInsets.fromLTRB(padding, 16, padding, 24),
                child: const _CreateStoryBody(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateStoryBody extends StatelessWidget {
  const _CreateStoryBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreateStoryCubit, CreateStoryState>(
      builder: (context, state) {
        final cubit = context.read<CreateStoryCubit>();
        final image = state.image;

        if (image == null) {
          return _PickerOptions(
            isPicking: state.status == CreateStoryStatus.picking,
            onGallery: cubit.pickFromGallery,
            onCamera: cubit.takePhoto,
          );
        }

        return Column(
          children: [
            Expanded(
              child: _Preview(
                image: image,
                onRemove: state.isBusy ? null : cubit.removeImage,
              ),
            ),
            const SizedBox(height: 16),
            MainButton(
              isLoading: state.status == CreateStoryStatus.publishing,
              onPressed: state.isBusy ? null : cubit.publish,
              child: const Text('Share to your story'),
            ),
          ],
        );
      },
    );
  }
}

class _PickerOptions extends StatelessWidget {
  final bool isPicking;
  final VoidCallback onGallery;
  final VoidCallback onCamera;

  const _PickerOptions({
    required this.isPicking,
    required this.onGallery,
    required this.onCamera,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.auto_stories_outlined,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text('Share a moment', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Your story disappears after 24 hours.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (isPicking)
                  const CircularProgressIndicator.adaptive()
                else ...[
                  ElevatedButton.icon(
                    onPressed: onGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Choose from gallery'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: onCamera,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Take a photo'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Preview extends StatelessWidget {
  final XFile image;
  final VoidCallback? onRemove;

  const _Preview({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(File(image.path), fit: BoxFit.contain, cacheWidth: 1080),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: IconButton.filled(
                tooltip: 'Remove photo',
                onPressed: onRemove,
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
