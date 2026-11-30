import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/stories/models/story_group.dart';
import 'package:social_media_app/features/stories/services/stories_services.dart';

part 'stories_state.dart';

class StoriesCubit extends Cubit<StoriesState> {
  final StoriesServices _storiesServices;

  StoriesCubit({StoriesServices? storiesServices})
    : _storiesServices = storiesServices ?? StoriesServices(),
      super(const StoriesInitial());

  static const _loadError = 'Could not load stories. Please try again.';

  bool _isLoading = false;

  void _emitIfOpen(StoriesState state) {
    if (!isClosed) emit(state);
  }

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;
    _isLoading = true;

    final keepCurrent = silent && state is StoriesLoaded;
    if (!keepCurrent) emit(const StoriesLoading());

    try {
      final groups = await _storiesServices.fetchStoryGroups();
      _emitIfOpen(StoriesLoaded(groups));
    } on DatabaseException {
      if (!keepCurrent) _emitIfOpen(const StoriesFailure(_loadError));
    } catch (e, st) {
      log('fetchStoryGroups failed', error: e, stackTrace: st);
      if (!keepCurrent) _emitIfOpen(const StoriesFailure(_loadError));
    } finally {
      _isLoading = false;
    }
  }

  Future<void> refresh() => load(silent: true);

  Future<void> markViewed(String storyId) async {
    final current = state;
    if (current is! StoriesLoaded) return;

    final group = current.groups
        .where((g) => g.stories.any((s) => s.id == storyId))
        .firstOrNull;
    if (group == null || group.isMine) return;

    final story = group.stories.firstWhere((s) => s.id == storyId);
    if (story.isViewedByMe) return;

    _emitIfOpen(
      StoriesLoaded([for (final g in current.groups) g.withStoryViewed(storyId)]),
    );

    try {
      await _storiesServices.markViewed(storyId);
    } catch (e, st) {
      log('markViewed failed', error: e, stackTrace: st);
    }
  }
}
