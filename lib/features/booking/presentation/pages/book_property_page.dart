import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../../home/presentation/widgets/location_sheet.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import '../widgets/form_parts.dart';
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
      if (draft.addrMode == 'saved' && loc['area'] != null) return;
      final list = ref.read(addressRepositoryProvider).list();
      SavedAddress? a;
      for (final x in list) {
        if (x.id == draft.addressId) a = x;
      }
      // The customer's default address only; never just the first one
      // (QA r3: the Office address got picked by itself).
      a ??= list.where((x) => x.isDefault).firstOrNull;
      a ??= list.firstOrNull;
      if (a != null) _fill(a);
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

  /// The booking's address when none is chosen yet: the customer's
  /// default, else the first (the list loads after the step opens).
  bool _picking = false;
  void _autoPick(List<SavedAddress> list) {
    if (_picking) return;
    _picking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _picking = false;
      if (!mounted) return;
      final d = draft;
      if (d.addrMode == 'saved' && list.any((a) => a.id == d.addressId)) {
        return;
      }
      _fill(list.where((x) => x.isDefault).firstOrNull ?? list.first);
    });
  }

  /// "Change": the same "Choose your location" sheet as Home.
  void _openPicker() => showLocationSheet(
    context,
    selectedId: draft.addressId,
    onPicked: (a) {
      Haptics.select();
      _fill(a);
    },
    push: (route) {
      final isNew =
          route.startsWith(AppRoutes.addressForm) && !route.contains('id=');
      if (isNew) {
        _addAddress(route);
      } else {
        context.pushTo(route);
      }
    },
  );

  /// The new-address screen; back here with that address chosen.
  Future<void> _addAddress(String route) async {
    final id = await GoRouter.of(context).push<String>(route);
    if (!mounted || id == null) return;
    final a = ref.read(addressRepositoryProvider).get(id);
    if (a != null) _fill(a);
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
    Field numField(String k) => Field(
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
    );
    // A counter as a field: its error under it.
    Field counter(String k) => Field(
      label: fl(k),
      required: req(k),
      optional: !req(k),
      error: E(k),
      child: _BfStepper(
        value: numOr(v(k), 0).toInt(),
        min: 0,
        max: (BookingLimits.max[k] ?? 50).toInt(),
        onChanged: (n) => d.setP(k, n),
      ),
    );
    final chosen = d.addrMode == 'saved' && d.addressId != null
        ? list.where((a) => a.id == d.addressId).firstOrNull
        : null;
    // The address's place, from the saved address (no fields of its own
    // on this step): none chosen, or one missing what the form needs.
    final addrBad = _locationKeys.any((k) => E(k) != null);
    final addrErr = !addrBad
        ? null
        : chosen == null
        ? l.bfAddrNeeded
        : l.bfAddrIncomplete;
    if (chosen == null && list.isNotEmpty) _autoPick(list);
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
              ErrMark(
                active: E('rooms') != null || E('bathrooms') != null,
                child: FieldRow(
                  gap: 14,
                  fields: [
                    for (final k in const ['rooms', 'bathrooms'])
                      if (has(k)) counter(k),
                  ],
                ),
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
            // Labels on one row, inputs on the next: they line up when a
            // label wraps or an error shows under one (owner, 20 Nov).
            if (has('floors') || has('facility_units'))
              ErrMark(
                active: E('floors') != null || E('facility_units') != null,
                child: FieldRow(
                  fields: [
                    for (final k in const ['floors', 'facility_units'])
                      if (has(k)) numField(k),
                  ],
                ),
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
        ErrMark(
          active: addrErr != null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (chosen != null)
                BookingAddressCard(address: chosen, onChange: _openPicker)
              else
                AppButton(
                  block: true,
                  icon: AppIcon.plus,
                  label: l.addAddressBtn,
                  onPressed: () => _addAddress(AppRoutes.addressFormDefault),
                ),
              if (addrErr != null) ...[Gaps.y8, ErrLine(addrErr)],
            ],
          ),
        ),
        BfCard(
          gap: 16,
          children: [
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

/// The address's own fields, filled from the saved address.
const _locationKeys = [
  'area',
  'street',
  'zone',
  'building_number',
  'building_name',
  'unit',
  'map',
];

/// Room for a number up to the spec's most, with two decimals.
int _digits(String k) => '${BookingLimits.max[k] ?? 9999999}'.length + 3;
