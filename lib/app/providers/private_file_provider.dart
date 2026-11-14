import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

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

/// A booking's private video, downloaded with the member's token to a
/// temporary file (guide §4.3: "download, then play"); kept for the
/// session, answers its path.
final privateVideoProvider = FutureProvider.family<String, String>((
  ref,
  url,
) async {
  final client = ref.watch(dioClientProvider);
  final dir = await getTemporaryDirectory();
  final name = url.split('/').where((x) => x.isNotEmpty).last;
  final path = '${dir.path}/booking_video_$name';
  if (await File(path).exists() && await File(path).length() > 0) return path;
  return downloadPrivateFile(
    client,
    resolveApiUrl(ref.watch(appConfigProvider).apiBaseUrl, url),
    path,
  );
});
