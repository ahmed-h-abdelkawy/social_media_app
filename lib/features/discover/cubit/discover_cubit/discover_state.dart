part of 'discover_cubit.dart';

sealed class DiscoverState extends Equatable {
  const DiscoverState();

  @override
  List<Object?> get props => [];
}

final class DiscoverInitial extends DiscoverState {
  const DiscoverInitial();
}

final class DiscoverLoading extends DiscoverState {
  const DiscoverLoading();
}

final class DiscoverLoaded extends DiscoverState {
  final List<DiscoverUser> users;
  final int failedFollowCount;

  const DiscoverLoaded(this.users, {this.failedFollowCount = 0});

  @override
  List<Object?> get props => [users, failedFollowCount];
}

final class DiscoverFailure extends DiscoverState {
  final String message;

  const DiscoverFailure(this.message);

  @override
  List<Object?> get props => [message];
}
