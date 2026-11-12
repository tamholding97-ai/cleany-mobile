import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../providers/booking_providers.dart';
import '../widgets/doha_map.dart';
import '../widgets/form_parts.dart';
import 'book_property_page.dart' show AreaGroup, CellGrid, PTypeCell;

/// The address book's form (`/address-form?id=`).
class AddressFormPage extends ConsumerStatefulWidget {
  const AddressFormPage({super.key, this.id});

  final String? id;

  @override
  ConsumerState<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends ConsumerState<AddressFormPage> {
  late SavedAddress _f =
      (widget.id != null
          ? ref.read(addressRepositoryProvider).get(widget.id!)
          : null) ??
      const SavedAddress();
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

  void _chooseArea(String areaId) => setState(() {
    var pin = _f.pin;
    if (pin != null && nearestArea(pin.x, pin.y) != areaId) {
      pin = pinOfArea(areaId);
    }
    _f = _f.copyWith(area: areaId, zone: _zoneFor(_f, areaId), pin: pin);
    _clearErr('area');
  });

  void _pickArea() {
    final l = context.l10n;
    final fmt = context.fmt;
    final sorted = [...serviceAreas]
      ..sort((a, b) => fmt.l(a.name).compareTo(fmt.l(b.name)));
    showSheet<void>(
      context,
      tall: true,
      label: l.area,
      builder: (context, close) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHead(title: l.area, sub: l.areaSub, onClose: close),
          SheetBody(
            children: [
              AreaGroup(
                rows: [
                  for (final a in sorted)
                    (
                      title: fmt.l(a.name),
                      on: _f.area == a.id,
                      muted: false,
                      onTap: () {
                        _chooseArea(a.id);
                        close();
                      },
                    ),
                  (
                    title: l.areaOther,
                    on: false,
                    muted: true,
                    onTap: () {
                      setState(() {
                        _f = _f.copyWith(area: 'other');
                        _fe = {..._fe, 'area': l.errOutside};
                      });
                      close();
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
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
                x.key: localizedAppMessage(context, x.value.first),
            };
          });
        } else {
          AppToast.show(l.errGeneric, icon: AppIcon.warning);
        }
      },
    );
  }

  Future<void> _remove() async {
    final l = context.l10n;
    await ref.read(addressRepositoryProvider).remove(widget.id!);
    if (!mounted) return;
    ref.invalidate(shopAddressesProvider);
    AppToast.show(l.addressRemoved);
    context.back();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final fmt = context.fmt;
    final areaObj = serviceAreaById(_f.area);
    final digits4 = [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(4),
    ];
    Widget gapped(List<Widget> c) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < c.length; i++) ...[
          if (i > 0) Gaps.y20,
          c[i],
        ],
      ],
    );
    final noUnit = _f.propertyType == 'villa' || _f.propertyType == 'townhouse';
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
                    DohaMap(pin: _f.pin, onPin: _onPin, highlight: _f.area),
                    Field(
                      label: l.saveAs,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ChipsRow(
                            children: [
                              for (final k in const ['home', 'work', 'other'])
                                AppChip(
                                  on: _f.kind == k,
                                  icon: k == 'home'
                                      ? AppIcon.home
                                      : k == 'work'
                                      ? AppIcon.briefcase
                                      : AppIcon.pin,
                                  label: context.t('addr_$k'),
                                  onTap: () => setState(
                                    () => _f = _f.copyWith(kind: k),
                                  ),
                                ),
                            ],
                          ),
                          if (_f.kind == 'other') ...[
                            const SizedBox(height: 7),
                            BoundInput(
                              placeholder: l.labelPh,
                              value: _f.label,
                              onChanged: (v) => _f = _f.copyWith(label: v),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Field(
                      label: l.propertyType,
                      error: _fe['propertyType'],
                      child: CellGrid(
                        columns: 4,
                        gap: 8,
                        children: [
                          for (final p in propertyTypes)
                            PTypeCell(
                              hPad: 4,
                              icon: AppIcon.fromName(p.icon) ?? AppIcon.apartment,
                              label: fmt.l(p.name),
                              on: _f.propertyType == p.id,
                              onTap: () => setState(
                                () => _f = _f.copyWith(propertyType: p.id),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Field(
                      label: l.area,
                      error: _fe['area'],
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PickerInput(
                            text: areaObj != null
                                ? fmt.l(areaObj.name)
                                : _f.area == 'other'
                                ? l.areaOther
                                : l.chooseArea,
                            muted: _f.area.isEmpty,
                            error: _fe['area'] != null,
                            onTap: _pickArea,
                          ),
                          if (_f.area == 'other') ...[
                            const SizedBox(height: 7),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: AppButton(
                                size: ButtonSize.sm,
                                variant: ButtonVariant.soft,
                                icon: AppIcon.bell,
                                label: l.notifyMe,
                                onPressed: () => AppToast.show(l.notifyArea),
                              ),
                            ),
                          ],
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
                            error: _fe['zone'],
                            child: BoundInput(
                              ltr: true,
                              keyboardType: TextInputType.number,
                              formatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(2),
                              ],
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
                            error: _fe['street'],
                            child: BoundInput(
                              keyboardType: TextInputType.number,
                              formatters: digits4,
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
                            error: _fe['building'],
                            child: BoundInput(
                              keyboardType: TextInputType.number,
                              formatters: digits4,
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
                            error: _fe['unit'],
                            optional: noUnit,
                            child: BoundInput(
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
                              value: _f.floor,
                              onChanged: (v) => _f = _f.copyWith(floor: v),
                            ),
                          ),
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
