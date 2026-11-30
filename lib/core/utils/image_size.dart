import 'dart:developer';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

typedef ImageSize = ({int width, int height});

Future<ImageSize?> readImageSize(XFile file) async {
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;

  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(await file.readAsBytes());
    descriptor = await ui.ImageDescriptor.encoded(buffer);

    if (descriptor.width <= 0 || descriptor.height <= 0) return null;
    return (width: descriptor.width, height: descriptor.height);
  } catch (e, st) {
    log('readImageSize failed', error: e, stackTrace: st);
    return null;
  } finally {
    descriptor?.dispose();
    buffer?.dispose();
  }
}
