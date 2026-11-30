import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/utils/postgrest_helpers.dart';

class PostModel extends Equatable {
  final String id;
  final String text;
  final String authorId;
  final String authorName;
  final String? authorImageUrl;
  final String? imageUrl;
  final int? imageWidth;
  final int? imageHeight;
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
    this.imageWidth,
    this.imageHeight,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLikedByMe = false,
  });

  double? get imageAspectRatio {
    final width = imageWidth;
    final height = imageHeight;
    if (width == null || height == null || height <= 0) return null;
    return width / height;
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    final author = map[PostColumns.author] as Map<String, dynamic>?;

    return PostModel(
      id: map[PostColumns.id] as String,
      text: map[PostColumns.text] as String,
      authorId: map[PostColumns.authorId] as String,
      authorName: (author?[ProfileColumns.name] as String?) ?? '',
      authorImageUrl: author?[ProfileColumns.imageUrl] as String?,
      imageUrl: map[PostColumns.imageUrl] as String?,
      imageWidth: (map[PostColumns.imageWidth] as num?)?.toInt(),
      imageHeight: (map[PostColumns.imageHeight] as num?)?.toInt(),
      likesCount: readEmbeddedCount(map[PostColumns.likes]),
      commentsCount: readEmbeddedCount(map[PostColumns.comments]),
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
      imageWidth: imageWidth,
      imageHeight: imageHeight,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLikedByMe: isLikedByMe ?? this.isLikedByMe,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    text,
    authorId,
    authorName,
    authorImageUrl,
    imageUrl,
    imageWidth,
    imageHeight,
    likesCount,
    commentsCount,
    isLikedByMe,
    createdAt,
  ];
}
