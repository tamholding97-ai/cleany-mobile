import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/private_file_image.dart';
import 'app_providers.dart';

/// A booking's private photo (`files[].url`, `siteVisit.photos`,
/// `finishPhotos`) as an image read with the member's token.
final privateImageProvider = Provider.family<ImageProvider, String>((ref, url) {
  final client = ref.watch(dioClientProvider);
  return PrivateFileImage(
    resolveApiUrl(ref.watch(appConfigProvider).apiBaseUrl, url),
    client,
  );
});
