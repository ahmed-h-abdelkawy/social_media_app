import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/utils/postgrest_helpers.dart';

class DiscoverUser extends Equatable {
  final String id;
  final String name;
  final String? title;
  final String? imageUrl;
  final int followersCount;
  final bool isFollowedByMe;

  const DiscoverUser({
    required this.id,
    required this.name,
    this.title,
    this.imageUrl,
    this.followersCount = 0,
    this.isFollowedByMe = false,
  });

  factory DiscoverUser.fromMap(Map<String, dynamic> map) {
    return DiscoverUser(
      id: map[ProfileColumns.id] as String,
      name: (map[ProfileColumns.name] as String?) ?? '',
      title: map[ProfileColumns.title] as String?,
      imageUrl: map[ProfileColumns.imageUrl] as String?,
      followersCount: readEmbeddedCount(map[ProfileColumns.followersKey]),
    );
  }

  DiscoverUser copyWith({int? followersCount, bool? isFollowedByMe}) {
    return DiscoverUser(
      id: id,
      name: name,
      title: title,
      imageUrl: imageUrl,
      followersCount: followersCount ?? this.followersCount,
      isFollowedByMe: isFollowedByMe ?? this.isFollowedByMe,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    title,
    imageUrl,
    followersCount,
    isFollowedByMe,
  ];
}
