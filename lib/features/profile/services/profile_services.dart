import 'dart:developer';

import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/constants/supabase_tables.dart';
import 'package:social_media_app/core/services/storage_services.dart';
import 'package:social_media_app/core/services/supabase_database_services.dart';
import 'package:social_media_app/features/auth/models/user_data.dart';
import 'package:social_media_app/features/follow/services/follow_services.dart';
import 'package:social_media_app/features/profile/models/profile_model.dart';
import 'package:social_media_app/features/profile/models/profile_update_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef _UploadedFile = ({String bucket, String path});

class ProfileServices {
  final DatabaseServices _database;
  final StorageServices _storage;
  final FollowServices _followServices;
  final String? Function() _currentUserId;

  ProfileServices({
    DatabaseServices? database,
    StorageServices? storage,
    FollowServices? followServices,
    String? Function()? currentUserId,
  }) : _database = database ?? SupabaseDatabaseServices(),
       _storage = storage ?? SupabaseStorageServices(),
       _followServices = followServices ?? FollowServices(),
       _currentUserId =
           currentUserId ?? (() => Supabase.instance.client.auth.currentUser?.id);

  static const String _columns =
      '${ProfileColumns.id}, ${ProfileColumns.name}, '
      '${ProfileColumns.title}, ${ProfileColumns.imageUrl}, '
      '${ProfileColumns.coverUrl}, ${ProfileColumns.createdAt}, '
      '${ProfileColumns.postsRelation}(count), '
      '${ProfileColumns.followersRelation}(count), '
      '${ProfileColumns.followingRelation}(count)';

  Future<ProfileModel?> fetchProfile({String? userId}) async {
    final me = _currentUserId();
    final targetId = userId ?? me;
    if (targetId == null) return null;

    final rows = await _database.fetchRows<ProfileModel>(
      table: SupabaseTables.profiles,
      fromMap: ProfileModel.fromMap,
      columns: _columns,
      query: (q) => q.eq(ProfileColumns.id, targetId).limit(1),
    );

    final profile = rows.firstOrNull;
    if (profile == null) return null;

    final isMe = targetId == me;
    if (isMe || me == null) return profile.copyWith(isMe: isMe);

    final followedIds = await _followServices.fetchFollowedIds([targetId]);
    return profile.copyWith(
      isMe: false,
      isFollowedByMe: followedIds.contains(targetId),
    );
  }

  Future<UserData> updateProfile({
    required UserData current,
    required String name,
    String? title,
    XFile? newAvatar,
    XFile? newCover,
  }) async {
    final uploaded = <_UploadedFile>[];

    try {
      String? imageUrl;
      String? coverUrl;

      if (newAvatar != null) {
        final file = await _storage.upload(
          bucket: StorageBuckets.avatars,
          file: newAvatar,
        );
        uploaded.add((bucket: StorageBuckets.avatars, path: file.path));
        imageUrl = file.url;
      }

      if (newCover != null) {
        final file = await _storage.upload(
          bucket: StorageBuckets.covers,
          file: newCover,
        );
        uploaded.add((bucket: StorageBuckets.covers, path: file.path));
        coverUrl = file.url;
      }

      await _database.updateRow(
        table: SupabaseTables.profiles,
        values: ProfileUpdateRequest(
          name: name,
          title: title,
          imageUrl: imageUrl,
          coverUrl: coverUrl,
        ).toMap(),
        filter: (q) => q.eq(ProfileColumns.id, current.id),
      );

      if (imageUrl != null) {
        await _removeOldImage(StorageBuckets.avatars, current.imageUrl);
      }
      if (coverUrl != null) {
        await _removeOldImage(StorageBuckets.covers, current.coverUrl);
      }

      return UserData(
        id: current.id,
        name: name,
        email: current.email,
        imageUrl: imageUrl ?? current.imageUrl,
        coverUrl: coverUrl ?? current.coverUrl,
        title: title,
      );
    } catch (_) {
      for (final file in uploaded) {
        await _storage.removeQuietly(bucket: file.bucket, paths: [file.path]);
      }
      rethrow;
    }
  }

  Future<void> _removeOldImage(String bucket, String? url) async {
    if (url == null) return;

    try {
      // رابط Supabase العام: .../object/public/<bucket>/<path>
      final marker = '/object/public/$bucket/';
      final index = url.indexOf(marker);
      if (index == -1) return; // صورة من مصدر تاني، منلمسهاش.

      final path = Uri.decodeComponent(url.substring(index + marker.length));
      await _storage.removeQuietly(bucket: bucket, paths: [path]);
    } catch (e, st) {
      log('remove old image failed', error: e, stackTrace: st);
    }
  }
}
