import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/home/models/story_model.dart';
import 'package:social_media_app/features/home/services/home_services.dart';

part 'stories_state.dart';

class StoriesCubit extends Cubit<StoriesState> {
  StoriesCubit({HomeServices? homeServices})
    : _homeServices = homeServices ?? HomeServices(),
      super(const StoriesInitial());

  final HomeServices _homeServices;

  static const _loadError = 'Could not load posts. Please try again.';

  void _emitIfOpen(StoriesState state) {
    if (!isClosed) emit(state);
  }

  Future<void> fetchStories() async {
    if (state is StoriesLoading) return;
    emit(const StoriesLoading());
    try {
      final stories = await _homeServices.fetchStories();
      _emitIfOpen(StoriesLoaded(stories));
    } on DatabaseException {
      _emitIfOpen(const StoriesFailure(_loadError));
    } catch (e, st) {
      log('fetchStories failed', error: e, stackTrace: st);
      _emitIfOpen(const StoriesFailure(_loadError));
    }
  }
}
