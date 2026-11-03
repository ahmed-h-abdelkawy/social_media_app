import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/models/post_liker_model.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/home/services/home_services.dart';

part 'post_likers_state.dart';

class PostLikersCubit extends Cubit<PostLikersState> {
  final String postId;
  final HomeServices _homeServices;

  PostLikersCubit({required this.postId, HomeServices? homeServices})
    : _homeServices = homeServices ?? HomeServices(),
      super(const PostLikersLoading());

  static const _loadError = 'Could not load the list. Please try again.';

  void _emitIfOpen(PostLikersState state) {
    if (!isClosed) emit(state);
  }

  Future<void> load() async {
    _emitIfOpen(const PostLikersLoading());
    try {
      final likers = await _homeServices.fetchPostLikers(postId);
      _emitIfOpen(PostLikersLoaded(likers));
    } on DatabaseException {
      _emitIfOpen(const PostLikersFailure(_loadError));
    } catch (e, st) {
      log('fetchPostLikers failed', error: e, stackTrace: st);
      _emitIfOpen(const PostLikersFailure(_loadError));
    }
  }
}
