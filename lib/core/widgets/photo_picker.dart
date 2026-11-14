import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import 'icons.dart';
import 'media.dart';

const _itemR = BorderRadius.all(Radius.circular(14));

/// The prototype's `PhotoPicker`: camera or library, up to [max] photos,
/// resized before upload (`shrinkImage`: 1000px longest side, 74%).
/// [value] is local file paths.
class PhotoPicker extends StatefulWidget {
  const PhotoPicker({
    super.key,
    this.value = const [],
    required this.onChanged,
    this.max = 4,
  });

  final List<String> value;
  final ValueChanged<List<String>> onChanged;
  final int max;

  @override
  State<PhotoPicker> createState() => _PhotoPickerState();
}

class _PhotoPickerState extends State<PhotoPicker> {
  bool _busy = false;
  final _picker = ImagePicker();

  Future<void> _take() => _run(() async {
    final x = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 74,
    );
    return x == null ? <XFile>[] : [x];
  });

  Future<void> _choose() => _run(() async {
    final left = widget.max - widget.value.length;
    if (left <= 1) {
      final x = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 74,
      );
      return x == null ? <XFile>[] : [x];
    }
    return _picker.pickMultiImage(
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 74,
      limit: left,
    );
  });

  Future<void> _run(Future<List<XFile>> Function() pick) async {
    setState(() => _busy = true);
    try {
      final files = await pick();
      if (!mounted || files.isEmpty) return;
      widget.onChanged(
        [
          ...widget.value,
          ...files.map((f) => f.path),
        ].take(widget.max).toList(),
      );
    } catch (_) {
      // No permission, or the picker was dismissed: nothing to add.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final value = widget.value;
    final left = widget.max - value.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (value.isNotEmpty || _busy) ...[
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: [
              for (var i = 0; i < value.length; i++)
                FadeUp(
                  key: ValueKey(value[i]),
                  duration: const Duration(milliseconds: 300),
                  child: _Item(
                    path: value[i],
                    removeLabel: l.removePhoto,
                    onRemove: () => widget.onChanged([
                      for (var j = 0; j < value.length; j++)
                        if (j != i) value[j],
                    ]),
                  ),
                ),
              if (_busy)
                const CssBox(
                  color: CustomColors.paper2,
                  radius: _itemR,
                  shadows: [CssShadow.line(CustomColors.line)],
                  alignment: Alignment.center,
                  child: Spinner(size: 22),
                ),
            ],
          ),
          Gaps.y10,
        ],
        if (left > 0) ...[
          Row(
            children: [
              Expanded(
                child: _PickButton(
                  icon: AppIcon.camera,
                  label: l.takePhoto,
                  onTap: _busy ? null : _take,
                ),
              ),
              Gaps.x8,
              Expanded(
                child: _PickButton(
                  icon: AppIcon.image,
                  label: l.choosePhotos,
                  onTap: _busy ? null : _choose,
                ),
              ),
            ],
          ),
          Gaps.y10,
        ],
        Text(
          value.isNotEmpty
              ? l.photosCount(value.length, widget.max)
              : l.photosHint(widget.max),
          style: type.bodyFont(
            size: 12.5,
            height: 1.45,
            color: CustomColors.ink3,
          ),
        ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.path,
    required this.removeLabel,
    required this.onRemove,
  });

  final String path;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.paper2,
    radius: _itemR,
    shadows: const [CssShadow.line(CustomColors.line)],
    clip: true,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.file(File(path), fit: BoxFit.cover),
        PositionedDirectional(
          top: 5,
          end: 5,
          child: Semantics(
            button: true,
            label: removeLabel,
            child: GestureDetector(
              onTap: onRemove,
              child: const Glass(
                blur: 6,
                radius: BorderRadius.all(Radius.circular(13)),
                child: CssBox(
                  width: 26,
                  height: 26,
                  color: Color(0x9E17120E),
                  alignment: Alignment.center,
                  child: Ic(AppIcon.close, size: 14, color: CustomColors.white),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _PickButton extends StatefulWidget {
  const _PickButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback? onTap;

  @override
  State<_PickButton> createState() => _PickButtonState();
}

class _PickButtonState extends State<_PickButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Opacity(
      opacity: widget.onTap == null ? 0.5 : 1,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: CustomPaint(
          foregroundPainter: const _DashedBorder(),
          child: CssBox(
            height: 52,
            color: _down ? CustomColors.paper2 : CustomColors.card,
            radius: const BorderRadius.all(Radius.circular(Radii.md)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Ic(widget.icon, size: 21, color: CustomColors.goldInk),
                Gaps.x8,
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    style: type.bodyFont(
                      size: 14,
                      weight: 600,
                      height: type.baseHeight,
                      color: CustomColors.ink2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `border: 1.5px dashed`.
class _DashedBorder extends CustomPainter {
  const _DashedBorder();

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.75),
      const Radius.circular(Radii.md - 0.75),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = CustomColors.line2;
    final metric = (Path()..addRRect(rrect)).computeMetrics().first;
    const dash = 4.5, gap = 3.0;
    for (double d = 0; d < metric.length; d += dash + gap) {
      canvas.drawPath(metric.extractPath(d, d + dash), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => false;
}

/// The prototype's `PhotoGrid`: photos of a request, opening full size.
/// [photos] are paths, URLs or prototype image names.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({super.key, this.photos = const [], this.images = const []});

  final List<String> photos;

  /// Images that aren't a path or a link (a private file of the API).
  final List<ImageProvider> images;

  ImageProvider _provider(String src) => src.startsWith('http')
      ? NetworkImage(src)
      : src.startsWith('/')
      ? FileImage(File(src))
      : AssetImage(src.contains('/') ? src : 'assets/images/$src.webp');

  static Widget _broken(BuildContext context, Object error, StackTrace? st) =>
      const Center(
        child: Ic(AppIcon.image, size: 22, color: CustomColors.ink4),
      );

  void _open(BuildContext context, ImageProvider image) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: const Color(0xEB0F0B08),
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation, secondary) => FadeTransition(
          opacity: animation.drive(CurveTween(curve: Motion.ease)),
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(20),
              color: const Color(0x00000000),
              alignment: Alignment.center,
              child: ClipRRect(
                borderRadius: _itemR,
                child: Image(image: image, errorBuilder: _broken),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = [for (final p in photos) _provider(p), ...images];
    if (all.isEmpty) return const SizedBox.shrink();
    final one = all.length == 1;
    Widget tile(ImageProvider image) => GestureDetector(
      onTap: () => _open(context, image),
      child: CssBox(
        color: CustomColors.paper2,
        radius: _itemR,
        shadows: const [CssShadow.line(CustomColors.line)],
        clip: true,
        child: Image(image: image, fit: BoxFit.cover, errorBuilder: _broken),
      ),
    );
    return one
        ? AspectRatio(aspectRatio: 16 / 10, child: tile(all.first))
        : GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: [for (final p in all) tile(p)],
          );
  }
}
