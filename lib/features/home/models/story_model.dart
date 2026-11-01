import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';

class StoryModel extends Equatable {
  const StoryModel({
    required this.id,
    required this.imageUrl,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
  });

  final String id;
  final String imageUrl;
  final String authorId;
  final String authorName;
  final DateTime createdAt;

  String get authorFirstName {
    final trimmed = authorName.trim();
    return trimmed.isEmpty ? '' : trimmed.split(RegExp(r'\s+')).first;
  }

  factory StoryModel.fromMap(Map<String, dynamic> map) {
    final author = map[StoryColumns.author] as Map<String, dynamic>?;
    return StoryModel(
      id: map[StoryColumns.id] as String,
      imageUrl: map[StoryColumns.imageUrl] as String,
      authorId: map[StoryColumns.authorId] as String,
      authorName: (author?[ProfileColumns.name] as String?) ?? '',
      createdAt: DateTime.parse(map[StoryColumns.createdAt] as String),
    );
  }

  @override
  List<Object> get props => [id, imageUrl, authorId, authorName, createdAt];
}
