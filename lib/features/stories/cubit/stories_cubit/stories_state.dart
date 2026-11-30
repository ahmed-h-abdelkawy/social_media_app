part of 'stories_cubit.dart';

sealed class StoriesState extends Equatable {
  const StoriesState();

  @override
  List<Object?> get props => [];
}

final class StoriesInitial extends StoriesState {
  const StoriesInitial();
}

final class StoriesLoading extends StoriesState {
  const StoriesLoading();
}

final class StoriesLoaded extends StoriesState {
  final List<StoryGroup> groups;

  const StoriesLoaded(this.groups);

  @override
  List<Object?> get props => [groups];
}

final class StoriesFailure extends StoriesState {
  final String message;

  const StoriesFailure(this.message);

  @override
  List<Object?> get props => [message];
}
