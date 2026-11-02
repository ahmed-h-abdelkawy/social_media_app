import 'package:social_media_app/core/constants/supabase_tables.dart';

class PostRequestBody {
  final String text;
  final String? imageUrl;
  final String? fileUrl;

  const PostRequestBody({required this.text, this.imageUrl, this.fileUrl});

  Map<String, dynamic> toMap() => {
    PostColumns.text: text,
    if (imageUrl != null) PostColumns.imageUrl: imageUrl,
    if (fileUrl != null) PostColumns.fileUrl: fileUrl,
  };
}
