part of 'post_likers_cubit.dart';

sealed class PostLikersState extends Equatable {
  const PostLikersState();

  @override
  List<Object?> get props => [];
}

final class PostLikersLoading extends PostLikersState {
  const PostLikersLoading();
}

final class PostLikersLoaded extends PostLikersState {
  final List<PostLikerModel> likers;

  const PostLikersLoaded(this.likers);

  @override
  List<Object?> get props => [likers];
}

final class PostLikersFailure extends PostLikersState {
  final String message;

  const PostLikersFailure(this.message);

  @override
  List<Object?> get props => [message];
}
