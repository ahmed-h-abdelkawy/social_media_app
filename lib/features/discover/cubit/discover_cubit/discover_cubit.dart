import 'dart:async';
import 'dart:developer';
import 'dart:math' show max;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/discover/models/discover_user.dart';
import 'package:social_media_app/features/discover/services/discover_services.dart';
import 'package:social_media_app/features/follow/models/follow_change.dart';
import 'package:social_media_app/features/follow/services/follow_services.dart';

part 'discover_state.dart';

class DiscoverCubit extends Cubit<DiscoverState> {
  final DiscoverServices _discoverServices;
  final FollowServices _followServices;
  late final StreamSubscription<FollowChange> _followSub;

  DiscoverCubit({DiscoverServices? discoverServices, FollowServices? followServices})
    : _discoverServices = discoverServices ?? DiscoverServices(),
      _followServices = followServices ?? FollowServices(),
      super(const DiscoverInitial()) {
    _followSub = _followServices.changes.listen(_onFollowChanged);
  }

  static const _loadError = 'Could not load people. Please try again.';

  bool _isLoading = false;
  int _failedFollowCount = 0;

  /// اللي طلب المتابعة بتاعهم لسه شغال، عشان الضغط المتكرر ميبعتش طلبات متداخلة.
  final Set<String> _pendingFollows = {};

  void _emitIfOpen(DiscoverState state) {
    if (!isClosed) emit(state);
  }

  Future<void> load({bool silent = false}) async {
    if (_isLoading) return;
    _isLoading = true;

    final keepCurrent = silent && state is DiscoverLoaded;
    if (!keepCurrent) emit(const DiscoverLoading());

    try {
      final users = await _discoverServices.fetchPeople();
      _emitIfOpen(DiscoverLoaded(users, failedFollowCount: _failedFollowCount));
    } on DatabaseException {
      if (!keepCurrent) _emitIfOpen(const DiscoverFailure(_loadError));
    } catch (e, st) {
      log('fetchPeople failed', error: e, stackTrace: st);
      if (!keepCurrent) _emitIfOpen(const DiscoverFailure(_loadError));
    } finally {
      _isLoading = false;
    }
  }

  Future<void> refresh() => load(silent: true);

  /// Optimistic update: الزرار بيتغير فورًا، ولو الطلب فشل بنرجّعه.
  Future<void> toggleFollow(String userId) async {
    final current = state;
    if (current is! DiscoverLoaded) return;
    if (!_pendingFollows.add(userId)) return;

    final user = current.users.where((u) => u.id == userId).firstOrNull;
    if (user == null) {
      _pendingFollows.remove(userId);
      return;
    }

    final shouldFollow = !user.isFollowedByMe;
    _emitIfOpen(_withFollow(current, userId, shouldFollow));

    try {
      await _followServices.setFollow(userId: userId, follow: shouldFollow);
    } on DatabaseException {
      _rollbackFollow(userId, attemptedFollow: shouldFollow);
    } catch (e, st) {
      log('toggleFollow failed', error: e, stackTrace: st);
      _rollbackFollow(userId, attemptedFollow: shouldFollow);
    } finally {
      _pendingFollows.remove(userId);
    }
  }

  void _rollbackFollow(String userId, {required bool attemptedFollow}) {
    final latest = state;
    if (latest is! DiscoverLoaded) return;

    _failedFollowCount++;
    _emitIfOpen(_withFollow(latest, userId, !attemptedFollow));
  }

  void _onFollowChanged(FollowChange change) {
    final current = state;
    if (current is! DiscoverLoaded) return;
    _emitIfOpen(_withFollow(current, change.userId, change.isFollowing));
  }

  /// بتعدّل يوزر واحد بس، ولو حالته هي هي مبتغيّرش حاجة.
  DiscoverLoaded _withFollow(DiscoverLoaded base, String userId, bool following) {
    return DiscoverLoaded([
      for (final user in base.users)
        if (user.id == userId && user.isFollowedByMe != following)
          user.copyWith(
            isFollowedByMe: following,
            followersCount: max(0, user.followersCount + (following ? 1 : -1)),
          )
        else
          user,
    ], failedFollowCount: _failedFollowCount);
  }

  @override
  Future<void> close() async {
    await _followSub.cancel();
    return super.close();
  }
}
