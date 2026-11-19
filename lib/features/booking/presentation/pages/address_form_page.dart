import 'package:flutter/material.dart';

import '../../../catalog/presentation/providers/catalog_providers.dart';
import '../../../../app/providers/api_mode_provider.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/network/api_result.dart';
import '../../../../app/router/app_page.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network_exception.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/haptics.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/bars.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/kit/booking_areas.dart';
import '../../domain/kit/booking_kit.dart';
import '../providers/booking_providers.dart';
import '../../../../core/services/places_service.dart';
import '../widgets/address_map.dart';
import '../widgets/doha_map.dart';
import '../widgets/form_parts.dart';
import 'book_property_page.dart' show CellGrid, PTypeCell;

/// The address book's form (`/address-form?id=`).
class AddressFormPage extends ConsumerStatefulWidget {
  const AddressFormPage({super.key, this.id, this.makeDefault = false});

  final String? id;

  /// A new address that becomes the default (the customer's first, from
  /// Home's "Choose your location").
  final bool makeDefault;

  @override
  ConsumerState<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends ConsumerState<AddressFormPage> {
  late SavedAddress _f =
      (widget.id != null
          ? ref.read(addressRepositoryProvider).get(widget.id!)
          : null) ??
      SavedAddress(isDefault: widget.makeDefault);

  /// The default already: it stays one until another takes its place.
  late final bool _wasDefault = _f.isDefault;

  /// The standing access notes (`accessNotes`).
  late final _notes = TextEditingController(text: _f.accessNotes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Map<String, String> _fe = const {};
  var _busy = false;

  /// The zone follows the area until the customer types their own.
  String _zoneFor(SavedAddress x, String areaId) {
    final prev = serviceAreaById(x.area);
    final next = serviceAreaById(areaId);
    final auto = x.zone.isEmpty || (prev != null && x.zone == '${prev.zone}');
    return auto && next != null ? '${next.zone}' : x.zone;
  }

  void _clearErr(String k) => _fe = {..._fe}..remove(k);

  void _onPin(({double x, double y}) pin) {
    Haptics.tap();
    final guess = nearestArea(pin.x, pin.y);
    setState(() {
      _f = _f.copyWith(pin: pin, area: guess, zone: _zoneFor(_f, guess));
      _clearErr('area');
    });
  }

  /// The real map settled on a point: the pin and the
  /// service area there (when it's one we serve).
  void _onPlaced(PlaceSpot spot) {
    Haptics.select();
    final area = areaAt(spot.lat, spot.lng, names: spot.names);
    setState(() {
      _f = _f.copyWith(
        lat: spot.lat,
        lng: spot.lng,
        area: area,
        zone: area != null ? _zoneFor(_f, area) : null,
      );
      if (area != null) {
        _clearErr('area');
      } else {
        _fe = {..._fe, 'area': context.l10n.mapOutside};
      }
    });
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _fe = const {};
    });
    final r = await ref.read(addressRepositoryProvider).save(_f);
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) {
        ref.invalidate(shopAddressesProvider);
        AppToast.show(l.addressSaved);
        context.back();
      },
      error: (e) {
        if (e is ValidationException) {
          setState(() {
            _fe = {
              for (final x in e.fieldErrors.entries)
                x.key: x.key == 'area'
                    ? (_f.area.isEmpty ? l.mapPinNeeded : l.mapOutside)
                    : localizedAppMessage(context, x.value.first),
            };
          });
        } else {
          // TOO_MANY_ADDRESSES, an area not served…: the server's words.
          AppToast.show(
            e.message.isEmpty ? l.errGeneric : apiErrorText(context, e),
            icon: AppIcon.warning,
          );
        }
      },
    );
  }

  Future<void> _remove() async {
    final l = context.l10n;
    final ok = await showConfirm(
      context,
      title: l.removeAddressT,
      message: l.removeAddressB,
      confirmLabel: l.remove,
      destructive: true,
      icon: AppIcon.trash,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final loader = ref.read(screenLoaderServiceProvider)..show();
    final ApiResult<void> r;
    try {
      r = await ref.read(addressRepositoryProvider).remove(widget.id!);
    } finally {
      loader.hide();
    }
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) {
        ref.invalidate(shopAddressesProvider);
        AppToast.show(l.addressRemoved);
        context.back();
      },
      error: (e) => AppToast.error(apiErrorText(context, e)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    // Every field stops at the server's length (`POST /addresses`); the
    // plate's zone, street and building are any text, as the API takes.
    // The server's address kinds and their names; the sample's own.
    final config = ref.watch(dashboardConfigProvider).value;
    final kinds = [
      if (ref.watch(useApiProvider))
        for (final v in config?.valuesOf('addressKinds') ?? const [])
          if (v['key'] case final String k)
            (k, '${v['name'] ?? k}')
          else
            for (final k in const ['home', 'work', 'other'])
              (k, context.t('addr_$k')),
    ];
    List<TextInputFormatter> upTo(int n) => [
      LengthLimitingTextInputFormatter(n),
    ];
    bool req(String k) => BK.locationRequired(k);
    Widget gapped(List<Widget> c) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < c.length; i++) ...[if (i > 0) Gaps.y20, c[i]],
      ],
    );
    // A unit is asked of an apartment or an office (as the check does).
    // The unit as the form asks for it (the server's: optional today); the
    // sample's own rule in sample mode. What's marked is what's checked.
    final noUnit = BK.serverRules
        ? !BK.locationRequired('unit')
        : !const ['apartment', 'office'].contains(_f.propertyType);
    return ScrolledBuilder(
      threshold: 8,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(
            title: widget.id != null ? l.editAddress : l.newAddress,
            titleAlways: true,
            scrolled: scrolled,
          ),
          AppScroll(
            children: [
              Pad(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: gapped([
                    // The map sets the area; there's no area picker.
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        if (ref.watch(placesServiceProvider).enabled)
                          AddressMap(
                            lat: _f.lat,
                            lng: _f.lng,
                            onPlaced: _onPlaced,
                          )
                        else
                          DohaMap(
                            pin: _f.pin,
                            onPin: _onPin,
                            highlight: _f.area,
                          ),
                        if (_fe['area'] != null)
                          FormError(message: _fe['area']),
                      ],
                    ),
                    Field(
                      label: l.saveAs,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ChipsRow(
                            children: [
                              // The server's kinds (`values.addressKinds`).
                              for (final (k, name) in kinds)
                                AppChip(
                                  on: _f.kind == k,
                                  icon: k == 'home'
                                      ? AppIcon.home
                                      : k == 'work'
                                      ? AppIcon.briefcase
                                      : AppIcon.pin,
                                  label: name,
                                  onTap: () =>
                                      setState(() => _f = _f.copyWith(kind: k)),
                                ),
                            ],
                          ),
                          if (_f.kind == 'other') ...[
                            const SizedBox(height: 7),
                            BoundInput(
                              placeholder: l.labelPh,
                              formatters: upTo(AddressLimits.label),
                              value: _f.label,
                              onChanged: (v) => _f = _f.copyWith(label: v),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Field(
                      label: l.propertyType,
                      // Optional on `POST /addresses`.
                      required: !BK.serverRules,
                      error: _fe['propertyType'],
                      child: CellGrid(
                        columns: 3,
                        gap: 8,
                        children: [
                          // The form's property types (the server's), each
                          // with its drawing.
                          for (final o in BK.opts('property_type'))
                            if (PropertyTypeOption(
                                  '${o['k']}',
                                  Bilingual(BK.L(o, 'en'), BK.L(o, 'ar')),
                                  propertyTypes
                                          .where((x) => x.id == o['k'])
                                          .firstOrNull
                                          ?.icon ??
                                      'dots',
                                )
                                case final p)
                              PTypeCell(
                                hPad: 4,
                                icon:
                                    AppIcon.fromName(p.icon) ??
                                    AppIcon.apartment,
                                label: fmt.l(p.name),
                                on: _f.propertyType == p.id,
                                onTap: () => setState(
                                  () => _f = _f.copyWith(propertyType: p.id),
                                ),
                              ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Plate(address: _f),
                        Gaps.y8,
                        TinyMuted(l.plateHint),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Field(
                            label: l.zone,
                            required: req('zone'),
                            error: _fe['zone'],
                            child: BoundInput(
                              ltr: true,
                              keyboardType: TextInputType.number,
                              formatters: upTo(AddressLimits.zone),
                              value: _f.zone,
                              error: _fe['zone'] != null,
                              onChanged: (v) =>
                                  setState(() => _f = _f.copyWith(zone: v)),
                            ),
                          ),
                        ),
                        Gaps.x10,
                        Expanded(
                          child: Field(
                            label: l.street,
                            required: req('street'),
                            error: _fe['street'],
                            child: BoundInput(
                              formatters: upTo(AddressLimits.street),
                              value: _f.street,
                              error: _fe['street'] != null,
                              onChanged: (v) =>
                                  setState(() => _f = _f.copyWith(street: v)),
                            ),
                          ),
                        ),
                        Gaps.x10,
                        Expanded(
                          child: Field(
                            label: l.building,
                            required: req('building_number'),
                            error: _fe['building'],
                            child: BoundInput(
                              formatters: upTo(AddressLimits.building),
                              value: _f.building,
                              error: _fe['building'] != null,
                              onChanged: (v) =>
                                  setState(() => _f = _f.copyWith(building: v)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Field(
                      label: l.buildingName,
                      optional: true,
                      child: BoundInput(
                        placeholder: l.buildingNamePh,
                        formatters: upTo(AddressLimits.buildingName),
                        value: _f.buildingName,
                        onChanged: (v) => _f = _f.copyWith(buildingName: v),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Field(
                            label: l.unit,
                            required: !noUnit,
                            error: _fe['unit'],
                            optional: noUnit,
                            child: BoundInput(
                              formatters: upTo(AddressLimits.unit),
                              value: _f.unit,
                              error: _fe['unit'] != null,
                              onChanged: (v) => _f = _f.copyWith(unit: v),
                            ),
                          ),
                        ),
                        Gaps.x12,
                        Expanded(
                          child: Field(
                            label: l.floor,
                            optional: true,
                            child: BoundInput(
                              keyboardType: TextInputType.number,
                              formatters: upTo(AddressLimits.floor),
                              value: _f.floor,
                              onChanged: (v) => _f = _f.copyWith(floor: v),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Field(
                      label: l.addrAccessNotes,
                      optional: true,
                      hint: l.addrAccessNotesHint,
                      child: AppTextArea(
                        controller: _notes,
                        rows: 2,
                        maxLength: AddressLimits.accessNotes,
                        placeholder: l.accessPh,
                        onChanged: (v) => _f = _f.copyWith(accessNotes: v),
                      ),
                    ),
                    // Exactly one default: it's turned off by making
                    // another address the default.
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                l.addrMakeDefault,
                                style: type.body.copyWith(
                                  color: CustomColors.ink,
                                ),
                              ),
                              Text(
                                _wasDefault
                                    ? l.addrIsDefault
                                    : l.addrMakeDefaultSub,
                                style: type.small.copyWith(
                                  color: CustomColors.ink3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppToggle(
                          on: _f.isDefault,
                          disabled: _wasDefault,
                          label: l.addrMakeDefault,
                          onChanged: (v) =>
                              setState(() => _f = _f.copyWith(isDefault: v)),
                        ),
                      ],
                    ),
                    if (_fe.isNotEmpty) FormError(message: l.errFixFields),
                    if (widget.id != null)
                      Center(
                        child: PressScale(
                          scale: 1,
                          onTap: _remove,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Ic(
                                  AppIcon.trash,
                                  size: 18,
                                  color: CustomColors.err,
                                ),
                                Gaps.x4,
                                Text(
                                  l.removeAddress,
                                  style: type.linkBtn.copyWith(
                                    color: CustomColors.err,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
          BottomBar(
            children: [
              Expanded(
                child: AppButton(
                  block: true,
                  variant: ButtonVariant.ink,
                  loading: _busy,
                  label: l.saveAddress,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// `.plate`: Qatar's blue address plate, always left to right.
class _Plate extends StatelessWidget {
  const _Plate({required this.address});

  final SavedAddress address;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final rtl = context.isRtl;
    Widget cell(String label, String value, String fallback) => Container(
      constraints: const BoxConstraints(minWidth: 70),
      padding: const EdgeInsets.fromLTRB(12, 3, 12, 4),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(7)),
        border: Border.all(color: const Color(0x8CFFFFFF)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: 0.85,
            child: Text(
              rtl ? label : type.upper(label),
              style: type.bodyFont(
                size: rtl ? 10.5 : 9.5,
                em: rtl ? 0 : 0.08,
                height: type.baseHeight,
                color: CustomColors.white,
              ),
            ),
          ),
          Text(
            value.isEmpty ? fallback : value,
            style: CustomTextStyles.tabular(
              type.displayFont(
                size: 21,
                weight: 700,
                height: 1.1,
                color: CustomColors.white,
              ),
            ),
          ),
        ],
      ),
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: CssBox(
        color: const Color(0xFF1C4F8F),
        radius: const BorderRadius.all(Radius.circular(11)),
        shadows: const [
          CssShadow(y: 8, blur: 18, spread: -10, color: Color(0xCC1C4F8F)),
          CssShadow.line(Color(0xE6FFFFFF), 2),
        ],
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            cell(l.plateBuilding, address.building, '00'),
            Gaps.x4,
            cell(l.plateStreet, address.street, '000'),
            Gaps.x4,
            cell(l.plateZone, address.zone, '00'),
          ],
        ),
      ),
    );
  }
}
