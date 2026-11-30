import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/stories/models/story_view_record.dart';
import 'package:social_media_app/features/stories/services/stories_services.dart';

part 'story_viewers_state.dart';

class StoryViewersCubit extends Cubit<StoryViewersState> {
  final String storyId;
  final StoriesServices _storiesServices;

  StoryViewersCubit({required this.storyId, StoriesServices? storiesServices})
    : _storiesServices = storiesServices ?? StoriesServices(),
      super(const StoryViewersLoading());

  static const _loadError = 'Could not load the list. Please try again.';

  void _emitIfOpen(StoryViewersState state) {
    if (!isClosed) emit(state);
  }

  Future<void> load() async {
    emit(const StoryViewersLoading());
    try {
      final viewers = await _storiesServices.fetchViewers(storyId);
      _emitIfOpen(StoryViewersLoaded(viewers));
    } on DatabaseException {
      _emitIfOpen(const StoryViewersFailure(_loadError));
    } catch (e, st) {
      log('fetchViewers failed', error: e, stackTrace: st);
      _emitIfOpen(const StoryViewersFailure(_loadError));
    }
  }
}
