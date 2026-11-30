import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/posts/models/comment_model.dart';
import 'package:social_media_app/features/posts/models/comment_request_body.dart';

class CommentsServices {
  final DatabaseServices _database;

  CommentsServices({DatabaseServices? database})
    : _database = database ?? SupabaseDatabaseServices();

  Future<List<CommentModel>> fetchComments(String postId, {int limit = 50}) {
    return _database.fetchRows<CommentModel>(
      table: SupabaseTables.postComments,
      fromMap: CommentModel.fromMap,
      columns:
          '${CommentColumns.id}, ${CommentColumns.postId}, '
          '${CommentColumns.authorId}, ${CommentColumns.text}, '
          '${CommentColumns.createdAt}, '
          '${CommentColumns.authorRelation}(${ProfileColumns.name}, ${ProfileColumns.imageUrl})',
      query: (q) => q
          .eq(CommentColumns.postId, postId)
          .order(CommentColumns.createdAt, ascending: false)
          .limit(limit),
    );
  }

  Future<void> addComment(CommentRequestBody request) {
    return _database.insertRow(
      table: SupabaseTables.postComments,
      values: request.toMap(),
    );
  }
}
