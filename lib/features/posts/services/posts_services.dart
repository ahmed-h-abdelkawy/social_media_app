import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/models/post_model.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/posts/models/post_liker_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PostsServices {
  final DatabaseServices _database;
  final String? Function() _currentUserId;

  PostsServices({DatabaseServices? database, String? Function()? currentUserId})
    : _database = database ?? SupabaseDatabaseServices(),
      _currentUserId =
          currentUserId ?? (() => Supabase.instance.client.auth.currentUser?.id);

  Future<List<PostModel>> fetchPosts({String? authorId, int limit = 20}) async {
    final posts = await _database.fetchRows<PostModel>(
      table: SupabaseTables.posts,
      fromMap: PostModel.fromMap,
      columns:
          '${PostColumns.id}, ${PostColumns.createdAt}, '
          '${PostColumns.authorId}, ${PostColumns.text}, '
          '${PostColumns.imageUrl}, '
          '${PostColumns.imageWidth}, ${PostColumns.imageHeight}, '
          '${PostColumns.authorRelation}(${ProfileColumns.name}, ${ProfileColumns.imageUrl}), '
          '${PostColumns.likes}(count), '
          '${PostColumns.comments}(count)',
      query: (q) {
        final filtered = authorId == null ? q : q.eq(PostColumns.authorId, authorId);
        return filtered.order(PostColumns.createdAt, ascending: false).limit(limit);
      },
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
}
