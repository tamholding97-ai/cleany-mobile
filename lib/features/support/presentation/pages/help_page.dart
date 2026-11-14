import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../profile/presentation/widgets/profile_parts.dart';
import '../../data/faq_data.dart';
import '../providers/support_providers.dart';
import '../widgets/contact_sheet.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// The prototype's `Help`.
class HelpPage extends ConsumerStatefulWidget {
  const HelpPage({super.key});

  @override
  ConsumerState<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends ConsumerState<HelpPage> {
  String _q = '';
  String? _open;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = context.fmt;
    final type = context.type;
    final qq = _q.trim().toLowerCase();
    bool hit(FaqItem x) =>
        qq.isEmpty ||
        fmt.l(x.question).toLowerCase().contains(qq) ||
        fmt.l(x.answer).toLowerCase().contains(qq);
    // Against the API: the dashboard's questions (`GET /support`), in the
    // app's language, in one list; the sample's are the prototype's.
    final api = ref.watch(useApiProvider);
    final help = api ? ref.watch(helpContentProvider) : null;
    final List<FaqCategory> faqs = api
        ? [
            if (help?.value?.faqs case final list? when list.isNotEmpty)
              FaqCategory(Bilingual(l.gHelp, l.gHelp), [
                for (final f in list)
                  FaqItem(
                    Bilingual(f.question, f.question),
                    Bilingual(f.answer, f.answer),
                  ),
              ]),
          ]
        : faqData;
    final cats = [
      for (var c = 0; c < faqs.length; c++)
        if (faqs[c].items.any(hit)) c,
    ];
    return ScrolledBuilder(
      threshold: 40,
      builder: (context, scrolled) => Screen(
        children: [
          AppNavBar(title: l.helpCenter, scrolled: scrolled),
          AppScroll(
            onRefresh: () => pullRefresh(context, [helpContentProvider.future]),
            children: [
              PageTitle(l.helpT),
              GapColumn(
                gap: 20,
                padding: const EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0),
                children: [
                  AppTextInput(
                    icon: AppIcon.search,
                    placeholder: l.searchHelp,
                    onChanged: (v) => setState(() => _q = v),
                  ),
                  if (help != null && help.isLoading && !help.hasValue)
                    const SkeletonArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(6, 0, 6, 8),
                            child: Skeleton(width: 120, height: 11, radius: 6),
                          ),
                          SkeletonGroup(rows: 4, leading: 0, lines: 1),
                          SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsets.fromLTRB(6, 0, 6, 8),
                            child: Skeleton(width: 90, height: 11, radius: 6),
                          ),
                          SkeletonGroup(rows: 3, leading: 0, lines: 1),
                        ],
                      ),
                    )
                  else if (help != null && help.hasError && !help.hasValue)
                    AppButton(
                      block: true,
                      variant: ButtonVariant.soft,
                      label: l.retry,
                      onPressed: () => ref.invalidate(helpContentProvider),
                    )
                  else if (api && faqs.isEmpty)
                    Empty(
                      icon: AppIcon.help,
                      title: l.faqEmptyT,
                      body: l.faqEmptyB,
                    )
                  else if (cats.isEmpty)
                    Empty(
                      icon: AppIcon.search,
                      title: l.noResultsT,
                      body: l.noResultsB,
                    )
                  else
                    for (final c in cats)
                      LabelledSection(
                        label: fmt.l(faqs[c].category),
                        child: _FaqGroup(
                          items: [
                            for (var i = 0; i < faqs[c].items.length; i++)
                              if (hit(faqs[c].items[i]))
                                (faqs[c].items[i], '$c:$i'),
                          ],
                          isOpen: (k) => _open == k || qq.isNotEmpty,
                          onToggle: (k) =>
                              setState(() => _open = _open == k ? null : k),
                        ),
                      ),
                  CssBox(
                    color: CustomColors.paper2,
                    radius: const BorderRadius.all(Radius.circular(22)),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Sparkle(size: 22),
                        Gaps.x12,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.stillNeedHelp,
                                style: type.body.weight(600),
                              ),
                              Text(
                                l.stillNeedHelpB,
                                style: type.small.copyWith(
                                  color: CustomColors.ink3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Gaps.x12,
                        AppButton(
                          size: ButtonSize.sm,
                          variant: ButtonVariant.ink,
                          label: l.contact,
                          onPressed: () => showContactSheet(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const EndSpace(small: true),
            ],
          ),
        ],
      ),
    );
  }
}

/// `.group` of `.faq`s: `.faq + .faq` is a full-width line, not the row
/// divider `AppGroup` draws.
class _FaqGroup extends StatelessWidget {
  const _FaqGroup({
    required this.items,
    required this.isOpen,
    required this.onToggle,
  });

  final List<(FaqItem, String)> items;
  final bool Function(String) isOpen;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final type = context.type;
    return CssBox(
      color: CustomColors.card,
      radius: const BorderRadius.all(Radius.circular(Radii.lg)),
      border: Border.all(color: CustomColors.line),
      shadows: Shadows.sh1,
      clip: true,
      padding: const EdgeInsets.all(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const AppDivider(),
            AppRow(
              title: fmt.l(items[i].$1.question),
              trail: AnimatedRotation(
                turns: isOpen(items[i].$2) ? .5 : 0,
                duration: const Duration(milliseconds: 300),
                curve: Motion.ease,
                child: const Ic(
                  AppIcon.caretDown,
                  size: 14,
                  color: CustomColors.ink4,
                ),
              ),
              onTap: () => onToggle(items[i].$2),
            ),
            if (isOpen(items[i].$2))
              FadeUp(
                duration: const Duration(milliseconds: 250),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    fmt.l(items[i].$1.answer),
                    style: type.bodyFont(
                      size: 14.5,
                      height: 1.6,
                      color: CustomColors.ink2,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
