import 'dart:developer' as dev;
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UploadException implements Exception {
  const UploadException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'UploadException: $message';
}

typedef UploadedFile = ({String path, String url});

abstract interface class StorageServices {
  Future<UploadedFile> upload({required String bucket, required XFile file});

  /// بتحاول تمسح، ومبترميش error لو فشلت.
  Future<void> removeQuietly({
    required String bucket,
    required List<String> paths,
  });
}

class SupabaseStorageServices implements StorageServices {
  SupabaseStorageServices({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<UploadedFile> upload({
    required String bucket,
    required XFile file,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const UploadException('User is not signed in.');
    }

    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}'
        '${_extensionOf(file.path)}';

    try {
      await _client.storage.from(bucket).upload(path, File(file.path));
      final url = _client.storage.from(bucket).getPublicUrl(path);
      return (path: path, url: url);
    } on StorageException catch (e, st) {
      dev.log(
        'upload to $bucket failed',
        name: 'StorageServices',
        error: e,
        stackTrace: st,
      );
      throw UploadException(e.message, cause: e);
    }
  }

  @override
  Future<void> removeQuietly({
    required String bucket,
    required List<String> paths,
  }) async {
    try {
      await _client.storage.from(bucket).remove(paths);
    } catch (e, st) {
      dev.log(
        'cleanup in $bucket failed',
        name: 'StorageServices',
        error: e,
        stackTrace: st,
      );
    }
  }

  String _extensionOf(String path) {
    final dot = path.lastIndexOf('.');
    final slash = path.lastIndexOf(RegExp(r'[/\\]'));
    return dot > slash && dot != -1 ? path.substring(dot).toLowerCase() : '';
  }
}