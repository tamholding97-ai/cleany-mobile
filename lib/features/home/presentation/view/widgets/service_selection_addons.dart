import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/home/data/models/available_solots_model.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

double parseDriverOptionMoney(String? s) {
  if (s == null) return 0;
  final t = s.trim();
  if (t.isEmpty) return 0;
  return double.tryParse(t) ?? 0;
}

/// Block-level delivery / speed options (`driver_services` on slot row). Same card UI as before.
class BlockDeliverySpeedSection extends StatelessWidget {
  const BlockDeliverySpeedSection({
    super.key,
    required this.drivers,
    required this.selectedIndex,
    required this.onOptionChanged,
  });

  final List<DriverServiceOption> drivers;
  final int? selectedIndex;
  final void Function(int? optionIndex) onOptionChanged;

  @override
  Widget build(BuildContext context) {
    if (drivers.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery speed'.tr,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const Gap(8),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: drivers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final d = drivers[i];
              final selected = selectedIndex == i;
              return SizedBox(
                width: 118,
                child: Material(
                  color: selected
                      ? const Color(0xFFf5fafe)
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () => onOptionChanged(selected ? null : i),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? AppColor.backGroundColor
                              : Colors.grey.shade300,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizedText(
                              d.title, d.titleAr, context,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? AppColor.backGroundColor
                                  : const Color(0xFF1F2937),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            localizedText(
                              d.desc, d.descAr, context,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            '\$${parseDriverOptionMoney(d.price).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColor.backGroundColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Line items only (add-ons). Delivery options are shown separately above [AvailableSlotsForCompanyWidget].
class ServiceLineItemsAndDeliverySection extends StatelessWidget {
  const ServiceLineItemsAndDeliverySection({
    super.key,
    required this.careTitle,
    required this.items,
    required this.quantities,
    required this.onQuantityChanged,
  });

  final String careTitle;
  final List<ServiceLineItem> items;
  final Map<int, int> quantities;
  final void Function(int serviceItemId, int quantity) onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          careTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        const Gap(4),
        Text(
          'Select the treatment your items deserve.'.tr,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
        const Gap(14),
        ...items.map((item) {
          final sid = item.id;
          if (sid == null) return const SizedBox.shrink();
          final qty = quantities[sid] ?? 0;
          final unit = parseDriverOptionMoney(item.price);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ServiceLineCard(
              item: item,
              quantity: qty,
              unitPrice: unit,
              onQuantityChanged: (q) => onQuantityChanged(sid, q),
            ),
          );
        }),
      ],
    );
  }
}

class _ServiceLineCard extends StatelessWidget {
  const _ServiceLineCard({
    required this.item,
    required this.quantity,
    required this.unitPrice,
    required this.onQuantityChanged,
  });

  final ServiceLineItem item;
  final int quantity;
  final double unitPrice;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final img = item.image?.trim();
    final hasImg = img != null && img.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipOval(
            child: hasImg
                ? Image.network(
                    img,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholderIcon(),
                  )
                : _placeholderIcon(),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizedText(item.name, item.nameAr, context),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
                ...() {
                  final desc = localizedText(
                    item.description,
                    item.descriptionAr,
                    context,
                  ).trim();
                  if (desc.isEmpty) return <Widget>[];
                  return [
                    const Gap(4),
                    Text(
                      desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ];
                }(),
                const Gap(6),
                Text(
                  '\$${unitPrice.toStringAsFixed(2)} / pc',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColor.backGroundColor,
                  ),
                ),
              ],
            ),
          ),
          const Gap(8),
          _QtyStepper(
            quantity: quantity,
            onChanged: onQuantityChanged,
          ),
        ],
      ),
    );
  }

  Widget _placeholderIcon() {
    return Container(
      width: 44,
      height: 44,
      color: Colors.grey.shade200,
      child: Icon(
        Icons.inventory_2_outlined,
        color: Colors.grey.shade500,
        size: 22,
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({
    required this.quantity,
    required this.onChanged,
  });

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFf5fafe),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColor.backGroundColor.withOpacity(0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RoundBtn(
            icon: Icons.remove,
            enabled: quantity > 0,
            onTap: () => onChanged((quantity - 1).clamp(0, 9999)),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
          _RoundBtn(
            icon: Icons.add,
            enabled: true,
            onTap: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            icon,
            size: 18,
            color: enabled ? AppColor.backGroundColor : Colors.grey.shade400,
          ),
        ),
      ),
    );
  }
}
