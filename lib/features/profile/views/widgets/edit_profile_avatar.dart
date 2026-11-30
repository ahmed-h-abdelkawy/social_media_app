import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/theme/app_colors.dart';
import 'package:social_media_app/features/profile/cubit/edit_profile_cubit/edit_profile_cubit.dart';

class EditProfileAvatar extends StatelessWidget {
  final String? currentImageUrl;

  const EditProfileAvatar({super.key, required this.currentImageUrl});

  static const double _radius = 56;

  Future<void> _showOptions(BuildContext context) {
    final cubit = context.read<EditProfileCubit>();

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                cubit.pickFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                cubit.takePhoto();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pickedPath = context.select<EditProfileCubit, String?>(
      (cubit) => cubit.state.pickedImage?.path,
    );
    final isPicking = context.select<EditProfileCubit, bool>(
      (cubit) => cubit.state.isPicking(EditProfileImageSlot.avatar),
    );
    final isBusy = context.select<EditProfileCubit, bool>(
      (cubit) => cubit.state.isBusy,
    );

    final url = currentImageUrl;
    final ImageProvider? image = pickedPath != null
        ? ResizeImage(FileImage(File(pickedPath)), width: 400)
        : (url == null ? null : CachedNetworkImageProvider(url));

    return Semantics(
      button: true,
      label: 'Change profile photo',
      child: GestureDetector(
        onTap: isBusy ? null : () => _showOptions(context),
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircleAvatar(
              radius: _radius,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              backgroundImage: image,
              child: image == null ? const Icon(Icons.person, size: _radius) : null,
            ),
            if (isPicking) const CircularProgressIndicator.adaptive(),
            PositionedDirectional(
              bottom: 0,
              end: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.photo_camera, size: 18, color: AppColors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
