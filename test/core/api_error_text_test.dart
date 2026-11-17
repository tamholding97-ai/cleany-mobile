import 'dart:io';

import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/app_message.dart';
import 'package:cleany/core/widgets/toast.dart';
import 'package:cleany/features/shop/presentation/widgets/shop_text.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A failed write's toast says what the screen says (device check, 17 Nov:
/// "Invalid credentials…" toast under "That number and password don't
/// match…"), and offline is "No internet connection" everywhere.
void main() {
  Future<BuildContext> app(WidgetTester t, String lang) async {
    late BuildContext c;
    await t.pumpWidget(
      MaterialApp(
        locale: Locale(lang),
        theme: AppTheme.light(isArabic: lang == 'ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppOverlayLayer(child: child!),
        home: Builder(
          builder: (context) {
            c = context;
            return const Scaffold(body: SizedBox());
          },
        ),
      ),
    );
    return c;
  }

  for (final lang in ['en', 'ar']) {
    testWidgets('$lang: the screens\' words for known codes', (t) async {
      final c = await app(t, lang);
      final l = AppLocalizations.of(c);
      expect(
        apiErrorText(
          c,
          const UnauthorizedException(
            'Invalid credentials. Please check your details and try again.',
            'INVALID_CREDENTIALS',
          ),
        ),
        l.errBadCredentials,
      );
      expect(
        apiErrorText(
          c,
          const BadRequestException(
            'Current password is incorrect.',
            errorCode: 'CURRENT_PASSWORD_INCORRECT',
          ),
        ),
        l.errBadPassword,
      );
      expect(apiErrorText(c, const NoInternetException()), l.noInternet);
      // A code the app doesn't know: the server's message.
      expect(
        apiErrorText(
          c,
          const BadRequestException('Zone 99 isn\'t served.', errorCode: 'X'),
        ),
        'Zone 99 isn\'t served.',
      );
      // The Shop: offline is "No internet connection", not "Something
      // went wrong" (add to cart in airplane mode).
      expect(c.shopError(const NoInternetException()), l.noInternet);
    });

    testWidgets('$lang: the write toast uses the same words', (t) async {
      final c = await app(t, lang);
      final l = AppLocalizations.of(c);
      AppToast.failedUnlessShown(
        const BadRequestException(
          'Current password is incorrect.',
          errorCode: 'CURRENT_PASSWORD_INCORRECT',
        ),
      );
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text(l.errBadPassword), findsOneWidget);
      expect(find.text('Current password is incorrect.'), findsNothing);
      await t.pump(const Duration(seconds: 5));
      await t.pumpWidget(const SizedBox());
    });
  }

  test('a failure is never shown in the info style ("Good to know")', () {
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      expect(
        RegExp(
          r'AppToast\.show\([^;]*(shopError|apiErrorText|errGeneric)'
          r'[^;]*AppIcon\.info',
        ).hasMatch(src),
        isFalse,
        reason: f.path,
      );
    }
  });
}
