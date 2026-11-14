import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../../app/providers/private_file_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/screen.dart';
import '../../../booking/domain/entities/booking_entities.dart';

/// Opens a booking's private video full screen: downloaded with the
/// member's token, then played.
void openPrivateVideo(BuildContext context, RemoteFile video) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PrivateVideoPage(video: video),
      ),
    );

class PrivateVideoPage extends ConsumerWidget {
  const PrivateVideoPage({super.key, required this.video});

  final RemoteFile video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = ref.watch(privateVideoProvider(video.url));
    return Screen(
      dark: true,
      children: [
        AppNavBar(
          dark: true,
          titleAlways: true,
          title: video.name.isEmpty ? context.l10n.videoLabel : video.name,
        ),
        Expanded(
          child: file.when(
            loading: () => const Center(
              child: Spinner(size: 28, color: CustomColors.white),
            ),
            error: (e, _) => Center(
              child: AppError(
                error: e,
                onRetry: () => ref.invalidate(privateVideoProvider(video.url)),
              ),
            ),
            data: (path) => _Player(path: path),
          ),
        ),
      ],
    );
  }
}

class _Player extends StatefulWidget {
  const _Player({required this.path});

  final String path;

  @override
  State<_Player> createState() => _PlayerState();
}

class _PlayerState extends State<_Player> {
  late final VideoPlayerController _c = VideoPlayerController.file(
    File(widget.path),
  );
  Object? _error;

  @override
  void initState() {
    super.initState();
    _c
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() {});
          _c.play();
        })
        .catchError((Object e) {
          if (mounted) setState(() => _error = e);
        });
    _c.addListener(_tick);
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _c.removeListener(_tick);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return Center(child: AppError(error: _error));
    if (!_c.value.isInitialized) {
      return const Center(child: Spinner(size: 28, color: CustomColors.white));
    }
    final playing = _c.value.isPlaying;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => playing ? _c.pause() : _c.play(),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: _c.value.aspectRatio,
            child: VideoPlayer(_c),
          ),
          if (!playing)
            const Ic(AppIcon.play, size: 56, color: CustomColors.white),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: VideoProgressIndicator(_c, allowScrubbing: true),
          ),
        ],
      ),
    );
  }
}
