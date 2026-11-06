import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/models/post_liker_model.dart';
import 'package:social_media_app/core/models/post_model.dart';
import 'package:social_media_app/core/services/storage_services.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/home/models/post_request_body.dart';
import 'package:social_media_app/features/home/models/story_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeServices {
  final DatabaseServices _database;
  final StorageServices _storage;
  final String? Function() _currentUserId;

  HomeServices({
    DatabaseServices? database,
    StorageServices? storage,
    String? Function()? currentUserId,
  }) : _database = database ?? SupabaseDatabaseServices(),
       _storage = storage ?? SupabaseStorageServices(),
       _currentUserId =
           currentUserId ?? (() => Supabase.instance.client.auth.currentUser?.id);

  // ---------------- Stories ----------------

  Future<List<StoryModel>> fetchStories({int limit = 20}) {
    return _database.fetchRows<StoryModel>(
      table: SupabaseTables.stories,
      fromMap: StoryModel.fromMap,
      columns:
          '${StoryColumns.id}, ${StoryColumns.imageUrl}, '
          '${StoryColumns.authorId}, ${StoryColumns.createdAt}, '
          '${StoryColumns.author}(${ProfileColumns.name})',
      query: (q) => q.order(StoryColumns.createdAt, ascending: false).limit(limit),
    );
  }

  // ---------------- Posts ----------------

  Future<List<PostModel>> fetchPosts({int limit = 20}) async {
    final posts = await _database.fetchRows<PostModel>(
      table: SupabaseTables.posts,
      fromMap: PostModel.fromMap,
      columns:
          '${PostColumns.id}, ${PostColumns.createdAt}, '
          '${PostColumns.authorId}, ${PostColumns.text}, '
          '${PostColumns.imageUrl}, '
          '${PostColumns.authorRelation}(${ProfileColumns.name}, ${ProfileColumns.imageUrl}), '
          '${PostColumns.likes}(count), '
          '${PostColumns.comments}(count)',
      query: (q) => q.order(PostColumns.createdAt, ascending: false).limit(limit),
    );

    final userId = _currentUserId();
    if (userId == null || posts.isEmpty) return posts;

    final likedIds = await _fetchLikedPostIds(
      userId: userId,
      postIds: [for (final post in posts) post.id],
    );

    return [
      for (final post in posts)
        likedIds.contains(post.id) ? post.copyWith(isLikedByMe: true) : post,
    ];
  }

  Future<Set<String>> _fetchLikedPostIds({
    required String userId,
    required List<String> postIds,
  }) async {
    final ids = await _database.fetchRows<String>(
      table: SupabaseTables.postLikes,
      fromMap: (row) => row[LikeColumns.postId] as String,
      columns: LikeColumns.postId,
      query: (q) =>
          q.eq(LikeColumns.userId, userId).inFilter(LikeColumns.postId, postIds),
    );
    return ids.toSet();
  }

  Future<void> setLike({required String postId, required bool liked}) async {
    if (liked) {
      try {
        await _database.insertRow(
          table: SupabaseTables.postLikes,
          values: {LikeColumns.postId: postId},
        );
      } on DatabaseException catch (e) {
        // 23505 = unique_violation: اليوزر عامل لايك بالفعل.
        if (e.code != '23505') rethrow;
      }
      return;
    }

    final userId = _currentUserId();
    if (userId == null) return;

    await _database.deleteRow(
      table: SupabaseTables.postLikes,
      filter: (q) => q.eq(LikeColumns.postId, postId).eq(LikeColumns.userId, userId),
    );
  }

  Future<List<PostLikerModel>> fetchPostLikers(String postId, {int limit = 50}) {
    return _database.fetchRows<PostLikerModel>(
      table: SupabaseTables.postLikes,
      fromMap: PostLikerModel.fromMap,
      columns:
          '${LikeColumns.createdAt}, '
          '${LikeColumns.userRelation}(${ProfileColumns.id}, ${ProfileColumns.name}, ${ProfileColumns.imageUrl})',
      query: (q) => q
          .eq(LikeColumns.postId, postId)
          .order(LikeColumns.createdAt, ascending: false)
          .limit(limit),
    );
  }

  Future<void> createPost({required String text, XFile? image, XFile? file}) async {
    final uploadedPaths = <String>[];

    try {
      String? imageUrl;
      String? fileUrl;

      if (image != null) {
        final uploaded = await _storage.upload(
          bucket: StorageBuckets.postMedia,
          file: image,
        );
        uploadedPaths.add(uploaded.path);
        imageUrl = uploaded.url;
      }

      if (file != null) {
        final uploaded = await _storage.upload(
          bucket: StorageBuckets.postMedia,
          file: file,
        );
        uploadedPaths.add(uploaded.path);
        fileUrl = uploaded.url;
      }

      await _database.insertRow(
        table: SupabaseTables.posts,
        values: PostRequestBody(
          text: text,
          imageUrl: imageUrl,
          fileUrl: fileUrl,
        ).toMap(),
      );
    } catch (_) {
      if (uploadedPaths.isNotEmpty) {
        await _storage.removeQuietly(
          bucket: StorageBuckets.postMedia,
          paths: uploadedPaths,
        );
      }
      rethrow;
    }
  }
}
