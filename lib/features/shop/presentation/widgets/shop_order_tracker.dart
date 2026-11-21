import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/boot_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/sheets.dart';
import '../../domain/entities/shop_entities.dart';
import '../providers/shop_providers.dart';
import '../../../../core/utils/i18n.dart';
import '../viewmodels/shop_store.dart';
import 'shop_text.dart';

/// The customer's Shop orders as the server last sent them (`GET
/// /shop/orders`, kept fresh by the store's polling), or null before
/// they're read or with the Shop off.
final shopTrackerOrdersProvider = Provider<List<ShopOrder>?>((ref) {
  if (!ref.watch(shopEnabledProvider)) return null;
  final data = ref.watch(shopStoreProvider).value;
  if (data == null || !data.signedIn) return null;
  return data.orders;
});

/// The room the tracker takes above the tab bar while it shows: Home and
/// the Shop add it under their content so nothing hides behind it.
class ShopTrackerInset extends Notifier<double> {
  @override
  double build() => 0;

  void set(double v) {
    if (state != v) state = v;
  }
}

final shopTrackerInsetProvider = NotifierProvider<ShopTrackerInset, double>(
  ShopTrackerInset.new,
);

/// Room under a screen's content for the tracker, while it shows.
class TrackerSpace extends ConsumerWidget {
  const TrackerSpace({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AnimatedContainer(
    duration: const Duration(milliseconds: 250),
    height: ref.watch(shopTrackerInsetProvider),
  );
}

/// Placed → Confirmed → On the way → Delivered: 0..3.
int shopTrackerStep(String status) => switch (status) {
  ShopStatus.placed => 0,
  ShopStatus.confirmed || ShopStatus.packed => 1,
  ShopStatus.out => 2,
  ShopStatus.delivered => 3,
  _ => 0,
};

/// The live Shop order, pinned just above the tab bar on Home and the
/// Shop: its status from the API, a thin four-step progress and "Track ›".
/// Two or more: "2 orders in progress" opens a list. Delivered: green
/// "Delivered ✓" for about 3 s, then it slides away; cancelled: it goes.
class ShopOrderTracker extends ConsumerStatefulWidget {
  const ShopOrderTracker({super.key, required this.visible});

  /// On Home or the Shop tab (not over other screens).
  final bool visible;

  /// The card's height plus its gap, for the screens' bottom padding.
  static const inset = 80.0;

  @override
  ConsumerState<ShopOrderTracker> createState() => _ShopOrderTrackerState();
}

class _ShopOrderTrackerState extends ConsumerState<ShopOrderTracker> {
  ShopOrder? _delivered;
  Timer? _clear;
  Set<String> _live = {};
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    // Back in the app: read the orders again.
    _life = AppLifecycleListener(onResume: _refresh);
    _live = {
      for (final o in ref.read(shopTrackerOrdersProvider) ?? [])
        if (o.isLive) o.id,
    };
  }

  @override
  void dispose() {
    _life.dispose();
    _clear?.cancel();
    super.dispose();
  }

  void _refresh() {
    if (ref.read(shopTrackerOrdersProvider) == null) return;
    unawaited(ref.read(shopStoreProvider.notifier).refresh());
  }

  void _onOrders(List<ShopOrder>? orders) {
    final list = orders ?? const <ShopOrder>[];
    final live = {
      for (final o in list)
        if (o.isLive) o.id,
    };
    // One that was on its way and now is delivered: a moment of green.
    for (final o in list) {
      if (_live.contains(o.id) && o.status == ShopStatus.delivered) {
        _clear?.cancel();
        setState(() => _delivered = o);
        _clear = Timer(const Duration(seconds: 3), () {
          if (mounted) setState(() => _delivered = null);
        });
      }
    }
    _live = live;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(shopTrackerOrdersProvider, (_, next) => _onOrders(next));
    // A push or notice about an order: read them again.
    ref.listen(shopOrderEventsProvider, (_, _) => _refresh());
    final orders = ref.watch(shopTrackerOrdersProvider) ?? const [];
    final live = [
      for (final o in orders)
        if (o.isLive) o,
    ];
    final done = _delivered;
    final show = widget.visible && (live.isNotEmpty || done != null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(shopTrackerInsetProvider.notifier)
            .set(show ? ShopOrderTracker.inset : 0);
      }
    });
    final Widget card = live.length >= 2
        ? _Bar(
            key: const ValueKey('many'),
            icon: AppIcon.package,
            title: context.l10n.spOrdersInProgress(live.length),
            step: null,
            moving: true,
            onTap: () => _showList(live),
          )
        : live.length == 1
        ? _Bar(
            key: ValueKey('one-${live.first.id}'),
            icon: live.first.status == ShopStatus.out
                ? AppIcon.truck
                : AppIcon.package,
            title: _title(context, live.first),
            // The shop, with several: "Lulu Hypermarket".
            sub: live.first.store == null
                ? null
                : context.fmt.l(live.first.store!.name),
            step: shopTrackerStep(live.first.status),
            moving: true,
            onTap: () => context.pushTo(AppRoutes.shopOrderOf(live.first.id)),
          )
        : done != null
        ? _Bar(
            key: const ValueKey('done'),
            icon: AppIcon.checkBold,
            title: '${context.l10n.spStDelivered} ✓',
            step: 3,
            moving: false,
            done: true,
            onTap: () => context.pushTo(AppRoutes.shopOrderOf(done.id)),
          )
        : const SizedBox.shrink();
    return AnimatedSlide(
      offset: show ? Offset.zero : const Offset(0, 1.6),
      duration: const Duration(milliseconds: 320),
      curve: Motion.ease,
      child: AnimatedOpacity(
        opacity: show ? 1 : 0,
        duration: const Duration(milliseconds: 240),
        child: IgnorePointer(
          ignoring: !show,
          child: show
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(kGutter, 0, kGutter, 8),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: card,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  /// The API's own words (`statusLabel`), with the driver once known.
  static String _title(BuildContext context, ShopOrder o) {
    final label = o.statusLabel?.trim();
    final base = label != null && label.isNotEmpty
        ? label
        : context.orderTitle(o);
    final driver = o.driverName?.trim();
    return o.status == ShopStatus.out &&
            driver != null &&
            driver.isNotEmpty &&
            !base.contains(driver)
        ? '$base · $driver'
        : base;
  }

  void _showList(List<ShopOrder> live) {
    final l = context.l10n;
    showSheet<void>(
      context,
      label: l.spOrdersInProgress(live.length),
      builder: (sheetContext, close) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHead(title: l.spOrdersInProgress(live.length), onClose: close),
          SheetBody(
            gap: 8,
            children: [
              for (final o in live)
                _Bar(
                  icon: o.status == ShopStatus.out
                      ? AppIcon.truck
                      : AppIcon.package,
                  title: _title(sheetContext, o),
                  sub: o.store == null
                      ? o.ref
                      : '${context.fmt.l(o.store!.name)} · ${o.ref}',
                  step: shopTrackerStep(o.status),
                  moving: false,
                  onTap: () {
                    close();
                    context.pushTo(AppRoutes.shopOrderOf(o.id));
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    super.key,
    required this.icon,
    required this.title,
    required this.step,
    required this.moving,
    required this.onTap,
    this.sub,
    this.done = false,
  });

  final AppIcon icon;
  final String title;
  final String? sub;

  /// 0..3, or null for no progress line ("2 orders in progress").
  final int? step;
  final bool moving, done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final l = context.l10n;
    final accent = done ? CustomColors.ok : CustomColors.gold;
    return Semantics(
      button: true,
      label: title,
      child: PressScale(
        scale: 0.98,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 12, 10),
          decoration: BoxDecoration(
            color: done ? CustomColors.okSoft : CustomColors.night,
            borderRadius: BorderRadius.circular(Radii.lg),
            boxShadow: const [
              BoxShadow(
                color: Color(0x4D19130F),
                blurRadius: 24,
                offset: Offset(0, 10),
                spreadRadius: -10,
              ),
            ],
          ),
          child: Row(
            children: [
              _Pulse(
                on: moving && !done,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: done ? CustomColors.ok : CustomColors.night3,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Ic(
                    icon,
                    size: 20,
                    color: done ? CustomColors.white : CustomColors.gold,
                  ),
                ),
              ),
              Gaps.x12,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.rowTitle.copyWith(
                        color: done ? CustomColors.ok : CustomColors.nightFg,
                      ),
                    ),
                    if (sub != null)
                      Text(
                        sub!,
                        style: type.rowSub.copyWith(
                          color: CustomColors.nightFg2,
                        ),
                      ),
                    if (step != null) ...[
                      Gaps.y8,
                      _Steps(step: step!, color: accent, done: done),
                    ],
                  ],
                ),
              ),
              if (!done) ...[
                Gaps.x10,
                Text(
                  l.spTrack,
                  style: type.bodyFont(
                    size: 13.5,
                    weight: 650,
                    color: CustomColors.gold,
                  ),
                ),
                const SizedBox(width: 2),
                const Ic(
                  AppIcon.chev,
                  size: 13.5,
                  color: CustomColors.gold,
                  flip: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Four thin segments: Placed, Confirmed, On the way, Delivered.
class _Steps extends StatelessWidget {
  const _Steps({required this.step, required this.color, required this.done});

  final int step;
  final Color color;
  final bool done;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < 4; i++) ...[
        if (i > 0) const SizedBox(width: 4),
        Expanded(
          child: AnimatedContainer(
            key: ValueKey('tracker-step-$i'),
            duration: const Duration(milliseconds: 300),
            height: 3,
            decoration: BoxDecoration(
              color: i <= step
                  ? color
                  : (done ? CustomColors.line2 : CustomColors.nightLine),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    ],
  );
}

/// A soft pulse while the order moves; still with reduced motion.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final run = widget.on && !MediaQuery.disableAnimationsOf(context);
    if (run && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!run && _c.isAnimating) {
      _c.stop();
      _c.value = 0;
    }
    return ScaleTransition(
      scale: Tween(
        begin: 1.0,
        end: 1.07,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}
