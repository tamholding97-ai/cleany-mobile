import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Additional time chips; [onConfirm] receives selected index (0..3).
class FeaturedExtendDurationWidget extends StatefulWidget {
  const FeaturedExtendDurationWidget({
    super.key,
    this.onCancel,
    required this.onConfirm,
    this.isSubmitting = false,
  });

  final VoidCallback? onCancel;
  final Future<void> Function(int selectedOptionIndex) onConfirm;
  final bool isSubmitting;

  static const List<Map<String, String>> timeOptions = [
    {'label': '30m', 'cost': '\$2'},
    {'label': '1h', 'cost': '\$4'},
    {'label': '2h', 'cost': '\$7'},
    {'label': '4h', 'cost': '\$12'},
  ];

  @override
  State<FeaturedExtendDurationWidget> createState() =>
      _FeaturedExtendDurationWidgetState();
}

class _FeaturedExtendDurationWidgetState
    extends State<FeaturedExtendDurationWidget> {
  int? _selectedTimeIndex;

  Future<void> _onConfirmTap() async {
    if (widget.isSubmitting) return;
    final i = _selectedTimeIndex;
    if (i == null) {
      return;
    }
    await widget.onConfirm(i);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Gap(16),
        Text(
          'SELECT ADDITIONAL PROCESSING TIME'.tr,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B5563),
            letterSpacing: 0.3,
          ),
        ),
        const Gap(12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey.shade400,
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: List.generate(
                  FeaturedExtendDurationWidget.timeOptions.length,
                  (index) {
                    final option = FeaturedExtendDurationWidget.timeOptions[index];
                    final isSelected = _selectedTimeIndex == index;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: index <
                                  FeaturedExtendDurationWidget.timeOptions.length - 1
                              ? 8
                              : 0,
                        ),
                        child: Material(
                          color: isSelected
                              ? AppColor.backGroundColor
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: widget.isSubmitting
                                ? null
                                : () => setState(() => _selectedTimeIndex = index),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: isSelected
                                    ? null
                                    : Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    option['label']!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '+${option['cost']}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isSelected
                                          ? Colors.white70
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Gap(14),
              SizedBox(
                width: double.infinity,
                child: Material(
                  color: AppColor.backGroundColor,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    onTap: (_selectedTimeIndex == null || widget.isSubmitting)
                        ? null
                        : _onConfirmTap,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: widget.isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: AccentButtonShimmerLoader(size: 22),
                              )
                            : Text(
                                'CONFIRM EXTRA TIME'.tr,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Gap(12),
        Material(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: widget.isSubmitting ? null : () => widget.onCancel?.call(),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.close, size: 18, color: Colors.grey.shade700),
                  const SizedBox(width: 6),
                  Text(
                    'CANCEL EXTENSION',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
