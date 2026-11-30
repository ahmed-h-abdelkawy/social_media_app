import 'package:equatable/equatable.dart';

class FollowChange extends Equatable {
  final String userId;
  final bool isFollowing;

  const FollowChange({required this.userId, required this.isFollowing});

  @override
  List<Object> get props => [userId, isFollowing];
}
