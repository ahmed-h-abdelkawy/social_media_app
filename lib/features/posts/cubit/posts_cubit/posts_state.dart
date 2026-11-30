part of 'posts_cubit.dart';

sealed class PostsState extends Equatable {
  const PostsState();

  @override
  List<Object?> get props => [];
}

final class PostsInitial extends PostsState {
  const PostsInitial();
}

final class PostsLoading extends PostsState {
  const PostsLoading();
}

final class PostsLoaded extends PostsState {
  final List<PostModel> posts;

  /// بيزيد كل ما لايك يفشل، عشان الواجهة تعرض رسالة مرة واحدة لكل فشل.
  final int failedLikeCount;

  const PostsLoaded(this.posts, {this.failedLikeCount = 0});

  @override
  List<Object?> get props => [posts, failedLikeCount];
}

final class PostsFailure extends PostsState {
  final String message;

  const PostsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
