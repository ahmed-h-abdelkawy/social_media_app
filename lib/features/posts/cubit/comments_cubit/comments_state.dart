part of 'comments_cubit.dart';

enum CommentsLoadStatus { loading, loaded, failure }

enum CommentSubmitStatus { idle, submitting, success, failure }

class CommentsState extends Equatable {
  final CommentsLoadStatus loadStatus;
  final CommentSubmitStatus submitStatus;
  final List<CommentModel> comments;
  final String? loadError;
  final String? submitError;

  const CommentsState({
    this.loadStatus = CommentsLoadStatus.loading,
    this.submitStatus = CommentSubmitStatus.idle,
    this.comments = const [],
    this.loadError,
    this.submitError,
  });

  bool get isSubmitting => submitStatus == CommentSubmitStatus.submitting;

  CommentsState copyWith({
    CommentsLoadStatus? loadStatus,
    CommentSubmitStatus? submitStatus,
    List<CommentModel>? comments,
    String? loadError,
    String? submitError,
    bool clearLoadError = false,
    bool clearSubmitError = false,
  }) {
    return CommentsState(
      loadStatus: loadStatus ?? this.loadStatus,
      submitStatus: submitStatus ?? this.submitStatus,
      comments: comments ?? this.comments,
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    submitStatus,
    comments,
    loadError,
    submitError,
  ];
}
