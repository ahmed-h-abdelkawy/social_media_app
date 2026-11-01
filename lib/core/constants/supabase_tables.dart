abstract final class SupabaseTables {
  static const String profiles = 'profiles';
  static const String stories = 'stories';
  static const String posts = 'posts';
  static const String postLikes = 'post_likes';
}

abstract final class StorageBuckets {
  static const String postMedia = 'post-media';
}

abstract final class ProfileColumns {
  static const String id = 'id';
  static const String name = 'name';
  static const String email = 'email';
  static const String title = 'title';
  static const String imageUrl = 'image_url';
  static const String createdAt = 'created_at';
}

abstract final class StoryColumns {
  static const String id = 'id';
  static const String imageUrl = 'image_url';
  static const String authorId = 'author_id';
  static const String createdAt = 'created_at';
  static const String author = 'profiles';
}

abstract final class PostColumns {
  static const String id = 'id';
  static const String createdAt = 'created_at';
  static const String authorId = 'author_id';
  static const String text = 'text';
  static const String imageUrl = 'image_url';
  static const String fileUrl = 'file_url';
  static const String author = 'profiles';
  static const String likes = 'post_likes';

  /// اسم الـ foreign key اللي بيربط posts.author_id بـ profiles.id
  static const String authorRelation = 'profiles!posts_author_id_fkey';
}
