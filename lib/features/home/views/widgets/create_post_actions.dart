import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/theme/app_colors.dart';
import 'package:social_media_app/features/home/cubit/create_post_cubit/create_post_cubit.dart';

class CreatePostActions extends StatelessWidget {
  const CreatePostActions({super.key});

  @override
  Widget build(BuildContext context) {
    final isBusy = context.select<CreatePostCubit, bool>(
      (cubit) => cubit.state.isBusy,
    );
    final cubit = context.read<CreatePostCubit>();

    return Column(
      children: [
        _ActionTile(
          icon: Icons.photo_camera_outlined,
          label: 'Camera',
          onTap: isBusy ? null : cubit.takePhoto,
        ),
        _ActionTile(
          icon: Icons.image_outlined,
          label: 'Upload Image',
          onTap: isBusy ? null : cubit.pickImageFromGallery,
        ),
        _ActionTile(
          icon: Icons.attach_file,
          label: 'Upload File',
          onTap: isBusy ? null : cubit.pickFile,
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label),
      onTap: onTap,
    );
  }
}
