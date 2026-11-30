import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';

class StoryViewRecord extends Equatable {
  final String userId;
  final String name;
  final String? imageUrl;
  final DateTime viewedAt;

  const StoryViewRecord({
    required this.userId,
    required this.name,
    required this.viewedAt,
    this.imageUrl,
  });

  factory StoryViewRecord.fromMap(Map<String, dynamic> map) {
    final profile = map[StoryViewColumns.viewer] as Map<String, dynamic>;

    return StoryViewRecord(
      userId: profile[ProfileColumns.id] as String,
      name: (profile[ProfileColumns.name] as String?) ?? '',
      imageUrl: profile[ProfileColumns.imageUrl] as String?,
      viewedAt: DateTime.parse(map[StoryViewColumns.viewedAt] as String),
    );
  }

  @override
  List<Object?> get props => [userId, name, imageUrl, viewedAt];
}
