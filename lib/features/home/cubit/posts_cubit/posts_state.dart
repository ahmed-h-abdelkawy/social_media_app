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

  const PostsLoaded(this.posts);

  @override
  List<Object?> get props => [posts];
}

final class PostsFailure extends PostsState {
  final String message;

  const PostsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
