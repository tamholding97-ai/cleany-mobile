import 'package:flutter/material.dart';

import '../../../../app/providers/app_info_provider.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/locale_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/pending_link.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/safe_launch.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/surfaces.dart';

/// `.large-title` with the inline `padding-top: 0` these screens use; the
/// [trailing] sits on its last line (`align-items: flex-end`).
class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: Text(title, style: context.type.largeTitle)),
        ?trailing,
      ],
    ),
  );
}

/// `.stack.gap-N`: a column whose children are stretched, N apart.
class GapColumn extends StatelessWidget {
  const GapColumn({
    super.key,
    required this.gap,
    required this.children,
    this.padding,
  });

  final double gap;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding ?? EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          children[i],
        ],
      ],
    ),
  );
}

/// `<section>` of a labelled group.
class LabelledSection extends StatelessWidget {
  const LabelledSection({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [GroupLabel(label), child],
  );
}

/// `.count-pill`.
class CountPill extends StatelessWidget {
  const CountPill(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 22),
    height: 22,
    padding: const EdgeInsets.symmetric(horizontal: 7),
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: CustomColors.goldSoft,
      borderRadius: BorderRadius.all(Radius.circular(11)),
    ),
    child: Text(
      '$count',
      style: context.type.bodyFont(
        size: 12,
        weight: 700,
        color: CustomColors.goldInk,
      ),
    ),
  );
}

/// `.app-foot`.
class AppFoot extends StatelessWidget {
  const AppFoot({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = context.type.bodyFont(size: 12, color: CustomColors.ink4);
    const gap = SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          const Logo(height: 26),
          gap,
          // The installed build's own version (not a number in the text).
          Consumer(
            builder: (context, ref, _) => Text(
              l.versionLine(ref.watch(appInfoProvider).value?.version ?? ''),
              style: style,
              textAlign: TextAlign.center,
            ),
          ),
          gap,
          Text(l.groupLine, style: style, textAlign: TextAlign.center),
          gap,
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => safeLaunch('https://sayndtech.com'),
            child: Text(
              '${l.madeBy} sayndtech',
              textAlign: TextAlign.center,
              style: style.weight(600).copyWith(color: CustomColors.ink3),
            ),
          ),
        ],
      ),
    );
  }
}

/// `askToSignIn`: keeps [path] (when there is one) and opens the gate.
void askToSignIn(
  BuildContext context,
  WidgetRef ref, {
  String? path,
  required String reason,
}) {
  closeAllSheets(context);
  if (path != null) ref.read(pendingLinkProvider.notifier).keep(path);
  context.pushTo('${AppRoutes.authGate}?reason=$reason');
}

/// `openLanguage`.
void openLanguage(BuildContext context) {
  showSheet<void>(
    context,
    label: context.l10n.language,
    builder: (ctx, close) => _LanguageSheet(close: close),
  );
}

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet({required this.close});

  final void Function([void]) close;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current = Localizations.localeOf(context).languageCode;
    final notifier = ref.read(localeProvider.notifier);
    void choose(String code) {
      close();
      Future<void>.delayed(
        const Duration(milliseconds: 180),
        () => notifier.setLocale(Locale(code)),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.language, onClose: close),
        SheetBody(
          gap: 8,
          children: [
            RadioCard(
              on: current == 'en',
              onTap: () => choose('en'),
              icon: AppIcon.translate,
              title: 'English',
              sub: 'English',
            ),
            RadioCard(
              on: current == 'ar',
              onTap: () => choose('ar'),
              icon: AppIcon.translate,
              title: 'العربية',
              sub: l.rtlNote,
            ),
          ],
        ),
      ],
    );
  }
}
