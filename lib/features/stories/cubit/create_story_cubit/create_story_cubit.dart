import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/services/file_picker_services.dart';
import 'package:social_media_app/core/services/storage_services.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/stories/services/stories_services.dart';

part 'create_story_state.dart';

class CreateStoryCubit extends Cubit<CreateStoryState> {
  final StoriesServices _storiesServices;
  final FilePickersServices _pickerServices;

  CreateStoryCubit({
    StoriesServices? storiesServices,
    FilePickersServices? pickerServices,
  }) : _storiesServices = storiesServices ?? StoriesServices(),
       _pickerServices = pickerServices ?? FilePickersServices(),
       super(const CreateStoryState());

  static const _publishError = 'Could not share your story. Please try again.';
  static const _pickError = 'Could not open that. Please check permissions.';

  void _emitIfOpen(CreateStoryState state) {
    if (!isClosed) emit(state);
  }

  void _emitFailure(String message) => _emitIfOpen(
    state.copyWith(status: CreateStoryStatus.failure, errorMessage: message),
  );

  Future<void> pickFromGallery() =>
      _pick(_pickerServices.pickImage, 'pick story image');

  Future<void> takePhoto() => _pick(_pickerServices.takePhoto, 'take story photo');

  Future<void> _pick(Future<XFile?> Function() picker, String operation) async {
    if (state.isBusy) return;
    emit(state.copyWith(status: CreateStoryStatus.picking, clearError: true));

    try {
      final image = await picker();
      // image == null يعني المستخدم لغى، مش خطأ.
      _emitIfOpen(state.copyWith(status: CreateStoryStatus.idle, image: image));
    } catch (e, st) {
      log('$operation failed', error: e, stackTrace: st);
      _emitFailure(_pickError);
    }
  }

  void removeImage() => emit(state.copyWith(clearImage: true));

  Future<void> publish() async {
    final image = state.image;
    if (image == null || state.isBusy) return;

    emit(state.copyWith(status: CreateStoryStatus.publishing, clearError: true));

    try {
      await _storiesServices.createStory(image);
      _emitIfOpen(state.copyWith(status: CreateStoryStatus.success));
    } on DatabaseException {
      _emitFailure(_publishError);
    } on UploadException {
      _emitFailure(_publishError);
    } catch (e, st) {
      log('createStory failed', error: e, stackTrace: st);
      _emitFailure(_publishError);
    }
  }
}
