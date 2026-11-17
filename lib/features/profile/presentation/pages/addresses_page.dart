import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/network/api_result.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../booking/presentation/widgets/visit_text.dart';
import '../../../booking/presentation/providers/booking_providers.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../domain/entities/account_entities.dart';
import '../providers/account_providers.dart';
import '../widgets/profile_parts.dart';
import '../../../../app/providers/refresh_actions.dart';

/// The prototype's `Addresses`.
class AddressesPage extends ConsumerWidget {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(savedAddressesProvider);
    final list = async.value;
    return Screen(
      children: [
        AppNavBar(title: l.savedAddresses, titleAlways: true),
        AppScroll(
          onRefresh: () => refreshAddresses(context),
          children: [
            if (list == null)
              if (failureOf([async]) case final e?)
              LoadFailed(error: e),
            if (list == null && async.isLoading)
              const SkeletonArea(
                child: Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: SkeletonList(count: 3, gap: 12),
                ),
              ),
            if (list != null)
              GapColumn(
                gap: 12,
                padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
                children: [
                  if (list.isEmpty)
                    Empty(
                      icon: AppIcon.pin,
                      title: l.noAddressesT,
                      body: l.noAddressesB,
                    )
                  else
                    for (final a in list) _AddressCard(address: a),
                  AppButton(
                    block: true,
                    variant: ButtonVariant.soft,
                    icon: AppIcon.plus,
                    label: l.addAddress,
                    onPressed: () => context.pushTo(AppRoutes.addressForm),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// `.addr-card`, with Edit and Delete.
class _AddressCard extends ConsumerStatefulWidget {
  const _AddressCard({required this.address});

  final SavedAddress address;

  @override
  ConsumerState<_AddressCard> createState() => _AddressCardState();
}

class _AddressCardState extends ConsumerState<_AddressCard> {
  bool _busy = false;

  void _edit() =>
      context.pushTo('${AppRoutes.addressForm}?id=${widget.address.id}');

  /// Asks first; the list refreshes on its own once it's gone.
  Future<void> _delete() async {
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
    // The confirm sheet has closed: the screen loader shows the delete.
    final loader = ref.read(screenLoaderServiceProvider)..show();
    final ApiResult<void> r;
    try {
      r = await ref.read(addressRepositoryProvider).remove(widget.address.id);
    } finally {
      loader.hide();
    }
    if (!mounted) return;
    setState(() => _busy = false);
    r.when(
      success: (_) {
        ref.invalidate(shopAddressesProvider);
        AppToast.show(l.addressRemoved);
      },
      error: (e) => AppToast.error(apiErrorText(context, e)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final address = widget.address;
    final a = address;
    final l = context.l10n;
    final type = context.type;
    // An unlabelled "other" address: its building, else its area (not a
    // bare "Other", QA r3).
    final label = a.label.isNotEmpty
        ? a.label
        : switch (a.kind) {
            'work' => l.addrWork,
            'home' => l.addrHome,
            _ when a.buildingName.isNotEmpty => a.buildingName,
            _ when context.fmt.l(a.area).isNotEmpty => context.fmt.l(a.area),
            _ => l.addrOther,
          };
    final line = [
      if (a.buildingName.isNotEmpty) iso(a.buildingName),
      context.fmt.l(a.area),
    ].join(l.listSep);
    final unit = a.unit.isEmpty ? '' : ' · ${l.unitShort(a.unit)}';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _edit,
      child: CssBox(
        color: CustomColors.card,
        radius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: CustomColors.line),
        shadows: Shadows.sh1,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 17),
        child: Row(
          children: [
            CssBox(
              width: 42,
              height: 42,
              color: CustomColors.paper2,
              radius: const BorderRadius.all(Radius.circular(13)),
              alignment: Alignment.center,
              child: Ic(
                switch (a.propertyType) {
                  'villa' => AppIcon.villa,
                  'office' => AppIcon.office,
                  'commercial' => AppIcon.store,
                  'other' => AppIcon.dots,
                  _ => AppIcon.apartment,
                },
                size: 22,
                color: CustomColors.ink2,
              ),
            ),
            Gaps.x14,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(label, style: type.rowTitle)),
                      if (a.isDefault) ...[
                        Gaps.x8,
                        SizedBox(
                          height: 22,
                          child: AppPill(
                            label: l.defaultLabel,
                            background: CustomColors.goldSoft,
                            foreground: CustomColors.goldInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(line, style: type.rowSub),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      // Only the parts it has (not "Zone  ·").
                      '${plateText(l, a.zone, a.street, a.building)}$unit',
                      style: CustomTextStyles.tabular(type.rowSub),
                    ),
                  ),
                  if (a.accessNotes.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        a.accessNotes.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.rowSub,
                      ),
                    ),
                ],
              ),
            ),
            Gaps.x10,
            Opacity(
              opacity: _busy ? 0.4 : 1,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  _RoundIcon(
                    icon: AppIcon.edit,
                    label: l.editAddress,
                    color: CustomColors.ink,
                    background: CustomColors.paper2,
                    onTap: _busy ? null : _edit,
                  ),
                  _RoundIcon(
                    icon: AppIcon.trash,
                    label: l.removeAddress,
                    color: CustomColors.err,
                    background: CustomColors.errSoft,
                    onTap: _busy ? null : _delete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A 36 px round icon button on a card.
class _RoundIcon extends StatelessWidget {
  const _RoundIcon({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final Color color, background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PressScale(
    scale: 0.9,
    semanticLabel: label,
    onTap: onTap,
    child: CssBox(
      width: 36,
      height: 36,
      color: background,
      radius: const BorderRadius.all(Radius.circular(18)),
      alignment: Alignment.center,
      child: Ic(icon, size: 17, color: color),
    ),
  );
}
