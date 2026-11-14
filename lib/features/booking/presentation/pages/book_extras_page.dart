import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:image_picker/image_picker.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/toast.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import '../widgets/form_parts.dart';
import '../widgets/photo_convert.dart';
import 'book_schedule_page.dart' show DashedPress;

const _mb = 1048576;

String _sizeText(int n) => n >= _mb
    ? '${(n / _mb).toStringAsFixed(1)} MB'
    : '${(n / 1024).round().clamp(1, 1 << 30)} KB';

/// Photos and videos of the place or the problem.
class AttachPicker extends StatefulWidget {
  const AttachPicker({super.key, required this.value, required this.onChanged});

  final List<BookingAttachment> value;
  final ValueChanged<List<BookingAttachment>> onChanged;

  @override
  State<AttachPicker> createState() => _AttachPickerState();
}

class _AttachPickerState extends State<AttachPicker> {
  final _picker = ImagePicker();
  var _busy = false;

  int get _limit => BK.limit('files') ?? 0;
  int get _left => _limit - widget.value.length;
  int get _used => widget.value.fold(0, (s, a) => s + a.size);

  /// Room left in the total (`total_mb`), or null without a limit.
  bool _fits(int size) {
    final total = BK.limit('total_mb');
    if (total == null || _used + size <= total * _mb) return true;
    AppToast.show(context.l10n.bfFilesBig(total), icon: AppIcon.warning);
    return false;
  }

  /// Photos come from the picker resized; any that isn't a JPG, PNG or
  /// WebP (an iPhone's HEIC) is turned into PNG before it's kept.
  Future<void> _images(Future<List<XFile>> Function() pick) async {
    setState(() => _busy = true);
    try {
      final files = await pick();
      if (!mounted || files.isEmpty) return;
      final limitMb = BK.limit('image_mb');
      final added = <BookingAttachment>[];
      for (final picked in files.take(_left)) {
        // HEIC / HEIF (an iPhone's) the server can't read: made PNG here.
        final f = await photoForUpload(picked);
        if (!mounted) return;
        if (f == null) {
          AppToast.show(context.l10n.photoUnreadable, icon: AppIcon.warning);
          continue;
        }
        final size = await f.length();
        if (!mounted) return;
        if (limitMb != null && size > limitMb * _mb) {
          AppToast.show(
            context.l10n.bfImageBig(limitMb),
            icon: AppIcon.warning,
          );
          continue;
        }
        if (!_fits(size + added.fold<int>(0, (s, a) => s + a.size))) break;
        added.add(
          BookingAttachment(
            kind: 'image',
            name: f.name.isNotEmpty ? f.name : f.path.split('/').last,
            path: f.path,
            size: size,
          ),
        );
      }
      if (added.isEmpty) return;
      widget.onChanged([...widget.value, ...added].take(_limit).toList());
    } catch (_) {
      // Permission refused or the picker closed: nothing to add.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _camera() => _images(() async {
    final x = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 74,
    );
    return x == null ? <XFile>[] : [x];
  });

  Future<void> _library() => _images(() async {
    if (_left <= 1) {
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
      limit: _left,
    );
  });

  Future<void> _video() async {
    final l = context.l10n;
    final limit = BK.limit('video_mb') ?? 0;
    setState(() => _busy = true);
    try {
      final x = await _picker.pickVideo(source: ImageSource.gallery);
      if (!mounted || x == null) return;
      final size = await x.length();
      if (!mounted) return;
      if (size > limit * _mb) {
        AppToast.show(l.bfVideoBig(limit), icon: AppIcon.warning);
        return;
      }
      if (!_fits(size)) return;
      widget.onChanged(
        [
          ...widget.value,
          BookingAttachment(
            kind: 'video',
            name: x.name,
            path: x.path,
            size: size,
          ),
        ].take(_limit).toList(),
      );
    } catch (_) {
      // Permission refused or the picker closed: nothing to add.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final value = widget.value;
    final videoMb = BK.limit('video_mb') ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (value.isNotEmpty || _busy) ...[
          LayoutBuilder(
            builder: (context, c) {
              final side = (c.maxWidth - 24) / 4;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < value.length; i++)
                    SizedBox(
                      width: side,
                      height: side,
                      child: _Item(
                        item: value[i],
                        onRemove: () =>
                            widget.onChanged([...value]..removeAt(i)),
                      ),
                    ),
                  if (_busy)
                    SizedBox(
                      width: side,
                      height: side,
                      child: const CssBox(
                        color: CustomColors.paper2,
                        radius: BorderRadius.all(Radius.circular(14)),
                        shadows: [CssShadow.line(CustomColors.line)],
                        alignment: Alignment.center,
                        child: Spinner(size: 22),
                      ),
                    ),
                ],
              );
            },
          ),
          Gaps.y10,
        ],
        if (_left > 0) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _PickBtn(
                    icon: AppIcon.camera,
                    label: l.takePhoto,
                    onTap: _busy ? null : _camera,
                  ),
                ),
                Gaps.x8,
                Expanded(
                  child: _PickBtn(
                    icon: AppIcon.image,
                    label: l.choosePhotos,
                    onTap: _busy ? null : _library,
                  ),
                ),
                Gaps.x8,
                Expanded(
                  child: _PickBtn(
                    icon: AppIcon.video,
                    label: l.bfAttachVideo,
                    onTap: _busy ? null : _video,
                  ),
                ),
              ],
            ),
          ),
          Gaps.y10,
        ],
        Text(
          value.isNotEmpty
              ? l.bfAttachCount(value.length, _limit)
              : l.bfAttachHint(_limit, videoMb),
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

class _PickBtn extends StatelessWidget {
  const _PickBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: DashedPress(
        radius: 16,
        background: CustomColors.card,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Ic(icon, size: 20, color: CustomColors.goldInk),
                Gaps.y4,
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: type.bodyFont(
                    size: 12.5,
                    weight: 600,
                    height: 1.25,
                    color: CustomColors.ink2,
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

class _Item extends StatelessWidget {
  const _Item({required this.item, required this.onRemove});

  final BookingAttachment item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final video = item.kind == 'video';
    final l = context.l10n;
    final type = context.type;
    return CssBox(
      color: video ? CustomColors.night2 : CustomColors.paper2,
      radius: const BorderRadius.all(Radius.circular(14)),
      shadows: const [CssShadow.line(CustomColors.line)],
      clip: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (video)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: CssLinearGradient(
                  angle: 150,
                  colors: [Color(0xFF4A3824), Color(0xFF17120E)],
                  stops: [0, 1],
                ),
              ),
            )
          else if (item.path != null)
            Image.file(File(item.path!), fit: BoxFit.cover),
          if (video)
            PositionedDirectional(
              start: 6,
              bottom: 6,
              child: CssBox(
                height: 20,
                color: const Color(0xA817120E),
                radius: const BorderRadius.all(Radius.circular(Radii.pill)),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Ic(AppIcon.play, size: 11, color: CustomColors.white),
                    const SizedBox(width: 3),
                    Text(
                      _sizeText(item.size),
                      style: type.bodyFont(
                        size: 10.5,
                        weight: 650,
                        height: type.baseHeight,
                        color: CustomColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          PositionedDirectional(
            top: 5,
            end: 5,
            child: PressScale(
              scale: 0.92,
              haptic: false,
              semanticLabel: l.removePhoto,
              onTap: onRemove,
              child: const CssBox(
                width: 26,
                height: 26,
                color: Color(0x9E17120E),
                radius: BorderRadius.all(Radius.circular(13)),
                alignment: Alignment.center,
                child: Ic(AppIcon.close, size: 14, color: CustomColors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Step 05: additional requirements.
class BookExtrasPage extends ConsumerStatefulWidget {
  const BookExtrasPage({super.key});

  @override
  ConsumerState<BookExtrasPage> createState() => _BookExtrasPageState();
}

class _BookExtrasPageState extends ConsumerState<BookExtrasPage>
    with StepChecks {
  @override
  Widget build(BuildContext context) {
    final d = ref.watch(bookingDraftProvider);
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) => _build(context, d),
    );
  }

  Widget _build(BuildContext context, BookingDraft d) {
    final l = context.l10n;
    final lang = context.lang;
    final fmt = context.fmt;
    final p = d.p;
    final fam = familyOf(p);
    String fl(String k, [String? part]) =>
        BK.fieldLabel(k, lang, fam, BK.get(p, 'property_type'), part);
    final fields = BK.fields('extras', p);
    // Photos and videos go up right after the request
    // (`POST /bookings/{id}/files`).
    bool has(String k) => fields.any((f) => f.k == k);
    KitEstimate? auto;
    if (fam == 'cleaning') {
      final copy = clonePayload(p);
      BK.set(copy, 'workers', 'auto');
      auto = BK.estimate(copy);
    }
    final instructions = '${BK.get(p, 'instructions') ?? ''}';
    final cleany = Catalog.isCleany(d.providerId);
    final workers = '${BK.get(p, 'workers') ?? 'auto'}';
    return FormShell(
      n: 5,
      onNext: () {
        if (check('extras')) context.pushTo(AppRoutes.bookReview);
      },
      children: [
        if (has('instructions'))
          BfSection(
            child: Field(
              label: fl('instructions'),
              optional: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (fam == 'cleaning') ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in requestChips)
                          BfChip(
                            small: true,
                            label: fmt.l(c),
                            on: instructions.contains(fmt.l(c)),
                            onTap: () => d.setP(
                              'instructions',
                              toggleChipText(instructions, fmt.l(c)),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                  ],
                  BoundArea(
                    value: instructions,
                    onChanged: (v) => d.setP('instructions', v),
                    rows: 3,
                    maxLength: BK.limit('instructions'),
                    placeholder: fl('instructions', 'ph'),
                  ),
                ],
              ),
            ),
          ),
        if (has('equipment'))
          BfSection.stack(
            gap: 8,
            children: [
              BfLabel(fl('equipment')),
              DuoRow(
                children: [
                  for (final o in BK.opts('provider'))
                    DuoCard(
                      on: BK.get(p, 'equipment') == o['k'],
                      onTap: () => d.setP('equipment', o['k']),
                      icon: o['k'] == 'cleany' ? AppIcon.toolbox : AppIcon.home,
                      // A partner company's team brings it, not Cleany.
                      title: o['k'] == 'cleany' && !cleany
                          ? l.bfTeamBringsIt
                          : BK.L(o, lang),
                    ),
                ],
              ),
              ErrLine(E('equipment')),
            ],
          ),
        if (has('materials'))
          BfSection.stack(
            gap: 8,
            children: [
              BfLabel(fl('materials')),
              DuoRow(
                children: [
                  for (final o in BK.opts('materials'))
                    DuoCard(
                      on: BK.get(p, 'materials') == o['k'],
                      onTap: () => d.setP('materials', o['k']),
                      icon: o['k'] == 'cleany' ? AppIcon.spray : AppIcon.home,
                      title: o['k'] == 'cleany' && !cleany
                          ? l.bfTeamBringsThem
                          : BK.L(o, lang),
                      // The company's own price (the API's), else the
                      // kit's demo rate; neither: no price line.
                      sub: o['k'] == 'cleany'
                          ? switch (ref
                                    .watch(bookingDataProvider)
                                    ?.catalog
                                    .companyById(d.providerId)
                                    .materialsRate ??
                                BK.materialsRate) {
                              final rate? => BK.fill(BK.L(o, lang, 'sub'), {
                                'rate': rate,
                              }),
                              null => null,
                            }
                          : null,
                    ),
                ],
              ),
              ErrLine(E('materials')),
            ],
          ),
        if (has('workers'))
          BfSection.stack(
            gap: 8,
            children: [
              BfLabel(
                fl('workers'),
                req: false,
                sub: auto != null && auto.quote == null && auto.workers != 0
                    ? l.bfWorkersRec(auto.workers)
                    : fl('workers', 'hint'),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in BK.opts('workers'))
                    BfChip(
                      on: workers == o['k'],
                      icon: o['k'] == 'auto' ? AppIcon.sparkle : null,
                      label: BK.L(o, lang),
                      onTap: () => d.setP('workers', o['k']),
                    ),
                ],
              ),
            ],
          ),
        if (has('attachments'))
          BfSection.stack(
            gap: 8,
            children: [
              BfLabel(fl('attachments'), req: false),
              TinyMuted(
                fl('attachments', 'hint'),
                margin: const EdgeInsets.fromLTRB(2, 0, 2, 2),
                pull: 6,
              ),
              AttachPicker(
                value: d.attachments,
                onChanged: (a) => d.update((x) => x.attachments = a),
              ),
            ],
          ),
      ],
    );
  }
}
