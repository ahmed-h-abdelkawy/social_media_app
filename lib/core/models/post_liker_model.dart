import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';

class PostLikerModel extends Equatable {
  final String id;
  final String name;
  final String? imageUrl;

  const PostLikerModel({required this.id, required this.name, this.imageUrl});

  factory PostLikerModel.fromMap(Map<String, dynamic> map) {
    final profile = map[LikeColumns.user] as Map<String, dynamic>;

    return PostLikerModel(
      id: profile[ProfileColumns.id] as String,
      name: (profile[ProfileColumns.name] as String?) ?? '',
      imageUrl: profile[ProfileColumns.imageUrl] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, imageUrl];
}
