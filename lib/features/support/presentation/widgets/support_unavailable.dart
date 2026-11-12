import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import 'feedback_sheet.dart';

/// A support screen the API has no backend for yet (requests, ratings):
/// says so, and offers feedback (`POST /feedback`) instead.
class SupportUnavailablePage extends StatelessWidget {
  const SupportUnavailablePage({super.key, this.rating = false});

  /// The rating screen rather than the requests'.
  final bool rating;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Screen(
      children: [
        AppNavBar(title: rating ? null : l.myRequests, titleAlways: true),
        AppScroll(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(kGutter, 40, kGutter, 0),
              child: Empty(
                icon: rating ? AppIcon.star : AppIcon.chat,
                title: rating ? l.rateUnavailableT : l.reqUnavailableT,
                body: rating ? l.rateUnavailableB : l.reqUnavailableB,
                action: AppButton(
                  variant: ButtonVariant.ink,
                  label: l.feedbackT,
                  onPressed: () => showFeedbackSheet(context),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
