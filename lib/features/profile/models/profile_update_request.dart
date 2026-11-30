import 'package:social_media_app/core/constants/supabase_tables.dart';

class ProfileUpdateRequest {
  final String name;
  final String? title;
  final String? imageUrl;
  final String? coverUrl;

  const ProfileUpdateRequest({
    required this.name,
    this.title,
    this.imageUrl,
    this.coverUrl,
  });

  Map<String, dynamic> toMap() => {
    ProfileColumns.name: name,
    ProfileColumns.title: title,
    if (imageUrl != null) ProfileColumns.imageUrl: imageUrl,
    if (coverUrl != null) ProfileColumns.coverUrl: coverUrl,
  };
}
