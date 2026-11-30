part of 'profile_cubit.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(
    this.profile, {
    this.signOutFailures = 0,
    this.followFailures = 0,
  });

  final ProfileModel profile;

  /// بيزيدوا كل ما العملية تفشل، عشان الواجهة تعرض رسالة مرة واحدة لكل فشل.
  final int signOutFailures;
  final int followFailures;

  ProfileLoaded copyWith({
    ProfileModel? profile,
    int? signOutFailures,
    int? followFailures,
  }) {
    return ProfileLoaded(
      profile ?? this.profile,
      signOutFailures: signOutFailures ?? this.signOutFailures,
      followFailures: followFailures ?? this.followFailures,
    );
  }

  @override
  List<Object?> get props => [profile, signOutFailures, followFailures];
}

final class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
