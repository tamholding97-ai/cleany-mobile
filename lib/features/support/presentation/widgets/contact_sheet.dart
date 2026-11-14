import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/router/pending_link.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/css_paint.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/custom_text_styles.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/safe_launch.dart';
import '../../../../core/utils/i18n.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../domain/entities/support_entities.dart';
import '../providers/support_providers.dart';
import 'feedback_sheet.dart';

/// `openContact`: call, email, send a request and my requests, then the
/// office address. [context] is the page's, used after the sheet closes.
void showContactSheet(BuildContext context) {
  showSheet<void>(
    context,
    label: context.l10n.contactCleany,
    builder: (ctx, close) => _ContactSheet(page: context, close: close),
  );
}

class _ContactSheet extends ConsumerWidget {
  const _ContactSheet({required this.page, required this.close});

  final BuildContext page;
  final void Function([void]) close;

  /// Requests need an account; guests are asked to sign in.
  void _open(WidgetRef ref, String path) {
    final signedIn = ref.read(authSessionProvider).value ?? false;
    if (!signedIn) ref.read(pendingLinkProvider.notifier).keep(path);
    close();
    Future<void>.delayed(const Duration(milliseconds: 60), () {
      if (!page.mounted) return;
      page.pushTo(signedIn ? path : '${AppRoutes.authGate}?reason=request');
    });
  }

  Future<void> _copy(String value, String copied) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
      AppToast.show(copied, icon: AppIcon.copy);
    } catch (_) {
      AppToast.show(value, icon: AppIcon.info);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final office = ref.watch(sampleOfficeProvider);
    if (office == null) return _apiContact(context, ref);
    final l = context.l10n;
    final type = context.type;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(title: l.contactCleany, sub: l.contactSub, onClose: close),
        SheetBody(
          gap: 16,
          children: [
            CssBox(
              color: CustomColors.card,
              radius: const BorderRadius.all(Radius.circular(Radii.lg)),
              border: Border.all(color: CustomColors.line),
              shadows: Shadows.sh1,
              clip: true,
              padding: const EdgeInsets.all(1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ContactRow(
                    icon: AppIcon.call,
                    title: l.callUs,
                    value: office.phone,
                    mono: true,
                    copyLabel: l.copyNumber,
                    onOpen: () => safeLaunch(
                      _tel(office.phone),
                      extraSchemes: const {'tel'},
                    ),
                    onCopy: () => _copy(office.phone, l.copied),
                  ),
                  _ContactRow(
                    divider: true,
                    icon: AppIcon.mail,
                    title: l.emailUs,
                    value: office.email,
                    copyLabel: l.copyEmail,
                    onOpen: () => safeLaunch(
                      'mailto:${office.email}',
                      extraSchemes: const {'mailto'},
                    ),
                    onCopy: () => _copy(office.email, l.copied),
                  ),
                ],
              ),
            ),
            AppGroup(
              children: [
                AppRow(
                  icon: AppIcon.chat,
                  title: l.sendRequest,
                  sub: l.sendRequestB,
                  chevron: true,
                  onTap: () => _open(ref, AppRoutes.newTicket),
                ),
                AppRow(
                  icon: AppIcon.list,
                  title: l.myRequests,
                  sub: l.myRequestsB,
                  chevron: true,
                  onTap: () => _open(ref, AppRoutes.tickets),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Ic(
                      AppIcon.office,
                      size: 15,
                      color: CustomColors.ink3,
                    ),
                  ),
                  Gaps.x8,
                  Expanded(
                    child: Text(
                      context.fmt.l(office.address),
                      style: type.bodyFont(
                        size: 12.5,
                        height: 1.45,
                        color: CustomColors.ink3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Contact Support as the dashboard sets it (`GET /support` `contact`):
  /// its title, text, phone, WhatsApp, email, hours, address and tips (each
  /// only when set), then the support requests (`/support-requests`) and,
  /// signed in, feedback.
  Widget _apiContact(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    final signedIn = ref.watch(authSessionProvider).value ?? false;
    final help = ref.watch(helpContentProvider);
    final HelpContact? c = help.value?.contact;
    final email = c?.email ?? '';
    final phone = c?.phone, whatsapp = c?.whatsapp;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHead(
          title: (c?.title ?? '').isNotEmpty ? c!.title : l.contactCleany,
          sub: (c?.text ?? '').isNotEmpty ? c!.text : null,
          onClose: close,
        ),
        SheetBody(
          gap: 16,
          children: [
            if (help.isLoading && c == null)
              const SkeletonArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SkeletonCard(leading: 40, radius: Radii.lg),
                    SizedBox(height: 16),
                    SkeletonLines(lines: 3, height: 12),
                  ],
                ),
              )
            else if (help.hasError && c == null)
              AppButton(
                block: true,
                variant: ButtonVariant.soft,
                label: l.retry,
                onPressed: () => ref.invalidate(helpContentProvider),
              ),
            // Each way the dashboard offers (null: not offered, hidden).
            if (email.isNotEmpty || phone != null || whatsapp != null)
              CssBox(
                color: CustomColors.card,
                radius: const BorderRadius.all(Radius.circular(Radii.lg)),
                border: Border.all(color: CustomColors.line),
                shadows: Shadows.sh1,
                clip: true,
                padding: const EdgeInsets.all(1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (phone != null)
                      _ContactRow(
                        icon: AppIcon.call,
                        title: l.callUs,
                        value: phone,
                        mono: true,
                        copyLabel: l.copyNumber,
                        onOpen: () => safeLaunch(
                          _tel(phone),
                          extraSchemes: const {'tel'},
                        ),
                        onCopy: () => _copy(phone, l.copied),
                      ),
                    if (whatsapp != null)
                      _ContactRow(
                        divider: phone != null,
                        icon: AppIcon.chat,
                        title: 'WhatsApp',
                        value: whatsapp,
                        mono: true,
                        copyLabel: l.copyNumber,
                        onOpen: () => safeLaunch(
                          'https://wa.me/${whatsapp.replaceAll(RegExp(r'\D'), '')}',
                        ),
                        onCopy: () => _copy(whatsapp, l.copied),
                      ),
                    if (email.isNotEmpty)
                      _ContactRow(
                        divider: phone != null || whatsapp != null,
                        icon: AppIcon.mail,
                        title: l.emailUs,
                        value: email,
                        copyLabel: l.copyEmail,
                        onOpen: () => safeLaunch(
                          'mailto:$email',
                          extraSchemes: const {'mailto'},
                        ),
                        onCopy: () => _copy(email, l.copied),
                      ),
                  ],
                ),
              ),
            for (final (icon, line) in [
              (AppIcon.clock, c?.hours),
              (AppIcon.office, c?.address),
            ])
              if (line != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Ic(icon, size: 15, color: CustomColors.ink3),
                      ),
                      Gaps.x8,
                      Expanded(
                        child: Text(
                          line,
                          style: type.bodyFont(
                            size: 12.5,
                            height: 1.45,
                            color: CustomColors.ink3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            AppGroup(
              children: [
                AppRow(
                  icon: AppIcon.chat,
                  title: l.sendRequest,
                  sub: l.sendRequestB,
                  chevron: true,
                  onTap: () => _open(ref, AppRoutes.newTicket),
                ),
                AppRow(
                  icon: AppIcon.list,
                  title: l.myRequests,
                  sub: l.myRequestsB,
                  chevron: true,
                  onTap: () => _open(ref, AppRoutes.tickets),
                ),
              ],
            ),
            if (signedIn)
              AppGroup(
                children: [
                  AppRow(
                    icon: AppIcon.edit,
                    title: l.feedbackT,
                    sub: l.feedbackSub,
                    chevron: true,
                    onTap: () {
                      close();
                      Future<void>.delayed(
                        const Duration(milliseconds: 60),
                        () {
                          if (page.mounted) showFeedbackSheet(page);
                        },
                      );
                    },
                  ),
                ],
              ),
            if (c != null && c.tips.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GroupLabel(l.contactTips),
                  for (final t in c.tips)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Ic(
                              AppIcon.check,
                              size: 14,
                              color: CustomColors.ink3,
                            ),
                          ),
                          Gaps.x8,
                          Expanded(
                            child: Text(
                              t,
                              style: type.bodyFont(
                                size: 13.5,
                                height: 1.45,
                                color: CustomColors.ink2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// `.row.contact-row`: the row opens the phone or mail app, the button
/// copies. Its padding is on the sides the CSS writes for each direction.
class _ContactRow extends StatelessWidget {
  const _ContactRow({
    this.divider = false,
    required this.icon,
    required this.title,
    required this.value,
    this.mono = false,
    required this.copyLabel,
    required this.onOpen,
    required this.onCopy,
  });

  final bool divider, mono;
  final AppIcon icon;
  final String title, value, copyLabel;
  final VoidCallback onOpen, onCopy;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final rtl = context.isRtl;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: EdgeInsets.only(left: rtl ? 10 : 0, right: rtl ? 0 : 10),
      child: Row(
        children: [
          Expanded(
            child: FillPress(
              onTap: onOpen,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  rtl ? 0 : 16,
                  12,
                  rtl ? 16 : 0,
                  12,
                ),
                child: Row(
                  children: [
                    CssBox(
                      width: 36,
                      height: 36,
                      color: CustomColors.paper2,
                      radius: const BorderRadius.all(Radius.circular(11)),
                      alignment: Alignment.center,
                      child: Ic(icon, size: 19, color: CustomColors.ink2),
                    ),
                    Gaps.x14,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: type.rowTitle),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              value,
                              textDirection: mono ? TextDirection.ltr : null,
                              style: mono
                                  ? CustomTextStyles.tabular(type.rowSub)
                                  : type.rowSub,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Gaps.x14,
          AppIconButton(
            icon: AppIcon.copy,
            label: copyLabel,
            onPressed: onCopy,
          ),
        ],
      ),
    );
    if (!divider) return row;
    return Stack(
      children: [
        row,
        const PositionedDirectional(
          top: 0,
          start: 66,
          end: 0,
          child: SizedBox(
            height: 1,
            child: ColoredBox(color: CustomColors.line),
          ),
        ),
      ],
    );
  }
}

/// `tel:` with the digits and `+` only.
String _tel(String v) => 'tel:${v.replaceAll(RegExp(r'[^\d+]'), '')}';
