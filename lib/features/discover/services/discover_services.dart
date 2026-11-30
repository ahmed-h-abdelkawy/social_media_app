import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/discover/models/discover_user.dart';
import 'package:social_media_app/features/follow/services/follow_services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DiscoverServices {
  final DatabaseServices _database;
  final FollowServices _followServices;
  final String? Function() _currentUserId;

  DiscoverServices({
    DatabaseServices? database,
    FollowServices? followServices,
    String? Function()? currentUserId,
  }) : _database = database ?? SupabaseDatabaseServices(),
       _followServices = followServices ?? FollowServices(),
       _currentUserId =
           currentUserId ?? (() => Supabase.instance.client.auth.currentUser?.id);

  static const String _columns =
      '${ProfileColumns.id}, ${ProfileColumns.name}, '
      '${ProfileColumns.title}, ${ProfileColumns.imageUrl}, '
      '${ProfileColumns.followersRelation}(count)';

  Future<List<DiscoverUser>> fetchPeople({int limit = 30}) async {
    final me = _currentUserId();

    final people = await _database.fetchRows<DiscoverUser>(
      table: SupabaseTables.profiles,
      fromMap: DiscoverUser.fromMap,
      columns: _columns,
      query: (q) {
        final filtered = me == null ? q : q.neq(ProfileColumns.id, me);
        return filtered
            .order(ProfileColumns.createdAt, ascending: false)
            .limit(limit);
      },
    );

    if (me == null || people.isEmpty) return people;

    final followedIds = await _followServices.fetchFollowedIds([
      for (final person in people) person.id,
    ]);

    return [
      for (final person in people)
        followedIds.contains(person.id)
            ? person.copyWith(isFollowedByMe: true)
            : person,
    ];
  }
}
