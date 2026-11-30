import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/services/storage_services.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/core/utils/image_size.dart';
import 'package:social_media_app/features/home/models/post_request_body.dart';

class HomeServices {
  final DatabaseServices _database;
  final StorageServices _storage;

  HomeServices({DatabaseServices? database, StorageServices? storage})
    : _database = database ?? SupabaseDatabaseServices(),
      _storage = storage ?? SupabaseStorageServices();

  Future<void> createPost({required String text, XFile? image, XFile? file}) async {
    final uploadedPaths = <String>[];

    try {
      String? imageUrl;
      ImageSize? imageSize;
      String? fileUrl;

      if (image != null) {
        imageSize = await readImageSize(image);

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
          imageWidth: imageSize?.width,
          imageHeight: imageSize?.height,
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
