import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/models/post_model.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/home/services/home_services.dart';

part 'posts_state.dart';

class PostsCubit extends Cubit<PostsState> {
  final HomeServices _homeServices;

  PostsCubit({HomeServices? homeServices})
    : _homeServices = homeServices ?? HomeServices(),
      super(const PostsInitial());

  static const _loadError = 'Could not load posts. Please try again.';

  bool _isFetching = false;

  void _emitIfOpen(PostsState state) {
    if (!isClosed) emit(state);
  }

  /// [silent] = true: لو في بوستات معروضة، بنحدّثها من غير spinner
  /// ومن غير ما نمسحها لو الطلب فشل.
  Future<void> fetchPosts({bool silent = false}) async {
    if (_isFetching) return;
    _isFetching = true;

    final keepCurrent = silent && state is PostsLoaded;
    if (!keepCurrent) emit(const PostsLoading());

    try {
      final posts = await _homeServices.fetchPosts();
      _emitIfOpen(PostsLoaded(posts));
    } on DatabaseException {
      if (!keepCurrent) _emitIfOpen(const PostsFailure(_loadError));
    } catch (e, st) {
      log('fetchPosts failed', error: e, stackTrace: st);
      if (!keepCurrent) _emitIfOpen(const PostsFailure(_loadError));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> refresh() => fetchPosts(silent: true);
}
