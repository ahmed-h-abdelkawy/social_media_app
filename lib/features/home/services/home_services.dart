import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/models/post_model.dart';
import 'package:social_media_app/core/services/storage_services.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/home/models/post_request_body.dart';
import 'package:social_media_app/features/home/models/story_model.dart';

class HomeServices {
  final DatabaseServices _database;
  final StorageServices _storage;

  HomeServices({DatabaseServices? database, StorageServices? storage})
    : _database = database ?? SupabaseDatabaseServices(),
      _storage = storage ?? SupabaseStorageServices();

  Future<List<StoryModel>> fetchStories({int limit = 20}) {
    return _database.fetchRows<StoryModel>(
      table: SupabaseTables.stories,
      fromMap: StoryModel.fromMap,
      columns:
          '${StoryColumns.id}, ${StoryColumns.imageUrl}, '
          '${StoryColumns.authorId}, ${StoryColumns.createdAt}, '
          '${StoryColumns.author}(${ProfileColumns.name})',
      query: (q) => q.order(StoryColumns.createdAt, ascending: false).limit(limit),
    );
  }

  Future<List<PostModel>> fetchPosts({int limit = 20}) {
    return _database.fetchRows<PostModel>(
      table: SupabaseTables.posts,
      fromMap: PostModel.fromMap,
      columns:
          '${PostColumns.id}, ${PostColumns.createdAt}, '
          '${PostColumns.authorId}, ${PostColumns.text}, '
          '${PostColumns.imageUrl}, '
          '${PostColumns.authorRelation}(${ProfileColumns.name}, ${ProfileColumns.imageUrl}), '
          '${PostColumns.likes}(count)',
      query: (q) => q.order(PostColumns.createdAt, ascending: false).limit(limit),
    );
  }

  /// بيرفع المرفقات الأول، وبعدين يحفظ البوست بروابطها.
  /// لو الحفظ فشل، بيمسح اللي اترفع عشان ميفضلش ملفات يتيمة.
  Future<void> createPost({required String text, XFile? image, XFile? file}) async {
    final uploadedPaths = <String>[];

    try {
      String? imageUrl;
      String? fileUrl;

      if (image != null) {
        final uploaded = await _storage.upload(
          bucket: StorageBuckets.postMedia,
          file: image,
        );
        uploadedPaths.add(uploaded.path);
        imageUrl = uploaded.url;
      }

      if (file != null) {
        final uploaded = await _storage.upload(
          bucket: StorageBuckets.postMedia,
          file: file,
        );
        uploadedPaths.add(uploaded.path);
        fileUrl = uploaded.url;
      }

      await _database.insertRow(
        table: SupabaseTables.posts,
        values: PostRequestBody(
          text: text,
          imageUrl: imageUrl,
          fileUrl: fileUrl,
        ).toMap(),
      );
    } catch (_) {
      if (uploadedPaths.isNotEmpty) {
        await _storage.removeQuietly(
          bucket: StorageBuckets.postMedia,
          paths: uploadedPaths,
        );
      }
      rethrow;
    }
  }
}
