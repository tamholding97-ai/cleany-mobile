import 'dart:async';

import '../../../../core/services/notification_prompt.dart';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/boot_provider.dart';
import '../../../../app/providers/guest_session_provider.dart';
import '../../../../app/router/app_page.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/shell/reveal.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/fields.dart';
import '../../../../core/widgets/icons.dart';
import '../../../../core/widgets/media.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/sheets.dart';
import '../../../legal/presentation/widgets/legal_sheet.dart';
import '../widgets/lang_switch.dart';

class _Slide {
  const _Slide(this.img, this.pos, this.eyebrow, this.title, this.body);

  final String img;
  final String pos;
  final String eyebrow, title, body;
}

/// The prototype's `Welcome`: three full-bleed slides, tap sides to move.
class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 5200);
  int _i = 0;
  bool _paused = false;
  late final _bar = AnimationController(vsync: this, duration: _duration)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _go(1);
    });

  bool get _hold => _paused || ref.read(bootProvider) == BootPhase.splash;

  void _go(int dirn) {
    setState(() => _i = (_i + dirn + 3) % 3);
    _restart();
  }

  void _restart() {
    if (_hold) {
      _bar.value = 0;
    } else {
      _bar.forward(from: 0);
    }
  }

  @override
  void initState() {
    super.initState();
    // Shown after the splash (signing out): nothing else will start it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_hold) _bar.forward();
    });
    // Once per install, once Welcome is visible (not under the splash).
    askNotificationsWhenVisible(ref, () => mounted);
  }

  @override
  void dispose() {
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(bootProvider, (_, next) {
      if (next != BootPhase.splash && !_paused && !_bar.isAnimating) {
        _bar.forward();
      }
    });
    final l = context.l10n;
    final type = context.type;
    final sat = MediaQuery.paddingOf(context).top;
    final sab = MediaQuery.paddingOf(context).bottom;
    final slides = [
      _Slide('ob-1', '52% 30%', l.ob1E, l.ob1T, l.ob1B),
      _Slide('ob-2', '50% 50%', l.ob2E, l.ob2T, l.ob2B),
      _Slide('ob-3', '50% 40%', l.ob3E, l.ob3T, l.ob3B),
    ];
    final s = slides[_i];
    final rtl = context.isRtl;

    return Screen(
      dark: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RevealMedia(
            child: Stack(
              fit: StackFit.expand,
              children: [
                for (var j = 0; j < slides.length; j++)
                  _ObImage(slide: slides[j], on: j == _i),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x990F0B08),
                        Color(0x000F0B08),
                        Color(0x000F0B08),
                        Color(0xBD0F0B08),
                        Color(0xFF120E0B),
                      ],
                      stops: [0, 0.2, 0.34, 0.58, 0.84],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: MediaQuery.sizeOf(context).height * 0.48,
            child: LayoutBuilder(
              builder: (context, c) => GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapDown: (_) {
                  _paused = true;
                  _bar.stop();
                },
                onTapUp: (d) {
                  _paused = false;
                  final x = d.localPosition.dx;
                  final startSide = rtl
                      ? x > c.maxWidth * 0.35
                      : x < c.maxWidth * 0.35;
                  _go(startSide ? -1 : 1);
                },
                onTapCancel: () {
                  _paused = false;
                  if (!_hold) _bar.forward();
                },
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Reveal(
                index: 0,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(kGutter, sat + 12, kGutter, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          for (var j = 0; j < 3; j++) ...[
                            if (j > 0) const SizedBox(width: 5),
                            Expanded(child: _Bar(j, _i, _bar)),
                          ],
                        ],
                      ),
                      Gaps.y16,
                      Row(
                        children: [
                          const Logo(height: 30),
                          const Spacer(),
                          const LangSwitch(dark: true),
                          Gaps.x12,
                          // Past the slides to sign in (QA B #22).
                          LinkButton(
                            label: l.skip,
                            color: Colors.white,
                            onPressed: () => context.pushTo(AppRoutes.signIn),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Reveal(
                index: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: kGutter),
                  child: FadeUp(
                    key: ValueKey(_i),
                    duration: const Duration(milliseconds: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Eyebrow(
                          '${l.stepN(_i + 1, 3)} · ${s.eyebrow}',
                          onDark: true,
                        ),
                        Gaps.y12,
                        BalancedText(
                          s.title,
                          style: type.display(
                            rtl ? 34 : 40,
                            color: CustomColors.white,
                          ),
                        ),
                        Gaps.y10,
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 330),
                          child: Text(
                            s.body,
                            style: type.bodyFont(
                              size: 16,
                              height: 1.5,
                              color: const Color(0xD1F1E9DC),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Reveal(
                index: 2,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(kGutter, 22, kGutter, sab + 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppButton(
                        block: true,
                        label: l.createAccount,
                        iconEnd: AppIcon.arrow,
                        onPressed: () => context.pushTo(AppRoutes.signUp),
                      ),
                      Gaps.y10,
                      AppButton(
                        block: true,
                        variant: ButtonVariant.ghost,
                        onDark: true,
                        label: l.signIn,
                        onPressed: () => context.pushTo(AppRoutes.signIn),
                      ),
                      Gaps.y10,
                      const SizedBox(height: 2),
                      Center(
                        child: LinkButton(
                          label: l.continueGuest,
                          iconEnd: AppIcon.arrow,
                          color: CustomColors.nightFg,
                          fontSize: 14,
                          fontWeight: 650,
                          gap: 6,
                          onPressed: () => unawaited(
                            ref
                                .read(guestSessionProvider.notifier)
                                .continueAsGuest(),
                          ),
                        ),
                      ),
                      Gaps.y10,
                      _Legal(onOpen: (w) => showLegalDocument(context, w)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ObImage extends StatelessWidget {
  const _ObImage({required this.slide, required this.on});

  final _Slide slide;
  final bool on;

  @override
  Widget build(BuildContext context) {
    // `opacity 1.1s ease`, `transform 7s linear`, each its own way.
    return AnimatedOpacity(
      opacity: on ? 1 : 0,
      duration: const Duration(milliseconds: 1100),
      curve: Motion.ease,
      child: AnimatedScale(
        scale: on ? 1 : 1.08,
        duration: const Duration(seconds: 7),
        curve: Curves.linear,
        child: Image.asset(
          'assets/images/${slide.img}.webp',
          fit: BoxFit.cover,
          alignment: photoPos(slide.pos),
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar(this.j, this.i, this.progress);

  final int j, i;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: SizedBox(
      height: 3,
      child: ColoredBox(
        color: const Color(0x47F1E9DC),
        child: AnimatedBuilder(
          animation: progress,
          builder: (context, _) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: j < i
                ? 1
                : j == i
                ? progress.value
                : 0,
            child: const ColoredBox(color: CustomColors.nightFg),
          ),
        ),
      ),
    ),
  );
}

class _Legal extends StatelessWidget {
  const _Legal({required this.onOpen});

  final void Function(String which) onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = context.type;
    final base = type.bodyFont(
      size: 11.5,
      height: 1.5,
      color: const Color(0x8CF1E9DC),
    );
    final link = base.copyWith(
      color: const Color(0xE0F1E9DC),
      decoration: TextDecoration.underline,
      decorationColor: const Color(0xE0F1E9DC),
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: '${l.agreePre} '),
          TextSpan(
            text: l.terms,
            style: link,
            recognizer: TapGestureRecognizer()..onTap = () => onOpen('terms'),
          ),
          TextSpan(text: l.andJoin),
          TextSpan(
            text: l.privacy,
            style: link,
            recognizer: TapGestureRecognizer()..onTap = () => onOpen('privacy'),
          ),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// The prototype's `openLegal`: its draft text, for the sample. Screens
/// call `showLegalDocument`, which shows the API's document in API mode.
void openLegal(BuildContext context, String which) {
  final terms = which == 'terms';
  final l = context.l10n;
  showSheet<void>(
    context,
    tall: true,
    label: terms ? l.terms : l.privacy,
    builder: (context, close) {
      final type = context.type;
      final keys = terms
          ? ['terms_1', 'terms_2', 'terms_3', 'terms_4']
          : ['privacy_1', 'privacy_2', 'privacy_3', 'privacy_4'];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHead(title: terms ? l.terms : l.privacy, onClose: close),
          SheetBody(
            children: [
              Note(tone: NoteTone.gold, text: l.legalPlaceholder),
              for (final k in keys) ...[
                Gaps.y18,
                Text(context.t('${k}_t'), style: type.h3),
                Gaps.y6,
                Text(
                  context.t('${k}_b'),
                  style: type.bodyFont(
                    size: 14.5,
                    height: 1.6,
                    color: CustomColors.ink2,
                  ),
                ),
              ],
            ],
          ),
        ],
      );
    },
  );
}
