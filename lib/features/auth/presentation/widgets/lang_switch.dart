import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/locale_provider.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';

/// The prototype's `LangSwitch`: stays left to right in both languages.
class LangSwitch extends ConsumerWidget {
  const LangSwitch({super.key, this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = Localizations.localeOf(context).languageCode;
    const radius = BorderRadius.all(Radius.circular(999));
    final box = CssBox(
      color: dark ? const Color(0x5917120E) : CustomColors.paper2,
      radius: radius,
      shadows: [
        CssShadow.line(dark ? const Color(0x2EF1E9DC) : CustomColors.line),
      ],
      padding: const EdgeInsets.all(3),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _button(ref, 'en', 'English', current, dark),
            _button(ref, 'ar', 'العربية', current, dark),
          ],
        ),
      ),
    );
    return dark ? Glass(blur: 12, radius: radius, child: box) : box;
  }

  Widget _button(
    WidgetRef ref,
    String code,
    String label,
    String current,
    bool dark,
  ) {
    final on = code == current;
    final style =
        (code == 'ar'
                ? const CustomTextStyles(true).bodyFont(size: 13, weight: 600)
                : const CustomTextStyles(false).bodyFont(size: 13, weight: 600))
            .copyWith(
              color: on
                  ? CustomColors.ink
                  : (dark ? const Color(0xB8F1E9DC) : CustomColors.ink3),
            );
    final bg = on
        ? (dark ? const Color(0xF2F1E9DC) : CustomColors.card)
        : (dark ? const Color(0x00F1E9DC) : const Color(0x00FFFDFA));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => ref.read(localeProvider.notifier).setLocale(Locale(code)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.ease,
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          boxShadow: on && !dark
              ? const [
                  BoxShadow(
                    offset: Offset(0, 1),
                    blurRadius: 3,
                    color: Color(0x261E1914),
                  ),
                ]
              : null,
        ),
        child: Text(label, style: style),
      ),
    );
  }
}
