import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers/api_mode_provider.dart';
import '../../../../app/providers/auth_session_provider.dart';
import '../../../../app/providers/boot_provider.dart';
import '../../../../app/providers/guest_session_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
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
import '../../../../core/widgets/sheets.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../../../core/widgets/toast.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../legal/presentation/widgets/legal_sheet.dart';
import '../../../auth/presentation/viewmodels/current_user_viewmodel.dart';
import '../../../shop/presentation/viewmodels/shop_store.dart';
import '../../../support/presentation/providers/support_providers.dart';
import '../../../support/presentation/widgets/contact_sheet.dart';
import '../../../support/presentation/widgets/feedback_sheet.dart';
import '../providers/account_providers.dart';
import '../widgets/profile_parts.dart';
import '../../../../core/riverpod/pull_refresh.dart';
import '../../../../app/providers/refresh_actions.dart';

/// The prototype's `Profile`, for members and guests.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  /// A guest asked to sign in from here: `{ name: 'profile', tab: true }`
  /// brings them back to this tab.
  bool _returnHere = false;

  /// Asks first (QA B #10): signing out was one tap away.
  Future<void> _signOut() async {
    final l = context.l10n;
    final ok = await showConfirm(
      context,
      title: l.signOutConfirmT,
      message: l.signOutConfirmB,
      confirmLabel: l.signOut,
      cancelLabel: l.cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(authViewModelProvider.notifier).logout();
  }

  Future<void> _leaveGuest() => ref.read(guestSessionProvider.notifier).leave();

  void _gate(String reason) {
    _returnHere = true;
    askToSignIn(context, ref, reason: reason);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authSessionProvider, (previous, next) {
      if (_returnHere && previous?.value == false && next.value == true) {
        _returnHere = false;
        // After the router's own redirect to Home.
        Future<void>.delayed(const Duration(milliseconds: 100), () {
          if (!mounted) return;
          GoRouter.of(this.context).go(AppRoutes.profileTab);
        });
      }
    });
    final signedIn = ref.watch(authSessionProvider).value ?? false;
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.value;
    final known = ref.watch(visitorKnownProvider);
    return ScrolledBuilder(
      threshold: 40,
      builder: (context, scrolled) {
        final l = context.l10n;
        return Screen(
          children: [
            AppNavBar(back: false, title: l.tabProfile, scrolled: scrolled),
            AppScroll(
              onRefresh: () => pullRefresh(
                context,
                [
                  currentUserProvider.future,
                  accountStoreProvider.future,
                  supportStoreProvider.future,
                ],
                also: [() => refreshAddresses(context)],
              ),
              children: [
                PageTitle(l.tabProfile),
                if (signedIn && user != null)
                  _Member(user: user, onSignOut: _signOut)
                else if (!signedIn && known)
                  _Guest(onGate: _gate, onLeave: _leaveGuest)
                else if (!userAsync.hasError)
                  const _MemberSkeleton(),
                const EndSpace(),
              ],
            ),
          ],
        );
      },
    );
  }
}

const _body = EdgeInsets.fromLTRB(kGutter, 22, kGutter, 0);
const _top = EdgeInsets.fromLTRB(kGutter, 14, kGutter, 0);

/// [_Member] while the account loads: the card, then the settings.
class _MemberSkeleton extends StatelessWidget {
  const _MemberSkeleton();

  @override
  Widget build(BuildContext context) => const SkeletonArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: _top,
          child: SkeletonCard(
            leading: 64,
            leadingRadius: Radii.pill,
            padding: EdgeInsets.all(17),
            radius: 24,
          ),
        ),
        Padding(padding: _body, child: SkeletonGroup(rows: 4)),
        Padding(padding: _body, child: SkeletonGroup(rows: 3)),
      ],
    ),
  );
}

/// `.me-card`.
class _MeCard extends StatelessWidget {
  const _MeCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CssBox(
    color: CustomColors.card,
    radius: const BorderRadius.all(Radius.circular(24)),
    border: Border.all(color: CustomColors.line),
    shadows: Shadows.sh1,
    padding: const EdgeInsets.all(17),
    child: Row(children: children),
  );
}

/// A plain function, not a widget: `AppGroup` reads each row's icon for
/// where the divider starts.
AppRow _languageRow(BuildContext context) => AppRow(
  icon: AppIcon.translate,
  title: context.l10n.language,
  trail: Text(
    Localizations.localeOf(context).languageCode == 'ar'
        ? 'العربية'
        : 'English',
    style: context.type.small.copyWith(color: CustomColors.ink3),
  ),
  chevron: true,
  onTap: () => openLanguage(context),
);

AppRow _link(
  BuildContext context,
  AppIcon icon,
  String title,
  String path, {
  Widget? trail,
}) => AppRow(
  icon: icon,
  title: title,
  trail: trail,
  chevron: true,
  onTap: () => context.pushTo(path),
);

AppRow _contactRow(BuildContext context) => AppRow(
  icon: AppIcon.headset,
  title: context.l10n.contactCleany,
  chevron: true,
  onTap: () => showContactSheet(context),
);

List<AppRow> _legalRows(BuildContext context) => [
  AppRow(
    icon: AppIcon.clipboard,
    title: context.l10n.terms,
    chevron: true,
    onTap: () => showLegalDocument(context, 'terms'),
  ),
  AppRow(
    icon: AppIcon.shield,
    title: context.l10n.privacy,
    chevron: true,
    onTap: () => showLegalDocument(context, 'privacy'),
  ),
];

class _Member extends ConsumerWidget {
  const _Member({required this.user, required this.onSignOut});

  final UserEntity user;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final type = context.type;
    // Against the API feedback (`POST /feedback`) is offered too.
    final api = ref.watch(useApiProvider);
    final shopOn = ref.watch(shopEnabledProvider);
    final deletion = ref.watch(accountStoreProvider).value?.deletionDueAt;
    final open = (ref.watch(supportStoreProvider).value?.items ?? const [])
        .where((t) => t.isOpen)
        .length;
    final addrCount =
        (ref.watch(savedAddressesProvider).value ?? const []).length;
    final liveOrders = !shopOn
        ? 0
        : (ref.watch(shopStoreProvider).value?.orders ?? const [])
              .where((o) => o.isLive)
              .length;
    final muted = type.small.copyWith(color: CustomColors.ink3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: _top,
          child: _MeCard(
            children: [
              Avatar(name: user.name, gold: true, large: true),
              Gaps.x14,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: type.h3.size(18)),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.phone ?? '',
                            textDirection: TextDirection.ltr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CustomTextStyles.tabular(muted),
                          ),
                        ),
                        Gaps.x6,
                        const Ic(
                          AppIcon.sealFill,
                          size: 13,
                          color: CustomColors.gold,
                        ),
                      ],
                    ),
                    Text(
                      user.email,
                      style: muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (deletion != null)
          Padding(
            padding: _top,
            child: Note(
              icon: AppIcon.warning,
              tone: NoteTone.warn,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.deletionPending(context.fmt.dateYear(deletion))),
                  LinkButton(
                    label: l.cancelRequest,
                    onPressed: () async {
                      final cancelled = l.deletionCancelled;
                      await ref
                          .read(accountStoreProvider.notifier)
                          .cancelDeletion();
                      AppToast.show(cancelled);
                    },
                  ),
                ],
              ),
            ),
          ),
        GapColumn(
          gap: 20,
          padding: _body,
          children: [
            LabelledSection(
              label: l.gAccount,
              child: AppGroup(
                children: [
                  _link(
                    context,
                    AppIcon.user,
                    l.personalDetails,
                    AppRoutes.personal,
                  ),
                  _link(
                    context,
                    AppIcon.pin,
                    l.savedAddresses,
                    AppRoutes.addresses,
                    trail: Text(
                      '$addrCount',
                      style: type.small.copyWith(color: CustomColors.ink3),
                    ),
                  ),
                  _link(context, AppIcon.lock, l.security, AppRoutes.security),
                ],
              ),
            ),
            LabelledSection(
              label: l.gActivity,
              child: AppGroup(
                children: [
                  AppRow(
                    icon: AppIcon.history,
                    title: l.bookingHistory,
                    chevron: true,
                    onTap: () => context.goTab(AppRoutes.bookingsTab),
                  ),
                  if (shopOn)
                    _link(
                      context,
                      AppIcon.bag,
                      l.spMyOrders,
                      AppRoutes.shopOrders,
                      trail: liveOrders > 0 ? CountPill(liveOrders) : null,
                    ),
                  _link(
                    context,
                    AppIcon.receipt,
                    l.paymentsReceipts,
                    AppRoutes.payments,
                  ),
                ],
              ),
            ),
            LabelledSection(
              label: l.gPrefs,
              child: AppGroup(
                children: [
                  _languageRow(context),
                  _link(
                    context,
                    AppIcon.bell,
                    l.notifications,
                    AppRoutes.notifPrefs,
                  ),
                ],
              ),
            ),
            LabelledSection(
              label: l.gHelp,
              child: AppGroup(
                children: [
                  _link(context, AppIcon.help, l.helpCenter, AppRoutes.help),
                  _link(
                    context,
                    AppIcon.chat,
                    l.myRequests,
                    AppRoutes.tickets,
                    trail: open > 0 ? CountPill(open) : null,
                  ),
                  if (api)
                    AppRow(
                      icon: AppIcon.edit,
                      title: l.feedbackT,
                      chevron: true,
                      onTap: () => showFeedbackSheet(context),
                    ),
                  _contactRow(context),
                ],
              ),
            ),
            LabelledSection(
              label: l.gLegal,
              child: AppGroup(
                children: [
                  ..._legalRows(context),
                  AppRow(
                    icon: AppIcon.trash,
                    title: l.deleteAccount,
                    danger: true,
                    chevron: true,
                    onTap: () => context.pushTo(AppRoutes.deleteAccount),
                  ),
                ],
              ),
            ),
            AppButton(
              block: true,
              variant: ButtonVariant.soft,
              icon: AppIcon.signout,
              label: l.signOut,
              onPressed: onSignOut,
            ),
            const AppFoot(),
          ],
        ),
      ],
    );
  }
}

class _Guest extends StatelessWidget {
  const _Guest({required this.onGate, required this.onLeave});

  final void Function(String reason) onGate;
  final VoidCallback onLeave;

  AppRow _locked(AppIcon icon, String title, String reason) => AppRow(
    icon: icon,
    title: title,
    trail: const Ic(AppIcon.lock, color: CustomColors.ink3),
    onTap: () => onGate(reason),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: _top,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MeCard(
                children: [
                  CssBox(
                    width: 56,
                    height: 56,
                    color: CustomColors.paper2,
                    radius: const BorderRadius.all(Radius.circular(28)),
                    shadows: const [CssShadow.line(CustomColors.line2)],
                    alignment: Alignment.center,
                    child: const Ic(
                      AppIcon.user,
                      size: 26,
                      color: CustomColors.ink3,
                    ),
                  ),
                  Gaps.x14,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.guestName, style: type.h3.size(18)),
                        Text(
                          l.guestProfileB,
                          style: type.small.copyWith(color: CustomColors.ink3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Gaps.y12,
              AppButton(
                block: true,
                iconEnd: AppIcon.arrow,
                label: l.signInOrCreate,
                onPressed: () => onGate('profile'),
              ),
            ],
          ),
        ),
        GapColumn(
          gap: 20,
          padding: _body,
          children: [
            LabelledSection(
              label: l.gAccount,
              child: AppGroup(
                children: [
                  _locked(AppIcon.user, l.personalDetails, 'profile'),
                  _locked(AppIcon.pin, l.savedAddresses, 'address'),
                  _locked(AppIcon.receipt, l.paymentsReceipts, 'profile'),
                ],
              ),
            ),
            LabelledSection(
              label: l.gPrefs,
              child: AppGroup(children: [_languageRow(context)]),
            ),
            LabelledSection(
              label: l.gHelp,
              child: AppGroup(
                children: [
                  _link(context, AppIcon.help, l.helpCenter, AppRoutes.help),
                  _contactRow(context),
                ],
              ),
            ),
            LabelledSection(
              label: l.gLegal,
              child: AppGroup(children: _legalRows(context)),
            ),
            AppButton(
              block: true,
              variant: ButtonVariant.soft,
              icon: AppIcon.signout,
              label: l.leaveGuest,
              onPressed: onLeave,
            ),
            const AppFoot(),
          ],
        ),
      ],
    );
  }
}
