import 'package:social_media_app/core/constants/supabase_tables.dart';

/// الـ author_id بيتملى في الداتابيز من auth.uid()، فمش بنبعته.
class PostRequestBody {
  const PostRequestBody({required this.text, this.imageUrl, this.fileUrl});

  final String text;
  final String? imageUrl;
  final String? fileUrl;

  Map<String, dynamic> toMap() => {
    PostColumns.text: text,
    if (imageUrl != null) PostColumns.imageUrl: imageUrl,
    if (fileUrl != null) PostColumns.fileUrl: fileUrl,
  };
}