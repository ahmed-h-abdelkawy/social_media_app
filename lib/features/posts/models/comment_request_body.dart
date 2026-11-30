import 'package:social_media_app/core/constants/supabase_tables.dart';

class CommentRequestBody {
  final String postId;
  final String text;

  const CommentRequestBody({required this.postId, required this.text});

  Map<String, dynamic> toMap() => {
    CommentColumns.postId: postId,
    CommentColumns.text: text,
  };
}
