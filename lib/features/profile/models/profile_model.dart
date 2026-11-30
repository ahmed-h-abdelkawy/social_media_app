import 'package:equatable/equatable.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/utils/postgrest_helpers.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';

class ProfileModel extends Equatable {
  final UserData user;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final bool isFollowedByMe;
  final bool isMe;

  const ProfileModel({
    required this.user,
    this.postsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.isFollowedByMe = false,
    this.isMe = false,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      user: UserData(
        id: map[ProfileColumns.id] as String,
        name: map[ProfileColumns.name] as String,
        // الإيميل مش بنجيبه في طلب البروفايل (خصوصية)، فالقيمة هنا فاضية.
        email: (map[ProfileColumns.email] as String?) ?? '',
        imageUrl: map[ProfileColumns.imageUrl] as String?,
        coverUrl: map[ProfileColumns.coverUrl] as String?,
        title: map[ProfileColumns.title] as String?,
      ),

      postsCount: readEmbeddedCount(map[ProfileColumns.posts]),
      followersCount: readEmbeddedCount(map[ProfileColumns.followersKey]),
      followingCount: readEmbeddedCount(map[ProfileColumns.followingKey]),
    );
  }

  ProfileModel copyWith({
    UserData? user,
    int? postsCount,
    int? followersCount,
    int? followingCount,
    bool? isFollowedByMe,
    bool? isMe,
  }) {
    return ProfileModel(
      user: user ?? this.user,
      postsCount: postsCount ?? this.postsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      isFollowedByMe: isFollowedByMe ?? this.isFollowedByMe,
      isMe: isMe ?? this.isMe,
    );
  }

  @override
  List<Object?> get props => [
    user,
    postsCount,
    followersCount,
    followingCount,
    isFollowedByMe,
    isMe,
  ];
}
