import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/safe_launch.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../domain/entities/legal_document.dart';
import '../providers/legal_providers.dart';

/// The Terms of use ([kind] `terms`) or the Privacy policy (`privacy`):
/// the page the API names (`GET /legal/{kind}` `url`) in the phone's
/// browser; without one, the API's own text in a sheet. Sample mode: the
/// prototype's website page.
void showLegalDocument(BuildContext context, String kind) {
  final c = ProviderScope.containerOf(context, listen: false);
  if (!c.read(useApiProvider)) {
    final lang = context.isRtl ? 'ar' : 'en';
    final page = kind == 'privacy' ? 'privacy' : 'terms';
    unawaited(safeLaunch('https://cleany.qa/$lang/$page'));
    return;
  }
  unawaited(() async {
    final doc = await c
        .read(legalDocumentProvider(kind).future)
        .then<LegalDocument?>((d) => d)
        .catchError((Object _) => null);
    if (doc?.url case final url?) {
      await safeLaunch(url);
      return;
    }
    if (!context.mounted) return;
    await showSheet<void>(
      context,
      builder: (ctx, close) =>
          LegalDocumentView(kind: kind, onClose: () => close()),
    );
  }());
}

/// One document's sheet content: its title and paragraphs.
class LegalDocumentView extends ConsumerWidget {
  const LegalDocumentView({
    super.key,
    required this.kind,
    required this.onClose,
    this.footer,
  });

  final String kind;
  final VoidCallback onClose;

  /// Under the text, e.g. the accept button.
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final doc = ref.watch(legalDocumentProvider(kind));
    final d = doc.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(
          title: d?.title ?? (kind == 'terms' ? l.terms : l.privacy),
          onClose: onClose,
        ),
        SheetBody(
          children: [
            if (d == null && doc.hasError)
              AppButton(
                block: true,
                variant: ButtonVariant.soft,
                label: l.retry,
                onPressed: () => ref.invalidate(legalDocumentProvider(kind)),
              )
            else if (d == null)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: SkeletonArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Skeleton(width: 180, height: 18, radius: 7),
                      Gaps.y12,
                      SkeletonLines(lines: 5, height: 13, gap: 9),
                      Gaps.y18,
                      Skeleton(width: 140, height: 18, radius: 7),
                      Gaps.y12,
                      SkeletonLines(lines: 4, height: 13, gap: 9),
                    ],
                  ),
                ),
              )
            else
              for (final p in _paragraphs(d.body)) ...[
                Gaps.y12,
                Text(
                  p.text,
                  style: p.heading
                      ? type.h3
                      : type.bodyFont(
                          size: 14.5,
                          height: 1.6,
                          color: CustomColors.ink2,
                        ),
                ),
              ],
            if (footer != null) ...[Gaps.y18, footer!],
          ],
        ),
      ],
    );
  }
}

/// Paragraphs split on blank lines; `# Heading` lines become headings and
/// the simple Markdown marks are dropped.
List<({String text, bool heading})> _paragraphs(String body) => [
  for (final raw in body.split(RegExp(r'\n\s*\n')))
    if (raw.trim().isNotEmpty)
      (
        text: raw
            .trim()
            .replaceFirst(RegExp(r'^#+\s*'), '')
            .replaceAll(RegExp(r'\*\*|__'), ''),
        heading: raw.trimLeft().startsWith('#'),
      ),
];
