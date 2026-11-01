import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

/// كل دالة بترجع null لو المستخدم لغى الاختيار (مش خطأ).
class FilePickersServices {
  FilePickersServices({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  static const int maxFileBytes = 10 * 1024 * 1024;
  static const double _maxImageWidth = 1920;
  static const int _imageQuality = 85;

  Future<XFile?> pickImage() {
    return _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxImageWidth,
      imageQuality: _imageQuality,
    );
  }

  Future<XFile?> takePhoto() {
    return _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: _maxImageWidth,
      imageQuality: _imageQuality,
    );
  }

  Future<XFile?> pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx', 'txt'],
    );

    final path = file?.path;
    return path == null ? null : XFile(path);
  }
}
