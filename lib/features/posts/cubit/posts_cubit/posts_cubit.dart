import 'dart:developer';
import 'dart:math' show max;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/models/post_model.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/posts/services/posts_services.dart';

part 'posts_state.dart';

class PostsCubit extends Cubit<PostsState> {
  final String? authorId;
  final PostsServices _postsServices;

  PostsCubit({this.authorId, PostsServices? postsServices})
    : _postsServices = postsServices ?? PostsServices(),
      super(const PostsInitial());

  static const _loadError = 'Could not load posts. Please try again.';

  /// قفل الامان طول ما فى طلب شغال هيفضل مقفول لحد منخلص
  bool _isFetching = false;

  /// البوستات اللي طلب اللايك بتاعها لسه شغال، عشان الضغط المتكرر ميبعتش طلبات متداخلة.
  final Set<String> _pendingLikes = {};

  void _emitIfOpen(PostsState state) {
    if (!isClosed) emit(state);
  }

  Future<void> fetchPosts({bool silent = false}) async {
    if (_isFetching) return;
    _isFetching = true;

    final keepCurrent = silent && state is PostsLoaded;
    if (!keepCurrent) emit(const PostsLoading());

    try {
      final posts = await _postsServices.fetchPosts(authorId: authorId);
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

  // ---------------- Likes ----------------

  /// Optimistic update: الواجهة بتتغير فورًا، ولو الطلب فشل بنرجّعها.
  Future<void> toggleLike(String postId) async {
    final current = state;
    if (current is! PostsLoaded) return;
    if (!_pendingLikes.add(postId)) return;

    final post = current.posts.where((p) => p.id == postId).firstOrNull;
    if (post == null) {
      _pendingLikes.remove(postId);
      return;
    }

    final shouldLike = !post.isLikedByMe;
    _emitIfOpen(_withLike(current, postId, shouldLike));

    try {
      await _postsServices.setLike(postId: postId, liked: shouldLike);
    } on DatabaseException {
      _rollbackLike(postId, attemptedLike: shouldLike);
    } catch (e, st) {
      log('toggleLike failed', error: e, stackTrace: st);
      _rollbackLike(postId, attemptedLike: shouldLike);
    } finally {
      _pendingLikes.remove(postId);
    }
  }

  void _rollbackLike(String postId, {required bool attemptedLike}) {
    final latest = state;
    if (latest is! PostsLoaded) return;
    _emitIfOpen(_withLike(latest, postId, !attemptedLike, failed: true));
  }

  /// بتعدّل بوست واحد بس، ولو حالته هي هي مبتغيّرش حاجة.
  PostsLoaded _withLike(
    PostsLoaded base,
    String postId,
    bool liked, {
    bool failed = false,
  }) {
    final posts = [
      for (final post in base.posts)
        if (post.id == postId && post.isLikedByMe != liked)
          post.copyWith(
            isLikedByMe: liked,
            likesCount: max(0, post.likesCount + (liked ? 1 : -1)),
          )
        else
          post,
    ];

    return PostsLoaded(
      posts,
      failedLikeCount: base.failedLikeCount + (failed ? 1 : 0),
    );
  }

  // ---------------- Comments ----------------

  /// بتتنادى بعد ما الكومنت يتحفظ فعلًا: بتزوّد العدّاد محليًا من غير طلب.
  void commentAdded(String postId) {
    final current = state;
    if (current is! PostsLoaded) return;

    _emitIfOpen(
      PostsLoaded([
        for (final post in current.posts)
          if (post.id == postId)
            post.copyWith(commentsCount: post.commentsCount + 1)
          else
            post,
      ], failedLikeCount: current.failedLikeCount),
    );
  }
}
