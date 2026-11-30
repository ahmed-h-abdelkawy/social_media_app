abstract final class SupabaseTables {
  static const String profiles = 'profiles';
  static const String stories = 'stories';
  static const String storyViews = 'story_views';
  static const String posts = 'posts';
  static const String postLikes = 'post_likes';
  static const String postComments = 'post_comments';
  static const String follows = 'follows';
}

abstract final class StorageBuckets {
  static const String postMedia = 'post-media';
  static const String avatars = 'avatars';
  static const String covers = 'covers';
  static const String stories = 'stories';
}

abstract final class ProfileColumns {
  static const String id = 'id';
  static const String name = 'name';
  static const String email = 'email';
  static const String title = 'title';
  static const String imageUrl = 'image_url';
  static const String coverUrl = 'cover_url';
  static const String createdAt = 'created_at';

  static const String posts = 'posts';

  static const String postsRelation = 'posts!posts_author_id_fkey';

  static const String followersKey = 'followers';
  static const String followersRelation =
      'followers:follows!follows_following_id_fkey';
  static const String followingKey = 'following';
  static const String followingRelation =
      'following:follows!follows_follower_id_fkey';
}

abstract final class StoryColumns {
  static const String id = 'id';
  static const String imageUrl = 'image_url';
  static const String authorId = 'author_id';
  static const String createdAt = 'created_at';
  static const String expiresAt = 'expires_at';

  static const String author = 'profiles';

  static const String authorRelation = 'profiles!stories_author_id_fkey';

  static const String views = 'story_views';
}

abstract final class StoryViewColumns {
  static const String storyId = 'story_id';
  static const String viewerId = 'viewer_id';
  static const String viewedAt = 'viewed_at';

  static const String viewer = 'profiles';

  static const String viewerRelation = 'profiles!story_views_viewer_id_fkey';
}

abstract final class PostColumns {
  static const String id = 'id';
  static const String createdAt = 'created_at';
  static const String authorId = 'author_id';
  static const String text = 'text';
  static const String imageUrl = 'image_url';
  static const String imageWidth = 'image_width';
  static const String imageHeight = 'image_height';
  static const String fileUrl = 'file_url';
  static const String author = 'profiles';
  static const String likes = 'post_likes';
  static const String comments = 'post_comments';

  static const String authorRelation = 'profiles!posts_author_id_fkey';
}

abstract final class LikeColumns {
  static const String postId = 'post_id';
  static const String userId = 'user_id';
  static const String createdAt = 'created_at';

  static const String user = 'profiles';

  static const String userRelation = 'profiles!post_likes_user_id_fkey';
}

abstract final class CommentColumns {
  static const String id = 'id';
  static const String postId = 'post_id';
  static const String authorId = 'author_id';
  static const String text = 'text';
  static const String createdAt = 'created_at';

  static const String author = 'profiles';

  static const String authorRelation = 'profiles!post_comments_author_id_fkey';
}

abstract final class FollowColumns {
  static const String followerId = 'follower_id';
  static const String followingId = 'following_id';
  static const String createdAt = 'created_at';
}
