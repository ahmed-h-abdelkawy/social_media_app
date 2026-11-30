part of 'story_viewers_cubit.dart';

sealed class StoryViewersState extends Equatable {
  const StoryViewersState();

  @override
  List<Object?> get props => [];
}

final class StoryViewersLoading extends StoryViewersState {
  const StoryViewersLoading();
}

final class StoryViewersLoaded extends StoryViewersState {
  final List<StoryViewRecord> viewers;

  const StoryViewersLoaded(this.viewers);

  @override
  List<Object?> get props => [viewers];
}

final class StoryViewersFailure extends StoryViewersState {
  final String message;

  const StoryViewersFailure(this.message);

  @override
  List<Object?> get props => [message];
}
