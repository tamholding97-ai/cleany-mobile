import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/fields.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// QA B #3: an error under a long form scrolls into view, so it's seen.
void main() {
  testWidgets('a new error scrolls itself into view', (t) async {
    String? message;
    late StateSetter set;
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(isArabic: false),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, s) {
              set = s;
              return SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 3000),
                    FormError(message: message),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    set(() => message = 'No internet connection');
    await t.pumpAndSettle();
    final box = t.getRect(find.text('No internet connection'));
    final screen = t.getRect(find.byType(Scaffold));
    expect(screen.contains(box.center), isTrue);
  });
}
