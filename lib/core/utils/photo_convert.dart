import 'dart:io';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Photos are made small before they go up (well under the server's
/// 10 MB a photo and ~12 MB a request): the longest side and the JPEG
/// quality the picker resizes to.
const kPhotoMaxSide = 1600;
const kPhotoQuality = 78;

/// The photo types the server reads (`image_types`, guide §4.3).
const uploadImageTypes = {'jpg', 'jpeg', 'png', 'webp'};

String _ext(String name) {
  final i = name.lastIndexOf('.');
  return i < 0 ? '' : name.substring(i + 1).toLowerCase();
}

/// A picked photo the server can read: as it is when it's a JPG, PNG or
/// WebP; otherwise (an iPhone's HEIC / HEIF, coded in HEVC, which the
/// server can't read) decoded on the phone and saved as PNG, up to
/// [maxSide] px. Null when it can't be read at all.
Future<XFile?> photoForUpload(XFile f, {int maxSide = kPhotoMaxSide}) async {
  if (uploadImageTypes.contains(_ext(f.name.isNotEmpty ? f.name : f.path))) {
    return f;
  }
  try {
    final bytes = await f.readAsBytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final desc = await ui.ImageDescriptor.encoded(buffer);
    final wide = desc.width >= desc.height;
    final big = (wide ? desc.width : desc.height) > maxSide;
    final codec = await desc.instantiateCodec(
      targetWidth: big && wide ? maxSide : null,
      targetHeight: big && !wide ? maxSide : null,
    );
    final frame = await codec.getNextFrame();
    final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
    frame.image.dispose();
    codec.dispose();
    desc.dispose();
    buffer.dispose();
    if (png == null) return null;
    final dir = await getTemporaryDirectory();
    final base = (f.name.isNotEmpty ? f.name : f.path.split('/').last)
        .replaceAll(RegExp(r'\.[^.]*$'), '');
    final out = File(
      '${dir.path}/${DateTime.now().microsecondsSinceEpoch}_$base.png',
    );
    await out.writeAsBytes(png.buffer.asUint8List());
    return XFile(out.path, name: '$base.png', mimeType: 'image/png');
  } catch (_) {
    return null;
  }
}
