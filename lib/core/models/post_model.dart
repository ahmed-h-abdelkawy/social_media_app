import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';

class PostModel extends Equatable {
  final String id;
  final String text;
  final String authorId;
  final String authorName;
  final String? authorImageUrl;
  final String? imageUrl;
  final int likesCount;
  final int commentsCount;
  final bool isLikedByMe;
  final DateTime createdAt;

  const PostModel({
    required this.id,
    required this.text,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
    this.authorImageUrl,
    this.imageUrl,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLikedByMe = false,
  });

  factory PostModel.fromMap(Map<String, dynamic> map) {
    final author = map[PostColumns.author] as Map<String, dynamic>?;

    return PostModel(
      id: map[PostColumns.id] as String,
      text: map[PostColumns.text] as String,
      authorId: map[PostColumns.authorId] as String,
      authorName: (author?[ProfileColumns.name] as String?) ?? '',
      authorImageUrl: author?[ProfileColumns.imageUrl] as String?,
      imageUrl: map[PostColumns.imageUrl] as String?,
      likesCount: _readCount(map[PostColumns.likes]),
      commentsCount: _readCount(map[PostColumns.comments]),
      createdAt: DateTime.parse(map[PostColumns.createdAt] as String),
    );
  }

  PostModel copyWith({int? likesCount, int? commentsCount, bool? isLikedByMe}) {
    return PostModel(
      id: id,
      text: text,
      authorId: authorId,
      authorName: authorName,
      authorImageUrl: authorImageUrl,
      imageUrl: imageUrl,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      createdAt: createdAt,
    );
  }

  static int _readCount(Object? relation) {
    if (relation is List && relation.isNotEmpty) {
      final first = relation.first;
      if (first is Map<String, dynamic>) {
        return (first['count'] as num?)?.toInt() ?? 0;
      }
    }
    return 0;
  }

  @override
  List<Object?> get props => [
    id,
    text,
    authorId,
    authorName,
    authorImageUrl,
    imageUrl,
    likesCount,
    commentsCount,
    isLikedByMe,
    createdAt,
  ];
}
