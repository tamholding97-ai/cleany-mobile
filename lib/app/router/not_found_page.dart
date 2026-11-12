import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/theme/custom_colors.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen.dart';
import 'app_routes.dart';

/// An address the app doesn't have (a mistyped or old link): one way back
/// home. Shows nothing of the member's.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    return Screen(
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.notFoundTitle, style: type.h2),
                Gaps.y8,
                Text(
                  l10n.notFoundBody,
                  textAlign: TextAlign.center,
                  style: type.body.copyWith(color: CustomColors.ink3),
                ),
                Gaps.y24,
                AppButton(
                  label: l10n.notFoundGoHome,
                  onPressed: () => context.go(AppRoutes.homeTab),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
