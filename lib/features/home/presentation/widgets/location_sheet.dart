import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/api_result.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../booking/domain/entities/booking_entities.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../booking/domain/kit/booking_areas.dart';
import '../../../booking/domain/kit/booking_kit.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../providers/home_seams.dart';

/// How many saved addresses the sheet lists; the rest are one tap away
/// ("Show all my addresses").
const locationSheetRows = 3;

/// "Choose your location": the first saved addresses (default first, a
/// check on it, ⋮ per row), "Show all my addresses" and the pinned
/// "+ Add new address". With no address yet, only the button (Home opens
/// it by itself then, every time, until there is one).
Future<void> showLocationSheet(
  BuildContext context, {
  void Function(SavedAddress address)? onPicked,
  void Function(String route)? push,
  String? selectedId,
}) => showSheet<void>(
  context,
  label: context.l10n.chooseLocationT,
  builder: (sheetContext, close) => LocationSheet(
    onClose: close,
    onPicked: onPicked,
    selectedId: selectedId,
    // The pushes go from the page under the sheet, once it's closed.
    open: (route) {
      close();
      (push ?? context.pushTo)(route);
    },
  ),
);

class LocationSheet extends ConsumerWidget {
  const LocationSheet({
    super.key,
    required this.onClose,
    required this.open,
    this.onPicked,
    this.selectedId,
  });

  /// The address in use when it isn't the default (a booking's own).
  final String? selectedId;

  final VoidCallback onClose;
  final void Function(String route) open;

  /// Also told which address was picked (the booking form uses it).
  final void Function(SavedAddress address)? onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final list = ref.watch(bookingAddressesProvider).value ?? const [];
    final rows = list.take(locationSheetRows).toList();
    final sab = MediaQuery.paddingOf(context).bottom;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(
          title: l.chooseLocationT,
          sub: list.isEmpty ? l.chooseLocationEmptyB : null,
          onClose: onClose,
        ),
        if (list.isNotEmpty)
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: kGutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, a) in rows.indexed) ...[
                    if (i > 0) Gaps.y10,
                    LocationRow(
                      address: a,
                      // The default is the one Home and booking use.
                      selected: selectedId != null
                          ? a.id == selectedId
                          : a.isDefault || (i == 0 && !_anyDefault(list)),
                      onSelect: () {
                        // A booking's own pick leaves the account's
                        // default (Home's location) as it is.
                        if (onPicked == null) {
                          ref
                              .read(homeAddressesProvider.notifier)
                              .select(a.id!);
                        }
                        onClose();
                        onPicked?.call(a);
                        AppToast.show(l.addressSelected);
                      },
                      onEdit: () => open('${AppRoutes.addressForm}?id=${a.id}'),
                      onDefault: () {
                        ref.read(homeAddressesProvider.notifier).select(a.id!);
                        AppToast.show(l.addressSelected);
                      },
                      onDelete: () => _delete(context, ref, a.id!),
                    ),
                  ],
                  Gaps.y6,
                  _ShowAll(onTap: () => open(AppRoutes.addresses)),
                ],
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            kGutter,
            list.isEmpty ? 4 : 12,
            kGutter,
            sab + 18,
          ),
          child: AppButton(
            block: true,
            icon: AppIcon.plus,
            label: l.addNewAddress,
            onPressed: () => open(
              list.isEmpty
                  ? AppRoutes.addressFormDefault
                  : AppRoutes.addressForm,
            ),
          ),
        ),
      ],
    );
  }

  static bool _anyDefault(List<SavedAddress> list) =>
      list.any((a) => a.isDefault);

  /// Asks first; the list refreshes on its own once it's gone.
  static Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final l = context.l10n;
    final ok = await showConfirm(
      context,
      title: l.removeAddressT,
      message: l.removeAddressB,
      confirmLabel: l.remove,
      destructive: true,
      icon: AppIcon.trash,
    );
    if (!ok || !context.mounted) return;
    final loader = ref.read(screenLoaderServiceProvider)..show();
    final ApiResult<void> r;
    try {
      r = await ref.read(addressRepositoryProvider).remove(id);
    } finally {
      loader.hide();
    }
    if (!context.mounted) return;
    r.when(
      success: (_) {
        ref.invalidate(shopAddressesProvider);
        AppToast.show(l.addressRemoved);
      },
      error: (e) => AppToast.error(apiErrorText(context, e)),
    );
  }
}

/// The area's name in the app's language.
String locationArea(BuildContext context, SavedAddress a) {
  final lang = Localizations.localeOf(context).languageCode == 'ar'
      ? 'ar'
      : 'en';
  return a.area.isEmpty
      ? ''
      : BK.optLabel('areas', areaToKit(a.area) ?? a.area, lang);
}

/// The name a saved address goes by: its label, else its kind, else its
/// building or area.
String locationLabel(BuildContext context, SavedAddress a) {
  final l = context.l10n;
  if (a.label.isNotEmpty) return a.label;
  return switch (a.kind) {
    'work' => l.addrWork,
    'home' => l.addrHome,
    _ when a.buildingName.isNotEmpty => a.buildingName,
    _ when locationArea(context, a).isNotEmpty => locationArea(context, a),
    _ => l.addrOther,
  };
}

/// Apartment, floor, building, street, zone: only the parts it has.
String locationDetails(AppLocalizations l, SavedAddress a) {
  final street = a.street.trim();
  return [
    if (a.unit.trim().isNotEmpty) l.unitShort(iso(a.unit.trim())),
    if (a.floor.trim().isNotEmpty) l.floorShort(iso(a.floor.trim())),
    if (a.buildingName.trim().isNotEmpty) iso(a.buildingName.trim()),
    if (a.building.trim().isNotEmpty) l.plateB(iso(a.building.trim())),
    if (street.isNotEmpty)
      RegExp(r'\bstreet\b|\bst\.|شارع', caseSensitive: false).hasMatch(street)
          ? iso(street)
          : l.plateS(iso(street)),
    if (a.zone.trim().isNotEmpty) l.plateZ(iso(a.zone.trim())),
  ].join(' · ');
}

/// One saved address: kind icon, "Label · Area" in bold, the details
/// under it, a check when it's the one in use, and ⋮.
class LocationRow extends StatelessWidget {
  const LocationRow({
    super.key,
    required this.address,
    required this.selected,
    required this.onSelect,
    required this.onEdit,
    required this.onDefault,
    required this.onDelete,
  });

  final SavedAddress address;
  final bool selected;
  final VoidCallback onSelect, onEdit, onDefault, onDelete;

  @override
  Widget build(BuildContext context) {
    final a = address;
    final l = context.l10n;
    final type = context.type;
    final label = locationLabel(context, a);
    final area = locationArea(context, a);
    final title = [
      label,
      if (area.isNotEmpty && area != label) area,
    ].join(l.listSep);
    final details = locationDetails(l, a);
    return Semantics(
      selected: selected,
      button: true,
      child: PressScale(
        scale: 0.98,
        onTap: onSelect,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 4, 12),
          decoration: BoxDecoration(
            color: selected ? CustomColors.goldSoft : CustomColors.card,
            borderRadius: BorderRadius.circular(Radii.md + 2),
            border: Border.all(
              color: selected ? CustomColors.goldLine : CustomColors.line,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? CustomColors.card : CustomColors.paper2,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Ic(
                  switch (a.kind) {
                    'work' => AppIcon.office,
                    'home' => AppIcon.home,
                    _ => AppIcon.pin,
                  },
                  size: 21,
                  color: selected ? CustomColors.goldInk : CustomColors.ink2,
                ),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.rowTitle.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          details,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.rowSub,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) ...[
                Gaps.x8,
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: CustomColors.goldInk,
                  ),
                  child: const Ic(
                    AppIcon.checkBold,
                    size: 14,
                    color: CustomColors.white,
                  ),
                ),
              ],
              _RowMenu(
                isDefault: a.isDefault,
                onEdit: onEdit,
                onDefault: onDefault,
                onDelete: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _Action { edit, makeDefault, delete }

class _RowMenu extends StatelessWidget {
  const _RowMenu({
    required this.isDefault,
    required this.onEdit,
    required this.onDefault,
    required this.onDelete,
  });

  final bool isDefault;
  final VoidCallback onEdit, onDefault, onDelete;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    PopupMenuItem<_Action> item(
      _Action v,
      AppIcon icon,
      String label, {
      Color color = CustomColors.ink,
    }) => PopupMenuItem<_Action>(
      value: v,
      height: 44,
      child: Row(
        children: [
          Ic(icon, size: 18, color: color),
          Gaps.x10,
          Flexible(
            child: Text(label, style: type.body.copyWith(color: color)),
          ),
        ],
      ),
    );
    return PopupMenuButton<_Action>(
      tooltip: l.addrMore,
      icon: const Ic(AppIcon.dots, size: 20, color: CustomColors.ink2),
      color: CustomColors.card,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      onSelected: (v) => switch (v) {
        _Action.edit => onEdit(),
        _Action.makeDefault => onDefault(),
        _Action.delete => onDelete(),
      },
      itemBuilder: (_) => [
        item(_Action.edit, AppIcon.edit, l.addrMenuEdit),
        if (!isDefault)
          item(_Action.makeDefault, AppIcon.checkCircle, l.addrSetDefault),
        item(
          _Action.delete,
          AppIcon.trash,
          l.addrMenuDelete,
          color: CustomColors.err,
        ),
      ],
    );
  }
}

/// "Show all my addresses ›".
class _ShowAll extends StatelessWidget {
  const _ShowAll({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return PressScale(
      scale: 0.98,
      onTap: onTap,
      semanticLabel: context.l10n.showAllAddresses,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            const Ic(AppIcon.list, size: 19, color: CustomColors.goldInk),
            Gaps.x10,
            Expanded(
              child: Text(
                context.l10n.showAllAddresses,
                style: type.rowTitle.copyWith(color: CustomColors.goldInk),
              ),
            ),
            const Ic(
              AppIcon.chev,
              size: 16,
              color: CustomColors.ink3,
              flip: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// The booking form's address: the chosen saved address (kind icon,
/// "Label · Area", the details from the API) and "Change", which opens
/// "Choose your location".
class BookingAddressCard extends StatelessWidget {
  const BookingAddressCard({
    super.key,
    required this.address,
    required this.onChange,
  });

  final SavedAddress address;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final a = address;
    final l = context.l10n;
    final type = context.type;
    final label = locationLabel(context, a);
    final area = locationArea(context, a);
    final title = [
      label,
      if (area.isNotEmpty && area != label) area,
    ].join(l.listSep);
    final details = locationDetails(l, a);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 12, 14),
      decoration: BoxDecoration(
        color: CustomColors.card,
        borderRadius: BorderRadius.circular(Radii.md + 2),
        border: Border.all(color: CustomColors.goldLine, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: CustomColors.goldSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Ic(
              switch (a.kind) {
                'work' => AppIcon.office,
                'home' => AppIcon.home,
                _ => AppIcon.pin,
              },
              size: 21,
              color: CustomColors.goldInk,
            ),
          ),
          Gaps.x12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: type.rowTitle.copyWith(fontWeight: FontWeight.w700),
                ),
                if (details.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(details, style: type.rowSub),
                  ),
              ],
            ),
          ),
          Gaps.x8,
          AppButton(
            size: ButtonSize.sm,
            variant: ButtonVariant.soft,
            label: l.addrChange,
            onPressed: onChange,
          ),
        ],
      ),
    );
  }
}
