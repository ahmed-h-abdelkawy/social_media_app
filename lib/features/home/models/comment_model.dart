import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';

class CommentModel extends Equatable {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorImageUrl;
  final String text;
  final DateTime createdAt;

  const CommentModel({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.authorImageUrl,
  });

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    final author = map[CommentColumns.author] as Map<String, dynamic>?;

    return CommentModel(
      id: map[CommentColumns.id] as String,
      postId: map[CommentColumns.postId] as String,
      authorId: map[CommentColumns.authorId] as String,
      authorName: (author?[ProfileColumns.name] as String?) ?? '',
      authorImageUrl: author?[ProfileColumns.imageUrl] as String?,
      text: map[CommentColumns.text] as String,
      createdAt: DateTime.parse(map[CommentColumns.createdAt] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    postId,
    authorId,
    authorName,
    authorImageUrl,
    text,
    createdAt,
  ];
}
