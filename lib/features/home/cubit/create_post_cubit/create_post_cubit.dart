import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/services/file_picker_services.dart';
import 'package:social_media_app/core/services/storage_services.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/home/services/home_services.dart';

part 'create_post_state.dart';

class CreatePostCubit extends Cubit<CreatePostState> {
  final HomeServices _homeServices;
  final FilePickersServices _pickerServices;

  CreatePostCubit({HomeServices? homeServices, FilePickersServices? pickerServices})
    : _homeServices = homeServices ?? HomeServices(),
      _pickerServices = pickerServices ?? FilePickersServices(),
      super(const CreatePostState());

  /// The same check constraint in Database
  static const int maxTextLength = 5000;

  static const _submitError = 'Could not publish your post. Please try again.';
  static const _pickError = 'Could not open that. Please check permissions.';
  static const _fileTooLarge = 'File is too large. The limit is 10 MB.';

  void _emitIfOpen(CreatePostState state) {
    if (!isClosed) emit(state);
  }

  // ---------------- Pick ----------------

  Future<void> pickImageFromGallery() =>
      _pickImage(_pickerServices.pickImage, 'pick image');

  Future<void> takePhoto() => _pickImage(_pickerServices.takePhoto, 'take photo');

  Future<void> _pickImage(Future<XFile?> Function() picker, String operation) async {
    if (state.isBusy) return;
    emit(state.copyWith(status: CreatePostStatus.picking, clearError: true));

    try {
      final image = await picker();
      // image == null يعني المستخدم لغى، مش خطأ.
      _emitIfOpen(state.copyWith(status: CreatePostStatus.idle, image: image));
    } catch (e, st) {
      log('$operation failed', error: e, stackTrace: st);
      _emitIfOpen(
        state.copyWith(status: CreatePostStatus.failure, errorMessage: _pickError),
      );
    }
  }

  Future<void> pickFile() async {
    if (state.isBusy) return;
    emit(state.copyWith(status: CreatePostStatus.picking, clearError: true));

    try {
      final file = await _pickerServices.pickFile();

      if (file != null && await file.length() > FilePickersServices.maxFileBytes) {
        _emitIfOpen(
          state.copyWith(
            status: CreatePostStatus.failure,
            errorMessage: _fileTooLarge,
          ),
        );
        return;
      }

      _emitIfOpen(state.copyWith(status: CreatePostStatus.idle, file: file));
    } catch (e, st) {
      log('pick file failed', error: e, stackTrace: st);
      _emitIfOpen(
        state.copyWith(status: CreatePostStatus.failure, errorMessage: _pickError),
      );
    }
  }

  void removeImage() => _emitIfOpen(state.copyWith(clearImage: true));

  void removeFile() => _emitIfOpen(state.copyWith(clearFile: true));

  // ---------------- Submit ----------------

  Future<void> submit(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || text.length > maxTextLength) return;
    if (state.isBusy) return;

    emit(state.copyWith(status: CreatePostStatus.submitting, clearError: true));

    try {
      await _homeServices.createPost(
        text: text,
        image: state.image,
        file: state.file,
      );
      _emitIfOpen(state.copyWith(status: CreatePostStatus.success));
    } on DatabaseException {
      _emitIfOpen(
        state.copyWith(status: CreatePostStatus.failure, errorMessage: _submitError),
      );
    } on UploadException {
      _emitIfOpen(
        state.copyWith(status: CreatePostStatus.failure, errorMessage: _submitError),
      );
    } catch (e, st) {
      log('createPost failed', error: e, stackTrace: st);
      _emitIfOpen(
        state.copyWith(status: CreatePostStatus.failure, errorMessage: _submitError),
      );
    }
  }
}
