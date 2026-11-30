import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/utils/postgrest_helpers.dart';

class StoryModel extends Equatable {
  final String id;
  final String imageUrl;
  final String authorId;
  final String authorName;
  final String? authorImageUrl;
  final DateTime createdAt;
  final DateTime expiresAt;
  final int viewsCount;
  final bool isViewedByMe;

  const StoryModel({
    required this.id,
    required this.imageUrl,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
    required this.expiresAt,
    this.authorImageUrl,
    this.viewsCount = 0,
    this.isViewedByMe = false,
  });

  factory StoryModel.fromMap(Map<String, dynamic> map) {
    final author = map[StoryColumns.author] as Map<String, dynamic>?;

    return StoryModel(
      id: map[StoryColumns.id] as String,
      imageUrl: map[StoryColumns.imageUrl] as String,
      authorId: map[StoryColumns.authorId] as String,
      authorName: (author?[ProfileColumns.name] as String?) ?? '',
      authorImageUrl: author?[ProfileColumns.imageUrl] as String?,
      createdAt: DateTime.parse(map[StoryColumns.createdAt] as String),
      expiresAt: DateTime.parse(map[StoryColumns.expiresAt] as String),
      viewsCount: readEmbeddedCount(map[StoryColumns.views]),
    );
  }

  StoryModel copyWith({bool? isViewedByMe}) {
    return StoryModel(
      id: id,
      imageUrl: imageUrl,
      authorId: authorId,
      authorName: authorName,
      authorImageUrl: authorImageUrl,
      createdAt: createdAt,
      expiresAt: expiresAt,
      viewsCount: viewsCount,
      isViewedByMe: isViewedByMe ?? this.isViewedByMe,
    );
  }

  @override
  List<Object?> get props => [
    id,
    imageUrl,
    authorId,
    authorName,
    authorImageUrl,
    createdAt,
    expiresAt,
    viewsCount,
    isViewedByMe,
  ];
}
