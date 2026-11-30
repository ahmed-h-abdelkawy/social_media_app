import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/posts/models/post_liker_model.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/posts/services/posts_services.dart';

part 'post_likers_state.dart';

class PostLikersCubit extends Cubit<PostLikersState> {
  final String postId;
  final int limit;
  final PostsServices _postsServices;

  PostLikersCubit({
    required this.postId,
    this.limit = 50,
    PostsServices? postsServices,
  }) : _postsServices = postsServices ?? PostsServices(),
       super(const PostLikersLoading());

  static const _loadError = 'Could not load the list. Please try again.';

  void _emitIfOpen(PostLikersState state) {
    if (!isClosed) emit(state);
  }

  Future<void> load() async {
    emit(const PostLikersLoading());
    try {
      final likers = await _postsServices.fetchPostLikers(postId, limit: limit);
      _emitIfOpen(PostLikersLoaded(likers));
    } on DatabaseException {
      _emitIfOpen(const PostLikersFailure(_loadError));
    } catch (e, st) {
      log('fetchPostLikers failed', error: e, stackTrace: st);
      _emitIfOpen(const PostLikersFailure(_loadError));
    }
  }
}
