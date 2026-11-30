import 'dart:async';

import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/follow/models/follow_change.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FollowServices {
  final DatabaseServices _database;
  final String? Function() _currentUserId;

  FollowServices({DatabaseServices? database, String? Function()? currentUserId})
    : _database = database ?? SupabaseDatabaseServices(),
      _currentUserId =
          currentUserId ?? (() => Supabase.instance.client.auth.currentUser?.id);

  static final StreamController<FollowChange> _changes =
      StreamController<FollowChange>.broadcast();

  Stream<FollowChange> get changes => _changes.stream;

  Future<Set<String>> fetchFollowedIds(List<String> candidateIds) async {
    final me = _currentUserId();
    if (me == null || candidateIds.isEmpty) return const {};

    final ids = await _database.fetchRows<String>(
      table: SupabaseTables.follows,
      fromMap: (row) => row[FollowColumns.followingId] as String,
      columns: FollowColumns.followingId,
      query: (q) => q
          .eq(FollowColumns.followerId, me)
          .inFilter(FollowColumns.followingId, candidateIds),
    );
    return ids.toSet();
  }

  Future<void> setFollow({required String userId, required bool follow}) async {
    if (follow) {
      try {
        await _database.insertRow(
          table: SupabaseTables.follows,
          values: {FollowColumns.followingId: userId},
        );
      } on DatabaseException catch (e) {
        // 23505 = unique_violation: أنا بتابعه بالفعل.
        if (e.code != '23505') rethrow;
      }
    } else {
      final me = _currentUserId();
      if (me == null) return;

      await _database.deleteRow(
        table: SupabaseTables.follows,
        filter: (q) =>
            q.eq(FollowColumns.followerId, me).eq(FollowColumns.followingId, userId),
      );
    }

    _changes.add(FollowChange(userId: userId, isFollowing: follow));
  }
}
