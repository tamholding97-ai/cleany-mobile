import 'package:cleany/core/services/notification_prompt.dart';
import 'package:cleany/core/storage/local_storage_keys.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/hive_test_utils.dart';

/// The notification question comes once per install: Welcome asks; the
/// sign-in screen after it, a new run of the app, and a denied answer
/// never ask again.
void main() {
  test('asked once, then never again (also after a restart)', () async {
    final hive = MemoryHiveService();
    var asked = 0;
    Future<void> ask() async => asked++;

    final welcome = NotificationPrompt(hive: () => hive, ask: ask);
    expect(await welcome.maybeAsk(), isTrue);
    // Sign-in right after Welcome, the same run.
    expect(await welcome.maybeAsk(), isFalse);
    // The next start of the app (a new prompt, the same storage).
    final next = NotificationPrompt(hive: () => hive, ask: ask);
    expect(await next.maybeAsk(), isFalse);
    expect(asked, 1);
    expect(
      await hive.read<bool>(SettingsKeys.box, NotificationPrompt.key),
      isTrue,
    );
  });

  test('straight to sign-in without Welcome: still asked once', () async {
    final hive = MemoryHiveService();
    var asked = 0;
    final signIn = NotificationPrompt(
      hive: () => hive,
      ask: () async => asked++,
    );
    expect(await signIn.maybeAsk(), isTrue);
    expect(asked, 1);
  });

  test(
    'a device with no dialog (no Firebase) doesn\'t break or ask twice',
    () async {
      final hive = MemoryHiveService();
      var tries = 0;
      final p = NotificationPrompt(
        hive: () => hive,
        ask: () async {
          tries++;
          throw StateError('no Firebase');
        },
      );
      expect(await p.maybeAsk(), isTrue);
      expect(
        await NotificationPrompt(
          hive: () => hive,
          ask: () async => tries++,
        ).maybeAsk(),
        isFalse,
      );
      expect(tries, 1);
    },
  );
}
