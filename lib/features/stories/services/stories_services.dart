import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/services/storage_services.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/stories/models/story_group.dart';
import 'package:social_media_app/features/stories/models/story_model.dart';
import 'package:social_media_app/features/stories/models/story_view_record.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoriesServices {
  final DatabaseServices _database;
  final StorageServices _storage;
  final String? Function() _currentUserId;

  StoriesServices({
    DatabaseServices? database,
    StorageServices? storage,
    String? Function()? currentUserId,
  }) : _database = database ?? SupabaseDatabaseServices(),
       _storage = storage ?? SupabaseStorageServices(),
       _currentUserId =
           currentUserId ?? (() => Supabase.instance.client.auth.currentUser?.id);

  static const int _feedLimit = 100;

  static const String _storyColumns =
      '${StoryColumns.id}, ${StoryColumns.imageUrl}, ${StoryColumns.authorId}, '
      '${StoryColumns.createdAt}, ${StoryColumns.expiresAt}, '
      '${StoryColumns.authorRelation}(${ProfileColumns.name}, ${ProfileColumns.imageUrl}), '
      '${StoryColumns.views}(count)';

  Future<List<StoryGroup>> fetchStoryGroups() async {
    final me = _currentUserId();
    final stories = await _database.fetchRows<StoryModel>(
      table: SupabaseTables.stories,
      fromMap: StoryModel.fromMap,
      columns: _storyColumns,
      query: (q) => q
          .gt(StoryColumns.expiresAt, DateTime.now().toUtc().toIso8601String())
          .order(StoryColumns.createdAt, ascending: false)
          .limit(_feedLimit),
    );
    if (stories.isEmpty) return const [];

    final viewedIds = me == null ? const <String>{} : await _fetchViewedIds(me);

    return StoryGroup.fromStories([
      for (final story in stories)
        viewedIds.contains(story.id) ? story.copyWith(isViewedByMe: true) : story,
    ], myId: me);
  }

  Future<Set<String>> _fetchViewedIds(String me) async {
    final ids = await _database.fetchRows<String>(
      table: SupabaseTables.storyViews,
      fromMap: (row) => row[StoryViewColumns.storyId] as String,
      columns: StoryViewColumns.storyId,
      query: (q) => q.eq(StoryViewColumns.viewerId, me).limit(500),
    );
    return ids.toSet();
  }

  Future<void> createStory(XFile image) async {
    final uploaded = await _storage.upload(
      bucket: StorageBuckets.stories,
      file: image,
    );

    try {
      await _database.insertRow(
        table: SupabaseTables.stories,
        values: {StoryColumns.imageUrl: uploaded.url},
      );
    } catch (_) {
      await _storage.removeQuietly(
        bucket: StorageBuckets.stories,
        paths: [uploaded.path],
      );
      rethrow;
    }
  }

  Future<void> markViewed(String storyId) async {
    try {
      await _database.insertRow(
        table: SupabaseTables.storyViews,
        values: {StoryViewColumns.storyId: storyId},
      );
    } on DatabaseException catch (e) {
      // 23505 = unique_violation: اتسجلت قبل كده.
      if (e.code != '23505') rethrow;
    }
  }

  Future<List<StoryViewRecord>> fetchViewers(String storyId, {int limit = 100}) {
    return _database.fetchRows<StoryViewRecord>(
      table: SupabaseTables.storyViews,
      fromMap: StoryViewRecord.fromMap,
      columns:
          '${StoryViewColumns.viewedAt}, '
          '${StoryViewColumns.viewerRelation}(${ProfileColumns.id}, ${ProfileColumns.name}, ${ProfileColumns.imageUrl})',
      query: (q) => q
          .eq(StoryViewColumns.storyId, storyId)
          .order(StoryViewColumns.viewedAt, ascending: false)
          .limit(limit),
    );
  }
}
