import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';

class UserData extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? imageUrl;
  final String? coverUrl;
  final String? title;

  const UserData({
    required this.id,
    required this.name,
    required this.email,
    this.imageUrl,
    this.coverUrl,
    this.title,
  });

  factory UserData.fromMap(Map<String, dynamic> map) {
    return UserData(
      id: map[ProfileColumns.id] as String,
      name: map[ProfileColumns.name] as String,
      email: map[ProfileColumns.email] as String,
      imageUrl: map[ProfileColumns.imageUrl] as String?,
      coverUrl: map[ProfileColumns.coverUrl] as String?,
      title: map[ProfileColumns.title] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, email, imageUrl, coverUrl, title];
}
