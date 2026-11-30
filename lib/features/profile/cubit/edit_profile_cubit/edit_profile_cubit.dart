import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/services/file_picker_services.dart';
import 'package:social_media_app/core/services/storage_services.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:social_media_app/features/profile/services/profile_services.dart';

part 'edit_profile_state.dart';

class EditProfileCubit extends Cubit<EditProfileState> {
  final UserData user;
  final ProfileServices _profileServices;
  final FilePickersServices _pickerServices;

  EditProfileCubit({
    required this.user,
    ProfileServices? profileServices,
    FilePickersServices? pickerServices,
  }) : _profileServices = profileServices ?? ProfileServices(),
       _pickerServices = pickerServices ?? FilePickersServices(),
       super(const EditProfileState());

  /// نفس الحدود الموجودة في check constraints في الداتابيز.
  static const int maxNameLength = 60;
  static const int maxTitleLength = 80;

  static const _saveError = 'Could not save your changes. Please try again.';
  static const _pickError = 'Could not open that. Please check permissions.';

  void _emitIfOpen(EditProfileState state) {
    if (!isClosed) emit(state);
  }

  // ---------------- Pick ----------------

  Future<void> pickFromGallery() =>
      _pick(_pickerServices.pickImage, EditProfileImageSlot.avatar, 'pick avatar');

  Future<void> takePhoto() => _pick(
    _pickerServices.takePhoto,
    EditProfileImageSlot.avatar,
    'take avatar photo',
  );

  Future<void> pickCoverFromGallery() =>
      _pick(_pickerServices.pickImage, EditProfileImageSlot.cover, 'pick cover');

  Future<void> takeCoverPhoto() => _pick(
    _pickerServices.takePhoto,
    EditProfileImageSlot.cover,
    'take cover photo',
  );

  Future<void> _pick(
    Future<XFile?> Function() picker,
    EditProfileImageSlot slot,
    String operation,
  ) async {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        status: EditProfileStatus.picking,
        pickingSlot: slot,
        clearError: true,
      ),
    );

    try {
      final image = await picker();
      // image == null يعني المستخدم لغى، مش خطأ، والصورة القديمة بتفضل.
      _emitIfOpen(
        state.copyWith(
          status: EditProfileStatus.idle,
          clearPickingSlot: true,
          pickedImage: slot == EditProfileImageSlot.avatar ? image : null,
          pickedCover: slot == EditProfileImageSlot.cover ? image : null,
        ),
      );
    } catch (e, st) {
      log('$operation failed', error: e, stackTrace: st);
      _emitIfOpen(
        state.copyWith(
          status: EditProfileStatus.failure,
          clearPickingSlot: true,
          errorMessage: _pickError,
        ),
      );
    }
  }

  // ---------------- Save ----------------

  Future<void> save({required String rawName, required String rawTitle}) async {
    if (state.isBusy) return;

    final name = rawName.trim();
    final title = rawTitle.trim();
    if (name.isEmpty ||
        name.length > maxNameLength ||
        title.length > maxTitleLength) {
      return;
    }

    final newTitle = title.isEmpty ? null : title;
    final oldTitle = (user.title?.trim().isEmpty ?? true) ? null : user.title;

    final unchanged =
        name == user.name &&
        newTitle == oldTitle &&
        state.pickedImage == null &&
        state.pickedCover == null;
    if (unchanged) {
      emit(state.copyWith(status: EditProfileStatus.success));
      return;
    }

    emit(state.copyWith(status: EditProfileStatus.saving, clearError: true));

    try {
      final updated = await _profileServices.updateProfile(
        current: user,
        name: name,
        title: newTitle,
        newAvatar: state.pickedImage,
        newCover: state.pickedCover,
      );
      _emitIfOpen(
        state.copyWith(status: EditProfileStatus.success, updatedUser: updated),
      );
    } on DatabaseException {
      _emitFailure(_saveError);
    } on UploadException {
      _emitFailure(_saveError);
    } catch (e, st) {
      log('updateProfile failed', error: e, stackTrace: st);
      _emitFailure(_saveError);
    }
  }

  void _emitFailure(String message) => _emitIfOpen(
    state.copyWith(status: EditProfileStatus.failure, errorMessage: message),
  );
}
