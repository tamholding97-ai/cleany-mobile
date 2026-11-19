import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/responsive/responsive_size_config.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/design_tokens.dart';
import '../core/widgets/toast.dart';
import '../l10n/app_localizations.dart';
import 'providers/app_version_provider.dart';
import 'providers/language_refresh_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/offline_recovery.dart';
import 'providers/session_reset_provider.dart';
import 'providers/session_watch_provider.dart';
import 'router/app_router.dart';
import 'shell/reveal.dart';
import 'shell/splash.dart';
import 'shell/update/update_ui.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Wipes the previous member's in-memory state whenever a session ends.
    ref.watch(sessionResetProvider);
    // Re-fetches the API's content in the new language after a switch.
    ref.watch(languageRefreshProvider);
    // Signed out elsewhere: this one follows when it's looked at.
    ref.watch(sessionWatchProvider);
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeProvider);
    // Mirrors the resolution MaterialApp itself performs for `locale:`
    // below: needed because the theme is built before MaterialApp's own
    // `Localizations` ancestor exists.
    final effectiveLocale =
        locale ?? View.of(context).platformDispatcher.locale;
    final isArabic = effectiveLocale.languageCode == 'ar';

    return MaterialApp.router(
      title: 'Cleany',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(isArabic: isArabic),
      themeMode: ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      routerConfig: router,
      scrollBehavior: const _AppScrollBehavior(),
      // null (the default) means "follow the system locale".
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // Keeps `.w`/`.h` (core/extensions/num_extensions.dart) in sync
        // with the current screen size on every rebuild (rotation, etc).
        ResponsiveSizeConfig.instance.init(context);
        return SplashGate(
          // Whatever failed offline loads again when the connection is back.
          child: ConnectivityRecovery(
            child: _LangFade(
              languageCode: Localizations.localeOf(context).languageCode,
              child: RevealFrame(
                // Toasts and banners go in a layer over everything.
                child: AppOverlayLayer(
                  // A tap outside a field closes the keyboard: each field does
                  // it itself, when the finger lifts (`onTapUpOutside`,
                  // `core/widgets/fields.dart`). An app-wide tap handler here
                  // took part in every tap, the field's own included, and
                  // closed the keyboard the first tap had just opened; the
                  // field-side "raise the keyboard again" and "wake the caret"
                  // workarounds were only covering for it and are gone.
                  // Below the minimum version: the "Update required" page
                  // over every route and sheet.
                  child: Consumer(
                    builder: (context, ref, inner) => ForceUpdateLayer(
                      forced: ref.watch(forcedUpdateProvider),
                      child: inner!,
                    ),
                    child: _FocusAboveKeyboard(
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// `.scroll`: no bars, no Android glow.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Once the keyboard is up, the field being typed in is scrolled clear of
/// it and of a bottom bar riding on top of it.
class _FocusAboveKeyboard extends StatefulWidget {
  const _FocusAboveKeyboard({required this.child});

  final Widget child;

  @override
  State<_FocusAboveKeyboard> createState() => _FocusAboveKeyboardState();
}

class _FocusAboveKeyboardState extends State<_FocusAboveKeyboard>
    with WidgetsBindingObserver {
  double _inset = 0;
  Timer? _settle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final inset = View.of(context).viewInsets.bottom;
    if (inset > _inset) {
      _settle?.cancel();
      _settle = Timer(const Duration(milliseconds: 120), _reveal);
    }
    _inset = inset;
  }

  void _reveal() {
    final focused = FocusManager.instance.primaryFocus?.context;
    final box = focused != null && focused.mounted
        ? focused.findRenderObject()
        : null;
    if (box is! RenderBox || !box.attached) return;
    box.showOnScreen(
      rect: box.paintBounds.inflate(32),
      duration: const Duration(milliseconds: 220),
      curve: Motion.ease,
    );
  }

  @override
  void dispose() {
    _settle?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// `.app.lang-fade`: a soft dip when the language changes.
class _LangFade extends StatefulWidget {
  const _LangFade({required this.languageCode, required this.child});

  final String languageCode;
  final Widget child;

  @override
  State<_LangFade> createState() => _LangFadeState();
}

class _LangFadeState extends State<_LangFade>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );

  @override
  void didUpdateWidget(covariant _LangFade old) {
    super.didUpdateWidget(old);
    if (old.languageCode != widget.languageCode) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) {
      if (_c.value == 1) return child!;
      final t = Motion.ease.transform(_c.value);
      return Opacity(
        opacity: 0.2 + 0.8 * t,
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: 2 * (1 - t) + 0.0001,
            sigmaY: 2 * (1 - t) + 0.0001,
          ),
          child: child,
        ),
      );
    },
    child: widget.child,
  );
}
