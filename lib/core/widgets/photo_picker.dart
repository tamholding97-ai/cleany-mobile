import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../extensions/context_extensions.dart';
import '../theme/css_paint.dart';
import '../theme/custom_colors.dart';
import '../theme/design_tokens.dart';
import '../utils/photo_convert.dart';
import 'app_image.dart';
import 'icons.dart';
import 'media.dart';
import 'sheets.dart';
import 'surfaces.dart';
import 'toast.dart';

const _itemR = BorderRadius.all(Radius.circular(14));

/// Where a new photo comes from (the "+" box's sheet). Photos only:
/// the owner decided customers don't send videos.
enum MediaSource { camera, gallery }

/// The "+" box's sheet: Camera or Gallery.
Future<MediaSource?> showMediaSourceSheet(BuildContext context) {
  final l = context.l10n;
  return showSheet<MediaSource>(
    context,
    label: l.mediaAddT,
    builder: (ctx, close) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.mediaAddT, onClose: () => close()),
        SheetBody(
          children: [
            AppGroup(
              children: [
                AppRow(
                  icon: AppIcon.camera,
                  title: l.mediaCamera,
                  chevron: true,
                  onTap: () => close(MediaSource.camera),
                ),
                AppRow(
                  icon: AppIcon.image,
                  title: l.mediaGallery,
                  chevron: true,
                  onTap: () => close(MediaSource.gallery),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

/// Square boxes, four to a row: the items picked, then one "+" box while
/// there's room for more ([canAdd]); empty, the "+" box alone, centred.
/// Under them, "N of max".
class PickBoxes extends StatelessWidget {
  const PickBoxes({
    super.key,
    required this.items,
    required this.canAdd,
    required this.onAdd,
    required this.counter,
    this.busy = false,
  });

  final List<Widget> items;
  final bool canAdd, busy;
  final VoidCallback onAdd;

  /// "2 of 4", or a hint while empty.
  final String counter;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final side = (c.maxWidth - 24) / 4;
            Widget box(Widget child) =>
                SizedBox(width: side, height: side, child: child);
            final add = box(_AddBox(onTap: busy ? null : onAdd));
            if (items.isEmpty && !busy) return Center(child: add);
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final x in items) box(x),
                if (busy)
                  box(
                    const CssBox(
                      color: CustomColors.paper2,
                      radius: _itemR,
                      shadows: [CssShadow.line(CustomColors.line)],
                      alignment: Alignment.center,
                      child: Spinner(size: 22),
                    ),
                  )
                else if (canAdd)
                  add,
              ],
            );
          },
        ),
        Gaps.y10,
        Text(
          counter,
          textAlign: TextAlign.center,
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

/// The dashed "+" box.
class _AddBox extends StatefulWidget {
  const _AddBox({required this.onTap});

  final VoidCallback? onTap;

  @override
  State<_AddBox> createState() => _AddBoxState();
}

class _AddBoxState extends State<_AddBox> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.mediaAddT,
    child: Opacity(
      opacity: widget.onTap == null ? 0.5 : 1,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: CustomPaint(
          foregroundPainter: const _DashedBorder(),
          child: CssBox(
            color: _down ? CustomColors.paper2 : CustomColors.card,
            radius: const BorderRadius.all(Radius.circular(Radii.md)),
            alignment: Alignment.center,
            child: const Ic(
              AppIcon.plus,
              size: 26,
              color: CustomColors.goldInk,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A picked photo's box, with ✕ to remove it.
class PickedBox extends StatelessWidget {
  const PickedBox({
    super.key,
    required this.child,
    required this.removeLabel,
    required this.onRemove,
    this.dark = false,
  });

  final Widget child;
  final String removeLabel;
  final VoidCallback onRemove;
  final bool dark;

  @override
  Widget build(BuildContext context) => CssBox(
    color: dark ? CustomColors.night2 : CustomColors.paper2,
    radius: _itemR,
    shadows: const [CssShadow.line(CustomColors.line)],
    clip: true,
    child: Stack(
      fit: StackFit.expand,
      children: [
        child,
        // The remove button: 26 dp to see, 36 dp to tap (same place).
        PositionedDirectional(
          top: 0,
          end: 0,
          child: Semantics(
            button: true,
            label: removeLabel,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(5),
                child: Glass(
                  blur: 6,
                  radius: BorderRadius.all(Radius.circular(13)),
                  child: CssBox(
                    width: 26,
                    height: 26,
                    color: Color(0x9E17120E),
                    alignment: Alignment.center,
                    child: Ic(
                      AppIcon.close,
                      size: 14,
                      color: CustomColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Photos from the camera or the gallery, up to [max]: one "+" box opens
/// a sheet (Camera / Gallery); the gallery takes only what's left. Photos
/// are resized (1600 px, 78 %) and an iPhone's HEIC converted before
/// they're kept. [value] is local file paths.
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

  int get _left => widget.max - widget.value.length;

  Future<void> _add() async {
    final source = await showMediaSourceSheet(context);
    if (!mounted || source == null) return;
    await _run(
      () async => source == MediaSource.camera
          ? [
              ?await _picker.pickImage(
                source: ImageSource.camera,
                maxWidth: kPhotoMaxSide.toDouble(),
                maxHeight: kPhotoMaxSide.toDouble(),
                imageQuality: kPhotoQuality,
              ),
            ]
          : _left <= 1
          ? [
              ?await _picker.pickImage(
                source: ImageSource.gallery,
                maxWidth: kPhotoMaxSide.toDouble(),
                maxHeight: kPhotoMaxSide.toDouble(),
                imageQuality: kPhotoQuality,
              ),
            ]
          : await _picker.pickMultiImage(
              maxWidth: kPhotoMaxSide.toDouble(),
              maxHeight: kPhotoMaxSide.toDouble(),
              imageQuality: kPhotoQuality,
              limit: _left,
            ),
    );
  }

  Future<void> _run(Future<List<XFile>> Function() pick) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final files = await pick();
      if (!mounted || files.isEmpty) return;
      // A gallery that ignores the limit: only what's left, and say so.
      if (files.length > _left) {
        AppToast.show(l.mediaMaxReached(widget.max), icon: AppIcon.info);
      }
      final kept = <String>[];
      for (final f in files.take(_left)) {
        final ok = await photoForUpload(f);
        if (!mounted) return;
        if (ok == null) {
          AppToast.show(l.photoUnreadable, icon: AppIcon.warning);
          continue;
        }
        kept.add(ok.path);
      }
      if (kept.isEmpty) return;
      widget.onChanged([...widget.value, ...kept].take(widget.max).toList());
    } catch (_) {
      // No permission, or the picker was dismissed: nothing to add.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final value = widget.value;
    return PickBoxes(
      busy: _busy,
      canAdd: _left > 0,
      onAdd: _add,
      counter: value.isNotEmpty
          ? l.mediaCount(value.length, widget.max)
          : l.photosHint(widget.max),
      items: [
        for (var i = 0; i < value.length; i++)
          FadeUp(
            key: ValueKey(value[i]),
            duration: const Duration(milliseconds: 300),
            child: PickedBox(
              removeLabel: l.removePhoto,
              onRemove: () => widget.onChanged([
                for (var j = 0; j < value.length; j++)
                  if (j != i) value[j],
              ]),
              child: Image.file(File(value[i]), fit: BoxFit.cover),
            ),
          ),
      ],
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

  /// Draws one photo at [fit]. A link goes through [AppImage] (the app's
  /// image cache, the Cleany placeholder and the fade-in); a file, an asset
  /// or a provider draws directly.
  static Widget Function(BoxFit fit) _fromSrc(String src) =>
      src.startsWith('http')
      ? (fit) => AppImage(src, fit: fit)
      : _fromProvider(
          src.startsWith('/')
              ? FileImage(File(src))
              : AssetImage(src.contains('/') ? src : 'assets/images/$src.webp'),
        );

  static Widget Function(BoxFit fit) _fromProvider(ImageProvider image) =>
      (fit) => Image(image: image, fit: fit, errorBuilder: _broken);

  static Widget _broken(BuildContext context, Object error, StackTrace? st) =>
      const Center(
        child: Ic(AppIcon.image, size: 22, color: CustomColors.ink4),
      );

  void _open(BuildContext context, Widget Function(BoxFit fit) image) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: const Color(0xEB0F0B08),
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation, secondary) => FadeTransition(
          opacity: animation.drive(CurveTween(curve: Motion.ease)),
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    color: const Color(0x00000000),
                    alignment: Alignment.center,
                    child: ClipRRect(
                      borderRadius: _itemR,
                      child: image(BoxFit.contain),
                    ),
                  ),
                ),
              ),
              const _ViewerClose(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = [
      for (final p in photos) _fromSrc(p),
      for (final i in images) _fromProvider(i),
    ];
    if (all.isEmpty) return const SizedBox.shrink();
    final one = all.length == 1;
    Widget tile(Widget Function(BoxFit fit) image) => GestureDetector(
      onTap: () => _open(context, image),
      child: CssBox(
        color: CustomColors.paper2,
        radius: _itemR,
        shadows: const [CssShadow.line(CustomColors.line)],
        clip: true,
        child: image(BoxFit.cover),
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

/// The viewer's close button, top end, under the status bar.
class _ViewerClose extends StatelessWidget {
  const _ViewerClose();

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: 0,
    end: 0,
    child: SafeArea(
      child: Semantics(
        button: true,
        label: context.l10n.close,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: const Padding(
            padding: EdgeInsets.all(14),
            child: Glass(
              blur: 6,
              radius: BorderRadius.all(Radius.circular(20)),
              child: CssBox(
                width: 40,
                height: 40,
                color: Color(0x9E17120E),
                alignment: Alignment.center,
                child: Ic(AppIcon.close, size: 18, color: CustomColors.white),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
