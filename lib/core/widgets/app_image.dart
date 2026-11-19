import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/providers/app_providers.dart';
import '../theme/custom_colors.dart';
import 'icons.dart';

/// Displays an image from any of the four sources this app needs — local
/// PNG/JPG, local SVG, network PNG/JPG, network SVG — from one API,
/// dispatching on [source] itself (`http(s)://` prefix → network; `.svg`
/// suffix → vector) so call sites don't have to pick the right widget.
/// Replaces the narrower `AppNetworkImage` (network-raster only).
///
/// Network images are fetched through `NetworkImageCacheManager`
/// (disk-backed, so a re-visit doesn't re-download), not `Image.network`
/// directly — that's what lets both the raster and SVG network paths share
/// one cache and one [placeholderBuilder]/[errorBuilder] contract.
class AppImage extends ConsumerWidget {
  const AppImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.color,
    this.placeholderBuilder,
    this.errorBuilder,
  });

  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Which part of a covering raster image stays in view
  /// (`object-position`).
  final Alignment alignment;
  final BorderRadius? borderRadius;

  /// Tints the image with [BlendMode.srcIn] — for single-color SVG icons
  /// (e.g. a mono glyph that needs to match the current theme/badge
  /// color). Ignored for multi-color sources.
  final Color? color;

  /// Shown while a network image is loading. Defaults to the premium
  /// design's `.ph` fill.
  final WidgetBuilder? placeholderBuilder;

  /// Shown if loading/decoding fails, for either source. Defaults to the
  /// premium placeholder.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  bool get _isNetwork =>
      source.startsWith('http://') || source.startsWith('https://');
  bool get _isSvg => source.toLowerCase().endsWith('.svg');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = switch ((_isNetwork, _isSvg)) {
      (true, true) => _NetworkImage(
        source: source,
        width: width,
        height: height,
        fit: fit,
        isSvg: true,
        alignment: alignment,
        color: color,
        placeholderBuilder: placeholderBuilder,
        errorBuilder: errorBuilder,
      ),
      // The web: the browser loads it (its own cache), and if the image
      // host doesn't allow this site (CORS) it's drawn as a plain <img>.
      (true, false) when kIsWeb => Image.network(
        source,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : _buildPlaceholder(context, placeholderBuilder),
        errorBuilder: (context, error, stackTrace) =>
            _buildError(context, error, errorBuilder),
      ),
      (true, false) => _NetworkImage(
        source: source,
        width: width,
        height: height,
        fit: fit,
        isSvg: false,
        alignment: alignment,
        color: color,
        placeholderBuilder: placeholderBuilder,
        errorBuilder: errorBuilder,
      ),
      (false, true) => SvgPicture.asset(
        source,
        width: width,
        height: height,
        fit: fit,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
        placeholderBuilder: placeholderBuilder,
      ),
      (false, false) => Image.asset(
        source,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        color: color,
        colorBlendMode: color == null ? null : BlendMode.srcIn,
        errorBuilder: (context, error, stackTrace) =>
            _buildError(context, error, errorBuilder),
      ),
    };

    if (borderRadius == null) return child;
    return ClipRRect(borderRadius: borderRadius!, child: child);
  }
}

/// Loads [source] once (again only if it changes), so rebuilding the
/// screen — e.g. coming back to it — never flashes the placeholder or
/// decodes the picture again; bytes already in memory draw at once. A
/// picture that fails (e.g. the connection dropped) tries again by itself
/// after 3, 10 and 30 seconds — and on a redraw after that.
class _NetworkImage extends ConsumerStatefulWidget {
  const _NetworkImage({
    required this.source,
    required this.width,
    required this.height,
    required this.fit,
    required this.isSvg,
    required this.alignment,
    required this.color,
    required this.placeholderBuilder,
    required this.errorBuilder,
  });

  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool isSvg;
  final Alignment alignment;
  final Color? color;
  final WidgetBuilder? placeholderBuilder;
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  @override
  ConsumerState<_NetworkImage> createState() => _NetworkImageState();
}

class _NetworkImageState extends ConsumerState<_NetworkImage> {
  /// Waits before trying a failed picture again (then stops; a redraw
  /// after the last wait tries once more).
  static const _retryAfter = [
    Duration(seconds: 3),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];

  Uint8List? _bytes;

  /// Arrived from the network (not already in memory): fades in.
  bool _fade = false;
  Object? _error;
  int _attempt = 0;
  DateTime? _failedAt;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_NetworkImage old) {
    super.didUpdateWidget(old);
    if (old.source != widget.source) {
      _attempt = 0;
      _load();
    } else if (_error != null &&
        _retry == null &&
        DateTime.now().difference(_failedAt!) > _retryAfter.first) {
      // Failed, retries spent: a redraw tries again.
      _load();
    }
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  void _load() {
    _retry?.cancel();
    _retry = null;
    final cache = ref.read(networkImageCacheManagerProvider);
    final source = widget.source;
    _error = null;
    _bytes = cache.peek(source);
    _fade = false;
    if (_bytes != null) return;
    cache
        .getBytes(source)
        .then(
          (bytes) {
            if (!mounted || widget.source != source) return;
            setState(() {
              _bytes = bytes;
              _fade = true;
              _error = null;
              _attempt = 0;
            });
          },
          onError: (Object e) {
            if (!mounted || widget.source != source) return;
            setState(() {
              _error = e;
              _failedAt = DateTime.now();
            });
            // Not kept as failed: try again a little later.
            if (_attempt < _retryAfter.length) {
              _retry = Timer(_retryAfter[_attempt++], () {
                if (mounted) setState(_load);
              });
            }
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes != null) {
      final image = _image(context, bytes);
      // Arrived from the network: it fades in over its placeholder (kept
      // underneath), so there's no flash between the two.
      if (!_fade || MediaQuery.disableAnimationsOf(context)) return image;
      return Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: _buildPlaceholder(context, widget.placeholderBuilder),
          ),
          image,
        ],
      );
    }
    final error = _error;
    if (error != null) return _buildError(context, error, widget.errorBuilder);
    return _buildPlaceholder(context, widget.placeholderBuilder);
  }

  Widget _image(BuildContext context, Uint8List bytes) => widget.isSvg
      ? SvgPicture.memory(
          bytes,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          colorFilter: widget.color == null
              ? null
              : ColorFilter.mode(widget.color!, BlendMode.srcIn),
        )
      : Image.memory(
          bytes,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          alignment: widget.alignment,
          color: widget.color,
          colorBlendMode: widget.color == null ? null : BlendMode.srcIn,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, sync) =>
              sync || !_fade || MediaQuery.disableAnimationsOf(context)
              ? child
              : AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  child: child,
                ),
          errorBuilder: (context, error, stackTrace) =>
              _buildError(context, error, widget.errorBuilder),
        );
}

Widget _buildPlaceholder(BuildContext context, WidgetBuilder? builder) {
  if (builder != null) return builder(context);
  return const CleanyImagePlaceholder();
}

Widget _buildError(
  BuildContext context,
  Object error,
  Widget Function(BuildContext context, Object error)? builder,
) {
  if (builder != null) return builder(context, error);
  return const CleanyImagePlaceholder(pulse: false);
}

/// What a network picture shows until it arrives (owner, 19 Nov): the
/// warm paper fill with the Cleany wordmark, faint, gently breathing while
/// it loads; still if the picture failed. The picture then fades in over
/// it. Too small a box (an avatar, a thumbnail) shows the fill only.
class CleanyImagePlaceholder extends StatefulWidget {
  const CleanyImagePlaceholder({super.key, this.pulse = true});

  /// Breathes while loading; a failed picture keeps it still.
  final bool pulse;

  @override
  State<CleanyImagePlaceholder> createState() => _CleanyImagePlaceholderState();
}

class _CleanyImagePlaceholderState extends State<CleanyImagePlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = widget.pulse && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!animate) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: CustomColors.paper3,
    child: LayoutBuilder(
      builder: (context, box) {
        final side = [
          if (box.maxWidth.isFinite) box.maxWidth,
          if (box.maxHeight.isFinite) box.maxHeight,
        ];
        final shortest = side.isEmpty
            ? 0.0
            : side.reduce((a, b) => a < b ? a : b);
        if (shortest < 56) return const SizedBox.expand();
        final h = (shortest * 0.16).clamp(12.0, 40.0);
        return Center(
          child: ExcludeSemantics(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, child) => Opacity(
                opacity: 0.16 + 0.10 * Curves.easeInOut.transform(_c.value),
                child: child,
              ),
              child: Logo(height: h, tone: LogoTone.ink),
            ),
          ),
        );
      },
    ),
  );
}
