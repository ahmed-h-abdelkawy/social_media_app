import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/home/models/comment_model.dart';
import 'package:social_media_app/features/home/models/comment_request_body.dart';
import 'package:social_media_app/features/home/services/comments_services.dart';

part 'comments_state.dart';

class CommentsCubit extends Cubit<CommentsState> {
  final String postId;
  final CommentsServices _commentsServices;

  CommentsCubit({required this.postId, CommentsServices? commentsServices})
    : _commentsServices = commentsServices ?? CommentsServices(),
      super(const CommentsState());

  /// نفس الحد الموجود في check constraint في الداتابيز.
  static const int maxTextLength = 1000;

  static const _loadError = 'Could not load comments. Please try again.';
  static const _submitError = 'Could not post your comment. Please try again.';

  bool _isLoading = false;

  void _emitIfOpen(CommentsState state) {
    if (!isClosed) emit(state);
  }

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;
    _isLoading = true;

    final keepCurrent = silent && state.loadStatus == CommentsLoadStatus.loaded;
    if (!keepCurrent) {
      emit(
        state.copyWith(loadStatus: CommentsLoadStatus.loading, clearLoadError: true),
      );
    }

    try {
      final comments = await _commentsServices.fetchComments(postId);
      _emitIfOpen(
        state.copyWith(loadStatus: CommentsLoadStatus.loaded, comments: comments),
      );
    } on DatabaseException {
      if (!keepCurrent) {
        _emitIfOpen(
          state.copyWith(
            loadStatus: CommentsLoadStatus.failure,
            loadError: _loadError,
          ),
        );
      }
    } catch (e, st) {
      log('fetchComments failed', error: e, stackTrace: st);
      if (!keepCurrent) {
        _emitIfOpen(
          state.copyWith(
            loadStatus: CommentsLoadStatus.failure,
            loadError: _loadError,
          ),
        );
      }
    } finally {
      _isLoading = false;
    }
  }

  Future<void> submit(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || text.length > maxTextLength) return;
    if (state.isSubmitting) return;

    emit(
      state.copyWith(
        submitStatus: CommentSubmitStatus.submitting,
        clearSubmitError: true,
      ),
    );

    try {
      await _commentsServices.addComment(
        CommentRequestBody(postId: postId, text: text),
      );
    } on DatabaseException {
      _emitIfOpen(
        state.copyWith(
          submitStatus: CommentSubmitStatus.failure,
          submitError: _submitError,
        ),
      );
      return;
    } catch (e, st) {
      log('addComment failed', error: e, stackTrace: st);
      _emitIfOpen(
        state.copyWith(
          submitStatus: CommentSubmitStatus.failure,
          submitError: _submitError,
        ),
      );
      return;
    }

    _emitIfOpen(state.copyWith(submitStatus: CommentSubmitStatus.success));
    await load(silent: true);
  }
}
