import 'dart:async';
import 'dart:developer';
import 'dart:math' show max;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:social_media_app/features/auth/services/auth_service.dart';
import 'package:social_media_app/features/follow/models/follow_change.dart';
import 'package:social_media_app/features/follow/services/follow_services.dart';
import 'package:social_media_app/features/profile/models/profile_model.dart';
import 'package:social_media_app/features/profile/services/profile_services.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  /// [userId] = null: بروفايلي أنا. غير كده: بروفايل يوزر تاني.
  ProfileCubit({
    this.userId,
    ProfileServices? profileServices,
    AuthService? authService,
    FollowServices? followServices,
  }) : _profileServices = profileServices ?? ProfileServices(),
       _authService = authService ?? AuthService(),
       _followServices = followServices ?? FollowServices(),
       super(const ProfileInitial()) {
    _followSub = _followServices.changes.listen(_onFollowChanged);
  }

  final String? userId;
  final ProfileServices _profileServices;
  final AuthService _authService;
  final FollowServices _followServices;
  late final StreamSubscription<FollowChange> _followSub;

  static const _loadError = 'Could not load this profile. Please try again.';
  static const _notFound = 'We could not find this profile.';

  bool _isLoading = false;
  bool _isFollowPending = false;

  void _emitIfOpen(ProfileState state) {
    if (!isClosed) emit(state);
  }

  /// [silent] = true: لو البروفايل معروض، بنحدّثه من غير spinner
  /// ومن غير ما نمسحه لو الطلب فشل.
  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;
    _isLoading = true;

    final keepCurrent = silent && state is ProfileLoaded;
    if (!keepCurrent) emit(const ProfileLoading());

    try {
      final profile = await _profileServices.fetchProfile(userId: userId);

      if (profile == null) {
        if (!keepCurrent) _emitIfOpen(const ProfileFailure(_notFound));
      } else {
        final current = state;
        _emitIfOpen(
          current is ProfileLoaded
              ? current.copyWith(profile: profile)
              : ProfileLoaded(profile),
        );
      }
    } on DatabaseException {
      if (!keepCurrent) _emitIfOpen(const ProfileFailure(_loadError));
    } catch (e, st) {
      log('load profile failed', error: e, stackTrace: st);
      if (!keepCurrent) _emitIfOpen(const ProfileFailure(_loadError));
    } finally {
      _isLoading = false;
    }
  }

  Future<void> refresh() => load(silent: true);

  /// بتتنادى بعد ما صفحة التعديل ترجّع اليوزر الجديد: بتحدّث الصفحة من غير طلب.
  void applyUpdatedUser(UserData user) {
    final current = state;
    if (current is! ProfileLoaded) return;

    _emitIfOpen(current.copyWith(profile: current.profile.copyWith(user: user)));
  }

  // ---------------- Follow ----------------

  /// Optimistic update: الزرار والعدّاد بيتغيروا فورًا، ولو الطلب فشل بنرجّعهم.
  Future<void> toggleFollow() async {
    final current = state;
    if (current is! ProfileLoaded) return;

    final profile = current.profile;
    if (profile.isMe || _isFollowPending) return;
    _isFollowPending = true;

    final shouldFollow = !profile.isFollowedByMe;
    _emitIfOpen(current.copyWith(profile: _withFollow(profile, shouldFollow)));

    try {
      await _followServices.setFollow(userId: profile.user.id, follow: shouldFollow);
    } on DatabaseException {
      _rollbackFollow(attemptedFollow: shouldFollow);
    } catch (e, st) {
      log('toggleFollow failed', error: e, stackTrace: st);
      _rollbackFollow(attemptedFollow: shouldFollow);
    } finally {
      _isFollowPending = false;
    }
  }

  void _rollbackFollow({required bool attemptedFollow}) {
    final latest = state;
    if (latest is! ProfileLoaded) return;

    _emitIfOpen(
      latest.copyWith(
        profile: _withFollow(latest.profile, !attemptedFollow),
        followFailures: latest.followFailures + 1,
      ),
    );
  }

  /// متابعة اتعملت من شاشة تانية.
  /// - بروفايلي أنا: عدّاد "Following" اتغيّر، فنحدّث بهدوء.
  /// - بروفايل يوزر: لو هو اللي اتتابع، نظبط الزرار (ولو الحالة هي هي مبتتغيّرش حاجة).
  void _onFollowChanged(FollowChange change) {
    final current = state;
    if (current is! ProfileLoaded) return;

    if (current.profile.isMe) {
      refresh();
      return;
    }

    if (change.userId != current.profile.user.id) return;
    _emitIfOpen(
      current.copyWith(profile: _withFollow(current.profile, change.isFollowing)),
    );
  }

  ProfileModel _withFollow(ProfileModel profile, bool following) {
    if (profile.isFollowedByMe == following) return profile;

    return profile.copyWith(
      isFollowedByMe: following,
      followersCount: max(0, profile.followersCount + (following ? 1 : -1)),
    );
  }

  // ---------------- Sign out ----------------

  /// لو نجح، الـ router guard بيرجّعك لشاشة الدخول لوحده (onAuthStateChange).
  Future<void> signOut() async {
    final current = state;
    if (current is! ProfileLoaded) return;

    try {
      await _authService.signOut();
    } catch (e, st) {
      log('signOut failed', error: e, stackTrace: st);
      _emitIfOpen(current.copyWith(signOutFailures: current.signOutFailures + 1));
    }
  }

  @override
  Future<void> close() async {
    await _followSub.cancel();
    return super.close();
  }
}
