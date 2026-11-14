import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/utils/app_message.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/pills.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/toast.dart';
import '../providers/support_providers.dart';

/// One-way feedback (`POST /feedback`): report an issue, suggest an
/// improvement or general feedback, 10–1000 characters. Nothing comes back
/// but a thank-you. Signed-in members only.
void showFeedbackSheet(BuildContext context) {
  showSheet<void>(
    context,
    label: context.l10n.feedbackT,
    builder: (ctx, close) => _Feedback(close: close),
  );
}

class _Feedback extends ConsumerStatefulWidget {
  const _Feedback({required this.close});

  final void Function([void]) close;

  @override
  ConsumerState<_Feedback> createState() => _FeedbackState();
}

class _FeedbackState extends ConsumerState<_Feedback> {
  final _message = TextEditingController();
  String _type = 'issue';
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = context.l10n;
    // The API's `limits.feedback.min` (10).
    final min = ref.read(supportLimitsProvider).value?.feedbackMin ?? 1;
    if (_message.text.trim().length < min) {
      setState(() => _err = l.fbTooShort);
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    final r = await ref
        .read(helpRepositoryProvider)
        .sendFeedback(type: _type, message: _message.text);
    if (!mounted) return;
    r.when(
      success: (_) {
        AppToast.show(l.fbThanks);
        widget.close();
      },
      error: (e) => setState(() {
        _busy = false;
        _err = localizedAppMessage(context, e.message);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final labels = {
      'issue': l.fbIssue,
      'improvement': l.fbImprovement,
      'general': l.fbGeneral,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.feedbackT, onClose: widget.close),
        SheetBody(
          gap: 16,
          children: [
            Text(
              l.feedbackSub,
              style: type.body.copyWith(color: CustomColors.ink2),
            ),
            ChipsRow(
              scroll: true,
              bleed: false,
              children: [
                for (final e in labels.entries)
                  AppChip(
                    label: e.value,
                    on: _type == e.key,
                    onTap: () => setState(() => _type = e.key),
                  ),
              ],
            ),
            AppTextArea(
              controller: _message,
              placeholder: l.fbPh,
              rows: 5,
              maxLength: ref.watch(supportLimitsProvider).value?.feedbackMax,
              error: _err != null,
            ),
            if (_err != null) FormError(message: _err),
            AppButton(
              block: true,
              variant: ButtonVariant.ink,
              loading: _busy,
              label: l.fbSend,
              onPressed: _send,
            ),
          ],
        ),
      ],
    );
  }
}
