import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/places_service.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../widgets/address_map.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import '../widgets/form_parts.dart';
import '../widgets/visit_text.dart';
import '../widgets/workers_field.dart';

const _ptIcon = {
  'apartment': AppIcon.apartment,
  'villa': AppIcon.villa,
  'office': AppIcon.office,
  'commercial': AppIcon.store,
  'other': AppIcon.dots,
};

/// `.ptype`.
class PTypeCell extends StatelessWidget {
  const PTypeCell({
    super.key,
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
    this.hPad = 6,
  });

  final AppIcon icon;
  final String label;
  final bool on;
  final VoidCallback onTap;
  final double hPad;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fg = on ? CustomColors.paper : CustomColors.ink2;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: hPad),
          decoration: BoxDecoration(
            color: on ? CustomColors.ink : CustomColors.card,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
            border: on
                ? null
                : Border.all(
                    color: CustomColors.line2,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
          ),
          child: Column(
            children: [
              Ic(icon, size: 24, color: fg),
              Gaps.y6,
              Text(
                label,
                textAlign: TextAlign.center,
                style: type.bodyFont(
                  size: 12.5,
                  weight: 600,
                  height: 1.25,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fixed columns of equal cells (`display: grid`).
class CellGrid extends StatelessWidget {
  const CellGrid({
    super.key,
    required this.columns,
    required this.gap,
    required this.children,
  });

  final int columns;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var r = 0; r < children.length; r += columns) ...[
        if (r > 0) SizedBox(height: gap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) SizedBox(width: gap),
                Expanded(
                  child: r + c < children.length
                      ? children[r + c]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

class _AreaSheet extends StatelessWidget {
  const _AreaSheet({
    required this.value,
    required this.onPick,
    required this.close,
  });

  final Object? value;
  final ValueChanged<String> onPick;
  final VoidCallback close;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final list = [...BK.opts('areas')]
      ..sort((a, b) => BK.L(a, lang).compareTo(BK.L(b, lang)));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.bfAreaPick, sub: l.bfAreaSub, onClose: close),
        SheetBody(
          children: [
            AreaGroup(
              rows: [
                for (final a in list)
                  (
                    title: BK.L(a, lang),
                    on: value == a['k'],
                    muted: false,
                    onTap: () {
                      onPick(a['k'] as String);
                      close();
                    },
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// `.group` of plain `.row.no-icon`s, for the area pickers.
class AreaGroup extends StatelessWidget {
  const AreaGroup({super.key, required this.rows});

  final List<({String title, bool on, bool muted, VoidCallback onTap})> rows;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(Radii.lg)),
      shadows: [...Shadows.sh1, const CssShadow.line(CustomColors.line)],
      clip: true,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            PressScale(
              scale: 1,
              haptic: false,
              onTap: rows[i].onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: i == 0
                    ? null
                    : const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: CustomColors.line),
                        ),
                      ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        rows[i].title,
                        style: type.rowTitle.copyWith(
                          color: rows[i].muted
                              ? CustomColors.ink3
                              : CustomColors.ink,
                        ),
                      ),
                    ),
                    if (rows[i].on)
                      const Ic(
                        AppIcon.checkBold,
                        size: 20,
                        color: CustomColors.goldInk,
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// `.bf-steppers .stepper`: smaller than the kit's.
class _BfStepper extends StatelessWidget {
  const _BfStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value, min, max;
  final ValueChanged<int> onChanged;

  Widget _btn(AppIcon icon, bool enabled, int to, String label) =>
      AnimatedOpacity(
        opacity: enabled ? 1 : 0.35,
        duration: const Duration(milliseconds: 200),
        child: PressScale(
          scale: 0.9,
          haptic: false,
          semanticLabel: label,
          onTap: enabled ? () => onChanged(to) : null,
          child: CssBox(
            width: 40,
            height: 40,
            color: CustomColors.card,
            radius: const BorderRadius.all(Radius.circular(20)),
            shadows: const [CssShadow.line(CustomColors.line2)],
            alignment: Alignment.center,
            child: Ic(icon, size: 19, color: CustomColors.ink),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        _btn(AppIcon.minus, value > min, value - 1, l.decrease),
        Gaps.x12,
        Expanded(
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: context.type
                .displayFont(size: 26, weight: 650, em: -0.03, height: 1.05)
                .copyWith(color: CustomColors.ink),
          ),
        ),
        Gaps.x12,
        _btn(AppIcon.plus, value < max, value + 1, l.increase),
      ],
    );
  }
}

/// Step 03: property and address.
class BookPropertyPage extends ConsumerStatefulWidget {
  const BookPropertyPage({super.key});

  @override
  ConsumerState<BookPropertyPage> createState() => _BookPropertyPageState();
}

class _BookPropertyPageState extends ConsumerState<BookPropertyPage>
    with StepChecks {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // An address picked before reaching this step (Rebook) has no details
      // in the form yet.
      final loc = draft.p['location'] as Map;
      if (draft.addrMode == 'new') return;
      if (draft.addrMode == 'saved' && loc['area'] != null) return;
      final list = ref.read(addressRepositoryProvider).list();
      SavedAddress? a;
      for (final x in list) {
        if (x.id == draft.addressId) a = x;
      }
      // The customer's default address only; never just the first one
      // (QA r3: the Office address got picked by itself).
      a ??= list.where((x) => x.isDefault).firstOrNull;
      if (a != null) {
        _fill(a);
      } else if (list.isEmpty) {
        draft.update((d) => d.addrMode = 'new');
      }
    });
  }

  /// `fillFromSaved`: this address's own place and access notes, nothing
  /// left from the one before (QA r3).
  void _fill(SavedAddress a) {
    final ar = context.lang == 'ar';
    draft.patch((p) {
      p['location'] = <String, dynamic>{
        'area': areaToKit(a.area) ?? a.area,
        'zone': a.zone,
        'street': a.street,
        'building_number': a.building,
        'building_name': a.buildingName,
        'unit': [
          if (a.floor.isNotEmpty) '${ar ? 'الطابق ' : 'Floor '}${a.floor}',
          if (a.unit.isNotEmpty) '${ar ? 'الوحدة ' : 'Unit '}${a.unit}',
        ].join(ar ? '، ' : ', '),
        // The saved address's own pin.
        'map': a.lat != null && a.lng != null ? '${a.lat},${a.lng}' : '',
        // This address's own access notes.
        'access': a.accessNotes.trim(),
      };
      if (BK.get(p, 'property_type') == null && a.propertyType.isNotEmpty) {
        BK.set(
          p,
          'property_type',
          a.propertyType == 'townhouse' ? 'villa' : a.propertyType,
        );
      }
    });
    draft.update((d) {
      d.addressId = a.id;
      d.addrMode = 'saved';
    });
  }

  void _pickNew() {
    Haptics.select();
    // A new place: nothing of the saved one (its notes included).
    draft.patch((x) => x['location'] = <String, dynamic>{});
    draft.update((d) {
      d.addressId = null;
      d.addrMode = 'new';
    });
  }

  /// "Another address": the map settled on a point. The pin is the place
  /// (no Google Maps link); the area follows it when it's one we serve.
  void _onPlaced(PlaceSpot spot) {
    final area = areaAt(spot.lat, spot.lng, names: spot.names);
    draft.patch((p) {
      final loc = p['location'] as Map;
      loc['map'] =
          '${spot.lat.toStringAsFixed(6)},${spot.lng.toStringAsFixed(6)}';
      if (area != null) loc['area'] = areaToKit(area) ?? area;
    });
  }

  /// The pin on the form, if any (`lat,lng`).
  (double, double)? get _pin {
    final m = RegExp(r'^\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*$')
        .firstMatch('${BK.get(draft.p, 'map') ?? ''}');
    return m == null ? null : (double.parse(m[1]!), double.parse(m[2]!));
  }

  void _toggleAccess(String text) => draft.setP(
    'access',
    toggleChipText('${BK.get(draft.p, 'access') ?? ''}', text),
  );

  /// The server's priced visit (hours, team) for [p], or null while it's
  /// read or when it failed; the same request as the price bar's.
  BookingPrice? _teamOf(BookingPayload p, String providerId) {
    final data = ref.read(bookingDataProvider);
    if (data == null) return null;
    final when = whenOf(data, p, providerId);
    final price = data.repo
        .price(p, providerId, day: when?.day, window: when?.window)
        .price;
    return price != null && price.hours > 0 && price.cleaners > 0
        ? price
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(bookingDraftProvider);
    ref.watch(bookingAddressesProvider);
    // The server's estimate, for the team note: rebuilt when it lands.
    ref.watch(bookingDataProvider);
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
    final list = ref.read(addressRepositoryProvider).list();
    final fam = familyOf(p);
    final pt = BK.get(p, 'property_type');
    String fl(String k, [String? part]) =>
        BK.fieldLabel(k, lang, fam, pt, part);
    final fields = BK.fields('property', p);
    bool has(String k) => fields.any((f) => f.k == k);
    bool req(String k) => fields.any((f) => f.k == k && f.req);
    Object? v(String k) => BK.get(p, k);
    String s(String k) => '${v(k) ?? ''}';
    final est = fam == 'cleaning' ? BK.estimate(p) : null;
    // The team and hours the server prices (`POST /estimate`, within the
    // company's maxWorkers), not the form's own guess (A-2: "4 hours with 2
    // workers" while the review said 6 h × 1). Hidden until it's in.
    final team = est != null && est.quote == null && BK.typesIn(p).isNotEmpty
        ? _teamOf(p, d.providerId)
        : null;
    final sized = has('size') ? 'size' : 'total_area';
    final accessSuggestions = BK.serverRules
        ? BK.suggestions('access_suggestions', lang)
        : [
            for (final x in [...accessChips, ...parkingChips]) fmt.l(x),
          ];
    final numeric = FilteringTextInputFormatter.allow(RegExp(r'[\d.]'));
    Widget numField(String k) => ErrMark(
      active: E(k) != null,
      child: Field(
        label: fl(k),
        required: req(k),
        optional: !req(k),
        error: E(k),
        child: BoundInput(
          ltr: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          formatters: [
            numeric,
            LengthLimitingTextInputFormatter(_digits(k)),
            ?AtMostFormatter.of(BookingLimits.max[k]),
          ],
          value: s(k),
          onChanged: (x) => d.setP(k, x),
          error: E(k) != null,
        ),
      ),
    );
    // Its error under it, and the place a failed Continue scrolls to (QA r5:
    // Continue did nothing with rooms not set after Book again).
    Widget counter(String k) => ErrMark(
      active: E(k) != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LblS(fl(k), req: req(k)),
          Gaps.y6,
          _BfStepper(
            value: numOr(v(k), 0).toInt(),
            min: 0,
            max: (BookingLimits.max[k] ?? 50).toInt(),
            onChanged: (n) => d.setP(k, n),
          ),
          ErrLine(E(k)),
        ],
      ),
    );
    final isNew = d.addrMode == 'new' || list.isEmpty;
    final areaKey = v('area');
    return FormShell(
      n: 3,
      onNext: () {
        if (check('property')) context.pushTo(AppRoutes.bookSchedule);
      },
      children: [
        BfLabel(l.bfPropertyT),
        BfCard(
          gap: 18,
          children: [
            if (has('property_type'))
              ErrMark(
                active: E('property_type') != null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LblS(fl('property_type'), req: req('property_type')),
                    Gaps.y8,
                    CellGrid(
                      columns: 3,
                      gap: 8,
                      children: [
                        for (final o in BK.opts('property_type'))
                          PTypeCell(
                            icon: _ptIcon[o['k']] ?? AppIcon.dots,
                            label: BK.L(o, lang),
                            on: pt == o['k'],
                            onTap: () => d.setP('property_type', o['k']),
                          ),
                      ],
                    ),
                    if (E('property_type') != null) ...[
                      Gaps.y8,
                      ErrLine(E('property_type')),
                    ],
                  ],
                ),
              ),
            if (has('facility_type'))
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LblS(fl('facility_type'), req: req('facility_type')),
                  Gaps.y8,
                  OptChips(
                    list: 'facility_type',
                    small: true,
                    value: v('facility_type'),
                    onChanged: (x) => d.setP('facility_type', x),
                  ),
                  if (E('facility_type') != null) ...[
                    Gaps.y8,
                    ErrLine(E('facility_type')),
                  ],
                ],
              ),
            if (has('size') || has('total_area'))
              ErrMark(
                active: E('size') != null || E('total_area') != null,
                child: Field(
                  label: fl(sized),
                  required: req(sized),
                  optional: !req(sized),
                  error: E('size') ?? E('total_area'),
                  hint: has('size') && req('size') ? fl('size', 'hint') : null,
                  child: BoundInput(
                    ltr: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    formatters: [
                      numeric,
                      LengthLimitingTextInputFormatter(_digits(sized)),
                      // Stops at the most (QA B #6: 9,999,999 was taken).
                      ?AtMostFormatter.of(BookingLimits.max[sized]),
                    ],
                    value: s(sized),
                    onChanged: (x) => d.setP(sized, x),
                    placeholder: fl(sized, 'ph'),
                    error: E('size') != null || E('total_area') != null,
                    trailing: Text(
                      fl(sized, 'unit'),
                      style: context.type.bodyFont(
                        size: 13.5,
                        weight: 600,
                        height: context.type.baseHeight,
                        color: CustomColors.ink3,
                      ),
                    ),
                  ),
                ),
              ),
            if (has('rooms') || has('bathrooms'))
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: has('rooms')
                        ? counter('rooms')
                        : const SizedBox.shrink(),
                  ),
                  Gaps.x14,
                  Expanded(
                    child: has('bathrooms')
                        ? counter('bathrooms')
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            if (has('units'))
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LblS(fl('units'), req: req('units')),
                  Gaps.y4,
                  TinyMuted(fl('units', 'hint')),
                  Gaps.y6,
                  AppStepper(
                    value: numOr(v('units'), 1).toInt(),
                    min: 1,
                    max: (BookingLimits.max['units'] ?? 1000).toInt(),
                    onChanged: (n) => d.setP('units', n),
                    label: '${numOr(v('units'), 1).toInt()}',
                  ),
                ],
              ),
            if (has('floors') || has('facility_units'))
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: numField('floors')),
                  Gaps.x12,
                  Expanded(child: numField('facility_units')),
                ],
              ),
            if (has('frequency'))
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LblS(fl('frequency'), req: req('frequency')),
                  Gaps.y8,
                  OptChips(
                    list: 'frequency',
                    small: true,
                    value: v('frequency'),
                    onChanged: (x) => d.setP('frequency', x),
                    icons: const {
                      'once': AppIcon.calendar,
                      'daily': AppIcon.repeat,
                      'weekly': AppIcon.repeat,
                      'monthly': AppIcon.repeat,
                    },
                  ),
                  if (E('frequency') != null) ...[
                    Gaps.y8,
                    ErrLine(E('frequency')),
                  ],
                ],
              ),
            if (team != null)
              CssBox(
                color: CustomColors.goldSoft,
                radius: const BorderRadius.all(Radius.circular(14)),
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 12,
                ),
                child: Row(
                  children: [
                    const Sparkle(size: 14),
                    Gaps.x8,
                    Expanded(
                      child: Text(
                        BK.text(
                          team.cleaners > 1 ? 'est_team' : 'est_team_1',
                          lang,
                          {'h': team.hours, 'n': team.cleaners},
                        ),
                        style: context.type.bodyFont(
                          size: 13.5,
                          weight: 500,
                          height: 1.4,
                          color: const Color(0xFF5D461F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        // The server lists the team size with the property (A-3).
        if (has('workers')) WorkersField(draft: d, label: fl),
        BfLabel(l.bfLocationT),
        if (list.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final a in list) ...[
                RadioCard(
                  on: d.addrMode == 'saved' && d.addressId == a.id,
                  onTap: () {
                    Haptics.select();
                    _fill(a);
                  },
                  icon: a.propertyType == 'villa'
                      ? AppIcon.villa
                      : a.propertyType == 'office'
                      ? AppIcon.office
                      : AppIcon.apartment,
                  title: addrLabel(context, a),
                  child: _SavedLines(address: a),
                ),
                Gaps.y8,
              ],
              RadioCard(
                on: d.addrMode == 'new',
                onTap: _pickNew,
                icon: AppIcon.plus,
                title: l.bfNewAddr,
              ),
            ],
          ),
        if (isNew)
          BfCard(
            gap: 16,
            children: [
              ErrMark(
                active: E('area') != null,
                child: Field(
                  label: fl('area'),
                  required: true,
                  error: E('area'),
                  child: PickerInput(
                    text: areaKey != null && areaKey != ''
                        ? BK.optLabel('areas', areaKey, lang)
                        : fl('area', 'ph'),
                    muted: areaKey == null || areaKey == '',
                    error: E('area') != null,
                    onTap: () => showSheet<void>(
                      context,
                      tall: true,
                      label: fl('area'),
                      builder: (context, close) => _AreaSheet(
                        value: areaKey,
                        onPick: (k) => d.setP('area', k),
                        close: close,
                      ),
                    ),
                  ),
                ),
              ),
              ErrMark(
                active: E('street') != null,
                child: Field(
                  label: fl('street'),
                  required: true,
                  error: E('street'),
                  child: BoundInput(
                    value: s('street'),
                    onChanged: (x) => d.setP('street', x),
                    formatters: [_upTo('street')],
                    placeholder: fl('street', 'ph'),
                    error: E('street') != null,
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Field(
                      label: fl('zone'),
                      required: req('zone'),
                      optional: !req('zone'),
                      error: E('zone'),
                      child: BoundInput(
                        ltr: true,
                        keyboardType: TextInputType.number,
                        formatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          _upTo('zone'),
                        ],
                        value: s('zone'),
                        onChanged: (x) => d.setP('zone', x),
                        placeholder: fl('zone', 'ph'),
                      ),
                    ),
                  ),
                  Gaps.x12,
                  Expanded(
                    child: Field(
                      label: fl('building_number'),
                      required: req('building_number'),
                      optional: !req('building_number'),
                      error: E('building_number'),
                      child: BoundInput(
                        ltr: true,
                        keyboardType: TextInputType.number,
                        formatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          _upTo('building_number'),
                        ],
                        value: s('building_number'),
                        onChanged: (x) => d.setP('building_number', x),
                        placeholder: fl('building_number', 'ph'),
                      ),
                    ),
                  ),
                ],
              ),
              Field(
                label: fl('building_name'),
                required: req('building_name'),
                optional: !req('building_name'),
                child: BoundInput(
                  value: s('building_name'),
                  onChanged: (x) => d.setP('building_name', x),
                  formatters: [_upTo('building_name')],
                  placeholder: fl('building_name', 'ph'),
                ),
              ),
              Field(
                label: fl('unit'),
                required: req('unit'),
                optional: !req('unit'),
                child: BoundInput(
                  value: s('unit'),
                  onChanged: (x) => d.setP('unit', x),
                  formatters: [_upTo('unit')],
                  placeholder: fl('unit', 'ph'),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => d.update((x) => x.saveAddr = !x.saveAddr),
                child: Row(
                  children: [
                    CheckBoxMark(on: d.saveAddr),
                    Gaps.x12,
                    Expanded(
                      child: Text(
                        l.bfSaveAddr,
                        style: context.type.bodyFont(
                          size: 14,
                          height: 1.45,
                          color: CustomColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        BfCard(
          gap: 16,
          children: [
            // "Another address": the map's pin is the place (owner: no
            // Google Maps link, no "use my current location").
            if (d.addrMode == 'new' && ref.watch(placesServiceProvider).enabled)
              AddressMap(
                key: const ValueKey('bf-map'),
                lat: _pin?.$1,
                lng: _pin?.$2,
                onPlaced: _onPlaced,
              ),
            Field(
              label: fl('access'),
              required: req('access'),
              optional: !req('access'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ready-made notes: the server's `access_suggestions`
                  // (C111), the sample's in demo mode.
                  if (accessSuggestions.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final x in accessSuggestions)
                          BfChip(
                            small: true,
                            label: x,
                            on: s('access').contains(x),
                            onTap: () => _toggleAccess(x),
                          ),
                      ],
                    ),
                    const SizedBox(height: 7),
                  ],
                  BoundArea(
                    value: s('access'),
                    onChanged: (x) => d.setP('access', x),
                    rows: 2,
                    // `address.notes` (POST /bookings): 500.
                    maxLength: AddressLimits.accessNotes,
                    placeholder: fl('access', 'ph'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A saved address's two lines on its radio card.
class _SavedLines extends StatelessWidget {
  const _SavedLines({required this.address});

  final SavedAddress address;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = address;
    final type = context.type;
    final area = BK.L(BK.opt('areas', areaToKit(a.area)), context.lang);
    final first = [
      if (a.buildingName.isNotEmpty) a.buildingName,
      if (area.isNotEmpty) area,
    ].join(l.listSep);
    final second = [
      plateText(l, a.zone, a.street, a.building),
      if (a.unit.isNotEmpty) l.unitShort(a.unit),
    ].where((x) => x.isNotEmpty).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RowSub(first),
        Text(second, style: mono(type.rowSub)),
      ],
    );
  }
}

/// A field's length (`POST /bookings`), as an input formatter.
TextInputFormatter _upTo(String k) =>
    LengthLimitingTextInputFormatter(BookingLimits.lengthOf(k));

/// Room for a number up to the spec's most, with two decimals.
int _digits(String k) => '${BookingLimits.max[k] ?? 9999999}'.length + 3;
