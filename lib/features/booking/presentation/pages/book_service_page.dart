import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/toast.dart';
import '../../../catalog/domain/entities/catalog.dart';
import '../widgets/visit_text.dart';
import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import '../widgets/form_parts.dart';

/// Step 02: the service.
class BookServicePage extends ConsumerStatefulWidget {
  const BookServicePage({super.key});

  @override
  ConsumerState<BookServicePage> createState() => _BookServicePageState();
}

class _BookServicePageState extends ConsumerState<BookServicePage>
    with StepChecks {
  void _pickCat(String k) {
    Haptics.select();
    setState(() => errs = const {});
    draft.patch((x) {
      x['service'] = <String, dynamic>{
        'category': k,
        'types': <dynamic>[],
        'problem_location': <dynamic>[],
        'required_services': <dynamic>[],
      };
    });
  }

  void _clearCat() => draft.patch((x) {
    x['service'] = <String, dynamic>{
      'category': null,
      'types': <dynamic>[],
      'problem_location': <dynamic>[],
      'required_services': <dynamic>[],
    };
  });

  void _toggleType(String k, List<String> sel) {
    final max = BK.maxTypes;
    if (max != null && !sel.contains(k) && sel.length >= max) {
      AppToast.show(context.l10n.bfTypesMax(max), icon: AppIcon.info);
      return;
    }
    Haptics.select();
    draft.patch((x) {
      (x['service'] as Map)['types'] = sel.contains(k)
          ? <dynamic>[...sel.where((y) => y != k)]
          : <dynamic>[...sel, k];
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(bookingDataProvider);
    final d = ref.watch(bookingDraftProvider);
    if (data == null) return const FormShellSkeleton(n: 2);
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) => _build(context, data.catalog, d),
    );
  }

  Widget _build(BuildContext context, Catalog catalog, BookingDraft d) {
    final l = context.l10n;
    final lang = context.lang;
    final p = d.p;
    final pid = d.providerId;
    final catKey = BK.get(p, 'category') as String?;
    final c = BK.cat(catKey);
    final fam = familyOf(p);
    String fl(String k, [String? part]) =>
        BK.fieldLabel(k, lang, fam, BK.get(p, 'property_type'), part);
    final fields = c != null
        ? BK.fields('service', p)
        : const <({String k, bool req})>[];
    bool has(String k) => fields.any((f) => f.k == k);
    bool req(String k) => fields.any((f) => f.k == k && f.req);
    final offered = catalog.coTypes(pid).toSet();
    final sel = BK.typesIn(p);
    final max = BK.maxTypes;
    return FormShell(
      n: 2,
      onNext: () {
        if (c == null) {
          AppToast.show(l.bfPickCat, icon: AppIcon.info);
        } else if (check('service')) {
          context.pushTo(AppRoutes.bookProperty);
        }
      },
      children: c == null
          ? _picker(catalog, pid)
          : [
              _Chosen(
                category: catKey!,
                label: fl('category'),
                name: kitCatName(context, catalog, catKey),
                family: BK.familyLabel(fam, lang),
                changeLabel: l.bfCatChange,
                onChange: _clearCat,
              ),
              BfSection.stack(
                gap: 8,
                children: [
                  BfLabel(
                    fl('types'),
                    sub: max != null ? l.bfTypesMax(max) : null,
                  ),
                  TinyMuted(
                    fam == 'cleaning' ? l.bfTypesMulti : l.bfTypesMultiQ,
                    margin: const EdgeInsets.fromLTRB(2, 0, 2, 4),
                    pull: 6,
                  ),
                  for (final ty in BK.typesOf(c))
                    if (offered.contains(ty['k']))
                      _TypeRow(
                        icon: catalog.typeIcon(ty['k'] as String),
                        title: kitTypeName(context, catalog, ty['k'] as String),
                        sub: () {
                          final rate = catalog.typeRate(pid, ty['k'] as String);
                          return rate != null
                              ? l.bfRate(context.fmt.money(rate))
                              : l.bfByQuote;
                        }(),
                        on: sel.contains(ty['k']),
                        onTap: () => _toggleType(ty['k'] as String, sel),
                      ),
                  ErrLine(E('types')),
                ],
              ),
              if (has('description'))
                BfSection(
                  child: ErrMark(
                    active: E('description') != null,
                    child: Field(
                      label: fl('description'),
                      required: req('description'),
                      optional: !req('description'),
                      error: E('description'),
                      child: BoundArea(
                        value: '${BK.get(p, 'description') ?? ''}',
                        onChanged: (v) => d.setP('description', v),
                        rows: 4,
                        // api_rem C79: no limit from the API yet.
                        maxLength: BK.limit('description'),
                        placeholder: fl('description', 'ph'),
                        error: E('description') != null,
                      ),
                    ),
                  ),
                ),
              if (has('started'))
                _chipSection(
                  fl('started'),
                  'started',
                  BK.get(p, 'started'),
                  (v) => d.setP('started', v),
                  E('started'),
                ),
              if (has('problem_location'))
                _chipSection(
                  fl('problem_location'),
                  'problem_location',
                  BK.get(p, 'problem_location'),
                  (v) => d.setP('problem_location', v),
                  E('problem_location'),
                  multi: true,
                  sub: fl('problem_location', 'hint'),
                ),
              if (has('urgency'))
                BfSection.stack(
                  gap: 8,
                  children: [
                    BfLabel(fl('urgency')),
                    for (final o in BK.opts('urgency'))
                      RadioCard(
                        on: BK.get(p, 'urgency') == o['k'],
                        onTap: () => d.setP('urgency', o['k']),
                        icon: o['k'] == 'urgent'
                            ? AppIcon.siren
                            : o['k'] == 'soon'
                            ? AppIcon.clock
                            : AppIcon.calendar,
                        title: BK.L(o, lang),
                        sub: BK.L(o, lang, 'sub'),
                      ),
                    ErrLine(E('urgency')),
                  ],
                ),
              if (has('required_services'))
                _chipSection(
                  fl('required_services'),
                  'required_services',
                  BK.get(p, 'required_services'),
                  (v) => d.setP('required_services', v),
                  E('required_services'),
                  multi: true,
                  sub: fl('required_services', 'hint'),
                ),
              if (has('contract'))
                BfSection.stack(
                  gap: 8,
                  children: [
                    BfLabel(fl('contract')),
                    Seg<String>(
                      value: '${BK.get(p, 'contract') ?? ''}',
                      onChanged: (v) => d.setP('contract', v),
                      options: [
                        for (final o in BK.opts('contract'))
                          SegOption(
                            value: o['k'] as String,
                            label: BK.L(o, lang),
                          ),
                      ],
                    ),
                    ErrLine(E('contract')),
                  ],
                ),
            ],
    );
  }

  Widget _chipSection(
    String label,
    String list,
    Object? value,
    ValueChanged<Object?> onChanged,
    String? error, {
    bool multi = false,
    String? sub,
  }) => BfSection.stack(
    gap: 8,
    children: [
      BfLabel(label, sub: sub),
      OptChips(list: list, value: value, onChanged: onChanged, multi: multi),
      ErrLine(error),
    ],
  );

  List<Widget> _picker(Catalog catalog, String pid) {
    final cats = catalog.coCats(pid);
    final l = context.l10n;
    final groups = <(String, List<dynamic>)>[
      (l.bfGrpCleaning, cats.where((c) => c.family == 'cleaning').toList()),
      (
        l.bfGrpMaint,
        cats
            .where((c) => c.family == 'maintenance' || c.family == 'repair')
            .toList(),
      ),
      (
        l.bfGrpMore,
        cats
            .where((c) => c.family == 'facility' || c.family == 'other')
            .toList(),
      ),
    ].where((g) => g.$2.isNotEmpty).toList();
    return [
      BfLabel(l.bfPickCat),
      for (final g in groups)
        BfSection.stack(
          gap: 10,
          children: [
            GroupLabelFlush(g.$1),
            for (var r = 0; r < g.$2.length; r += 2)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _tile(g.$2, r, catalog, pid)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: r + 1 < g.$2.length
                          ? _tile(g.$2, r + 1, catalog, pid)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
          ],
        ),
    ];
  }

  Widget _tile(List<dynamic> list, int i, Catalog catalog, String pid) {
    final c = list[i];
    final k = c.k as String;
    final family = c.family as String;
    final from = family == 'cleaning' ? catalog.catFrom(k, pid) : null;
    final l = context.l10n;
    final raw = BK.cat(k)!;
    return _CatCard(
      category: k,
      name: BK.L(raw, context.lang),
      desc: BK.L(raw, context.lang, 'd'),
      price: from != null
          ? l.bfRateFrom(context.fmt.money(from))
          : family == 'cleaning'
          ? l.bfByQuote
          : quoteFlowText(context, l.bfQuoteFree),
      delay: i * 40,
      onTap: () => _pickCat(k),
    );
  }
}

/// `.group-label` with no margin of its own (`style={{margin: 0}}`).
class GroupLabelFlush extends StatelessWidget {
  const GroupLabelFlush(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(context.type.upper(text), style: context.type.groupLabel);
}

class _CatCard extends StatelessWidget {
  const _CatCard({
    required this.category,
    required this.name,
    required this.desc,
    required this.price,
    required this.delay,
    required this.onTap,
  });

  final String category, name, desc, price;
  final int delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return FadeUp(
      duration: const Duration(milliseconds: 450),
      delay: Duration(milliseconds: delay),
      child: PressScale(
        scale: 0.975,
        onTap: onTap,
        child: CssBox(
          color: CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(20)),
          shadows: [...Shadows.sh1, const CssShadow.line(CustomColors.line)],
          clip: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CatPicture(category: category, height: 88, iconSize: 30),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: type.bodyFont(
                          size: 14.5,
                          weight: 650,
                          height: 1.25,
                          color: CustomColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        desc,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.bodyFont(
                          size: 12,
                          height: 1.35,
                          color: CustomColors.ink3,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: 7),
                      Text(
                        price,
                        style: type.bodyFont(
                          size: 12,
                          weight: 650,
                          height: type.baseHeight,
                          color: CustomColors.goldInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chosen extends StatelessWidget {
  const _Chosen({
    required this.category,
    required this.label,
    required this.name,
    required this.family,
    required this.changeLabel,
    required this.onChange,
  });

  final String category, label, name, family, changeLabel;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final tint = Color(catLookOf(context, category)?.tint ?? 0xFFB38446);
    return BfSection(
      child: CssBox(
        color: Color.lerp(CustomColors.card, tint, 0.07),
        radius: const BorderRadius.all(Radius.circular(22)),
        shadows: [...Shadows.sh1, CssShadow.line(tint.withValues(alpha: 0.22))],
        padding: const EdgeInsets.fromLTRB(13, 13, 15, 13),
        child: Row(
          children: [
            CatPicture(
              category: category,
              width: 60,
              height: 60,
              iconSize: 24,
              radius: const BorderRadius.all(Radius.circular(17)),
            ),
            Gaps.x14,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: type.tiny.copyWith(color: CustomColors.ink3),
                  ),
                  Text(name, style: type.h3.size(18)),
                  Text(
                    family,
                    style: type.tiny.copyWith(color: CustomColors.ink3),
                  ),
                ],
              ),
            ),
            Gaps.x14,
            LinkButton(label: changeLabel, onPressed: onChange),
          ],
        ),
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.icon,
    required this.title,
    required this.sub,
    required this.on,
    required this.onTap,
  });

  final String icon, title, sub;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    // One node a screen reader reads as a ticked or unticked box (QA B
    // #21: checked=false while the tick showed).
    return Semantics(
      container: true,
      checked: on,
      selected: on,
      button: true,
      child: PressScale(
        scale: 0.985,
        haptic: false,
        onTap: onTap,
        child: CssBox(
          color: on
              ? Color.lerp(CustomColors.card, CustomColors.goldSoft, 0.6)
              : CustomColors.card,
          radius: const BorderRadius.all(Radius.circular(18)),
          shadows: on
              ? [const CssShadow.line(CustomColors.gold, 1.5), ...Shadows.sh1]
              : const [CssShadow.line(CustomColors.line2)],
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          child: Row(
            children: [
              CssBox(
                width: 40,
                height: 40,
                color: on ? CustomColors.card : CustomColors.paper2,
                radius: const BorderRadius.all(Radius.circular(12)),
                alignment: Alignment.center,
                child: Ic(
                  AppIcon.fromName(icon) ?? AppIcon.sparkle,
                  size: 20,
                  color: on ? CustomColors.goldInk : CustomColors.ink2,
                ),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: type.rowTitle),
                    RowSub(sub),
                  ],
                ),
              ),
              Gaps.x12,
              AnimatedScale(
                scale: on ? 1.05 : 1,
                duration: const Duration(milliseconds: 250),
                curve: Motion.spring,
                child: CssBox(
                  width: 26,
                  height: 26,
                  color: on ? null : CustomColors.card,
                  gradient: on ? CustomColors.champBtn : null,
                  radius: const BorderRadius.all(Radius.circular(13)),
                  shadows: on
                      ? const []
                      : const [CssShadow.line(CustomColors.line2, 1.5)],
                  alignment: Alignment.center,
                  child: on
                      ? const Ic(
                          AppIcon.checkBold,
                          size: 14,
                          color: Color(0xFF2A1E12),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
