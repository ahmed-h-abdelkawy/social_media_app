import 'package:social_media_app/core/constants/supabase_tables.dart';

class PostRequestBody {
  final String text;
  final String? imageUrl;
  final int? imageWidth;
  final int? imageHeight;
  final String? fileUrl;

  const PostRequestBody({
    required this.text,
    this.imageUrl,
    this.imageWidth,
    this.imageHeight,
    this.fileUrl,
  });

  Map<String, dynamic> toMap() => {
    PostColumns.text: text,
    if (imageUrl != null) PostColumns.imageUrl: imageUrl,
    if (imageWidth != null && imageHeight != null) ...{
      PostColumns.imageWidth: imageWidth,
      PostColumns.imageHeight: imageHeight,
    },
    if (fileUrl != null) PostColumns.fileUrl: fileUrl,
  };
}
