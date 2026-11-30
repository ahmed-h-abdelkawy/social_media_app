import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_media_app/core/theme/app_colors.dart';

class ProfileCover extends StatelessWidget {
  const ProfileCover({super.key, this.imageUrl, this.localImage});

  /// الصورة المحفوظة.
  final String? imageUrl;

  /// صورة لسه ما اتحفظتش (معاينة في صفحة التعديل). ليها الأولوية.
  final XFile? localImage;

  /// العرض ÷ الارتفاع. غيّره من هنا لو عايز بانر أطول أو أقصر.
  static const double aspectRatio = 2.2;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(aspectRatio: aspectRatio, child: _buildContent());
  }

  Widget _buildContent() {
    final local = localImage;
    if (local != null) {
      return Image.file(File(local.path), fit: BoxFit.cover, cacheWidth: 1080);
    }

    final url = imageUrl;
    if (url != null) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        memCacheWidth: 1080,
        placeholder: (_, _) => const _CoverGradient(),
        errorWidget: (_, _, _) => const _CoverGradient(),
      );
    }

    return const _CoverGradient();
  }
}

class _CoverGradient extends StatelessWidget {
  const _CoverGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.babyBlue, AppColors.primary],
        ),
      ),
    );
  }
}
