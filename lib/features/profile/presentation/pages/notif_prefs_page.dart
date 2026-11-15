import 'package:flutter/material.dart';

import '../../../../core/theme/custom_colors.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/load_failed.dart';
import '../../../../core/widgets/controls.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../../../core/widgets/surfaces.dart';
import '../../domain/entities/account_entities.dart';
import '../providers/account_providers.dart';
import '../widgets/profile_parts.dart';
import '../../../../core/riverpod/pull_refresh.dart';

/// The prototype's `NotifPrefs`.
class NotifPrefsPage extends ConsumerWidget {
  const NotifPrefsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(accountStoreProvider);
    final data = async.value;
    final l = context.l10n;
    if (data == null) {
      if (!async.isLoading) {
        return async.hasError
            ? LoadFailedScreen(
                error: async.error!,
                title: context.l10n.notificationsT,
              )
            : const Screen(children: []);
      }
      return PageSkeleton(
        navTitle: l.notifications,
        children: const [
          Padding(
            padding: EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
            child: _PrefsSkeleton(),
          ),
        ],
      );
    }
    if (data.switches case final switches?) {
      return _ApiNotifPrefs(switches: switches);
    }
    final p = data.prefs;
    void set(AccountPrefs next) =>
        ref.read(accountStoreProvider.notifier).setPrefs(next);

    AppRow row(
      AppIcon icon,
      String title,
      bool on,
      ValueChanged<bool> onChanged, {
      String? sub,
    }) => AppRow(
      icon: icon,
      title: title,
      sub: sub,
      trail: AppToggle(on: on, label: title, onChanged: onChanged),
    );

    return Screen(
      children: [
        AppNavBar(title: l.notifications, titleAlways: true),
        AppScroll(
          onRefresh: () => pullRefresh(context, [accountStoreProvider.future]),
          children: [
            GapColumn(
              gap: 20,
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              children: [
                LabelledSection(
                  label: l.whatWeSend,
                  child: AppGroup(
                    children: [
                      AppRow(
                        icon: AppIcon.calCheck,
                        title: l.npBooking,
                        sub: l.npBookingB,
                        trail: AppToggle(
                          on: true,
                          disabled: true,
                          label: l.npBooking,
                          onChanged: (_) {},
                        ),
                      ),
                      row(
                        AppIcon.bell,
                        l.npReminders,
                        p.reminders,
                        (v) => set(p.copyWith(reminders: v)),
                        sub: l.npRemindersB,
                      ),
                      row(
                        AppIcon.gift,
                        l.npOffers,
                        p.offers,
                        (v) => set(p.copyWith(offers: v)),
                        sub: l.npOffersB,
                      ),
                    ],
                  ),
                ),
                LabelledSection(
                  label: l.howWeSend,
                  child: AppGroup(
                    children: [
                      row(
                        AppIcon.device,
                        l.npPush,
                        p.push,
                        (v) => set(p.copyWith(push: v)),
                      ),
                      row(
                        AppIcon.chat,
                        l.npSms,
                        p.sms,
                        (v) => set(p.copyWith(sms: v)),
                      ),
                      row(
                        AppIcon.mail,
                        l.npEmail,
                        p.email,
                        (v) => set(p.copyWith(email: v)),
                      ),
                    ],
                  ),
                ),
                Note(icon: AppIcon.info, text: l.npNote),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// The API's switches (`GET /notifications/settings`): the types the member
/// may turn off, worded by the server. Booking and account messages can't
/// be turned off, so they aren't listed.
class _ApiNotifPrefs extends ConsumerWidget {
  const _ApiNotifPrefs({required this.switches});

  final List<NotificationSwitch> switches;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Screen(
      children: [
        AppNavBar(title: l.notifications, titleAlways: true),
        AppScroll(
          onRefresh: () => pullRefresh(context, [accountStoreProvider.future]),
          children: [
            GapColumn(
              gap: 20,
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 0),
              children: [
                if (switches.isEmpty)
                  Note(icon: AppIcon.info, text: l.npApiEmpty)
                else ...[
                  LabelledSection(
                    label: l.whatWeSend,
                    child: AppGroup(
                      children: [
                        for (final x in switches)
                          AppRow(
                            icon: AppIcon.bell,
                            title: x.title,
                            sub: x.description.isEmpty ? null : x.description,
                            // Locked: always on, shown as such (no switch).
                            trail: x.locked
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Ic(
                                        AppIcon.lock,
                                        size: 14,
                                        color: CustomColors.ink3,
                                      ),
                                      Gaps.x4,
                                      Text(
                                        l.npAlwaysOn,
                                        style: context.type.small.copyWith(
                                          color: CustomColors.ink3,
                                        ),
                                      ),
                                    ],
                                  )
                                : AppToggle(
                                    on: x.enabled,
                                    label: x.title,
                                    onChanged: (v) => ref
                                        .read(accountStoreProvider.notifier)
                                        .setSwitch(x.key, v),
                                  ),
                          ),
                      ],
                    ),
                  ),
                  Note(icon: AppIcon.info, text: l.npNote),
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// The switches' groups while the account loads.
class _PrefsSkeleton extends StatelessWidget {
  const _PrefsSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.fromLTRB(6, 0, 6, 8),
        child: Skeleton(width: 110, height: 11, radius: 6),
      ),
      SkeletonGroup(rows: 4, trail: true),
      SizedBox(height: 20),
      Padding(
        padding: EdgeInsets.fromLTRB(6, 0, 6, 8),
        child: Skeleton(width: 90, height: 11, radius: 6),
      ),
      SkeletonGroup(rows: 2, trail: true),
    ],
  );
}
