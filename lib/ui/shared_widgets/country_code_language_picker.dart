import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../config/app_font.dart';
import '../../core/enum/country_code.dart';
import '../../helper/responsive.dart';

final selectedCountryCodeProvider =
    StateProvider.autoDispose<CountryCode>((ref) {
  return CountryCode.egypt;
});

class CountryCodeLanguagePicker extends ConsumerWidget {
  const CountryCodeLanguagePicker({
    super.key,
    this.onCountryCodeChanged,
    this.selectedCountry,
  });

  final Function(CountryCode)? onCountryCodeChanged;

  /// When set (e.g. register screen), drives the displayed flag/code so it
  /// stays in sync with parent state.
  final CountryCode? selectedCountry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    responsiveInit(context);
    final CountryCode displayCountry =
        selectedCountry ?? ref.watch(selectedCountryCodeProvider);
    final localeAr = Get.locale?.languageCode == 'ar';
    final dialLabel = localeAr && displayCountry.nameAr != null
        ? '${displayCountry.code} ${displayCountry.nameAr}'
        : displayCountry.code;

    return InkWell(
      onTap: () {
        _showPickerBottomSheet(context, ref, displayCountry);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              displayCountry.flagEmoji,
              style: const TextStyle(fontSize: 22),
            ),
            Gap(4),
            Text(
              dialLabel,
              style: AppFont.font14W600White.copyWith(color: Colors.black),
            ),
            Gap(4),
            Icon(
              Icons.arrow_drop_down,
              color: Colors.black,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showPickerBottomSheet(
    BuildContext context,
    WidgetRef ref,
    CountryCode current,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _CountryCodePicker(
          initialCountry: current,
          onCountryCodeChanged: (countryCode) {
            ref.read(selectedCountryCodeProvider.notifier).state = countryCode;
            onCountryCodeChanged?.call(countryCode);
          },
        );
      },
    );
  }
}

class _CountryCodePicker extends ConsumerStatefulWidget {
  const _CountryCodePicker({
    required this.initialCountry,
    this.onCountryCodeChanged,
  });

  final CountryCode initialCountry;
  final Function(CountryCode)? onCountryCodeChanged;

  @override
  ConsumerState<_CountryCodePicker> createState() => _CountryCodePickerState();
}

class _CountryCodePickerState extends ConsumerState<_CountryCodePicker> {
  late CountryCode _tempSelectedCountry;
  late FixedExtentScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _tempSelectedCountry = widget.initialCountry;
    final countries = CountryCode.values;
    final initialIndex = countries.indexOf(widget.initialCountry);
    _scrollController = FixedExtentScrollController(
      initialItem: initialIndex >= 0 ? initialIndex : 0,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    final countries = CountryCode.values;

    return Container(
      height: 350.0,
      decoration: BoxDecoration(
        color: AppColor.nearlyWhite,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 60),
                Text(
                  "Select Country Code".tr,
                  style: AppFont.font16W700Black,
                ),
                InkWell(
                  onTap: () {
                    ref.read(selectedCountryCodeProvider.notifier).state =
                        _tempSelectedCountry;
                    widget.onCountryCodeChanged?.call(_tempSelectedCountry);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "Done".tr,
                      style: AppFont.font12w500Grey2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: CupertinoPicker(
              scrollController: _scrollController,
              itemExtent: 60,
              onSelectedItemChanged: (value) {
                setState(() {
                  _tempSelectedCountry = countries[value];
                });
              },
              children: countries
                  .map((country) => Container(
                        alignment: Alignment.center,
                        height: 50,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              country.flagEmoji,
                              style: const TextStyle(fontSize: 26),
                            ),
                            Gap(16),
                            Text(
                              country.code,
                              style: AppFont.font15W700Black,
                            ),
                            Gap(8),
                            Text(
                              country.name,
                              style: AppFont.font14W500Black,
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
