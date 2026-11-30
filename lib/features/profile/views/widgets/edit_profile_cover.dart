import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/theme/app_colors.dart';
import 'package:social_media_app/features/profile/cubit/edit_profile_cubit/edit_profile_cubit.dart';
import 'package:social_media_app/features/profile/views/widgets/profile_cover.dart';

class EditProfileCover extends StatelessWidget {
  final String? currentCoverUrl;

  const EditProfileCover({super.key, required this.currentCoverUrl});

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
                cubit.pickCoverFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                cubit.takeCoverPhoto();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final picked = context.select<EditProfileCubit, XFile?>(
      (cubit) => cubit.state.pickedCover,
    );
    final isPicking = context.select<EditProfileCubit, bool>(
      (cubit) => cubit.state.isPicking(EditProfileImageSlot.cover),
    );
    final isBusy = context.select<EditProfileCubit, bool>(
      (cubit) => cubit.state.isBusy,
    );

    return Semantics(
      button: true,
      label: 'Change cover photo',
      child: GestureDetector(
        onTap: isBusy ? null : () => _showOptions(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              ProfileCover(imageUrl: currentCoverUrl, localImage: picked),
              if (isPicking)
                const Positioned.fill(
                  child: Center(child: CircularProgressIndicator.adaptive()),
                ),
              PositionedDirectional(
                top: 8,
                end: 8,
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
                    child: Icon(
                      Icons.photo_camera,
                      size: 18,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
