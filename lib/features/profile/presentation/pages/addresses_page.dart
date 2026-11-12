import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../domain/entities/account_entities.dart';
import '../providers/account_providers.dart';
import '../widgets/profile_parts.dart';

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
          children: [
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

/// `.addr-card`.
class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address});

  final SavedAddress address;

  @override
  Widget build(BuildContext context) {
    final a = address;
    final l = context.l10n;
    final type = context.type;
    final label = a.label.isNotEmpty
        ? a.label
        : switch (a.kind) {
            'work' => l.addrWork,
            'other' => l.addrOther,
            _ => l.addrHome,
          };
    final line = [
      if (a.buildingName.isNotEmpty) iso(a.buildingName),
      context.fmt.l(a.area),
    ].join(l.listSep);
    final unit = a.unit.isEmpty ? '' : ' · ${l.unitShort(a.unit)}';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.pushTo('${AppRoutes.addressForm}?id=${a.id}'),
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
                      '${l.plateLine(a.zone, a.street, a.building)}$unit',
                      style: CustomTextStyles.tabular(type.rowSub),
                    ),
                  ),
                ],
              ),
            ),
            Gaps.x14,
            const Ic(AppIcon.edit, size: 16, color: CustomColors.ink4),
          ],
        ),
      ),
    );
  }
}
