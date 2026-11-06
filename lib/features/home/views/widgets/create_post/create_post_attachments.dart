import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/features/home/cubit/create_post_cubit/create_post_cubit.dart';

class CreatePostAttachments extends StatelessWidget {
  const CreatePostAttachments({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreatePostCubit, CreatePostState>(
      buildWhen: (previous, current) =>
          previous.image?.path != current.image?.path ||
          previous.file?.path != current.file?.path ||
          previous.status != current.status,
      builder: (context, state) {
        final cubit = context.read<CreatePostCubit>();
        final image = state.image;
        final file = state.file;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.status == CreatePostStatus.picking)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator.adaptive()),
              ),
            if (image != null) ...[
              const SizedBox(height: 12),
              _ImagePreview(image: image, onRemove: cubit.removeImage),
            ],
            if (file != null) ...[
              const SizedBox(height: 12),
              _FileChip(file: file, onRemove: cubit.removeFile),
            ],
          ],
        );
      },
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final XFile image;
  final VoidCallback onRemove;

  const _ImagePreview({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(File(image.path), fit: BoxFit.cover, cacheWidth: 1080),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: IconButton.filled(
                tooltip: 'Remove image',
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

class _FileChip extends StatelessWidget {
  final XFile file;
  final VoidCallback onRemove;

  const _FileChip({required this.file, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.insert_drive_file_outlined),
        title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          tooltip: 'Remove file',
          onPressed: onRemove,
          icon: const Icon(Icons.close),
        ),
      ),
    );
  }
}
