import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:cleany/core/utils/safe_launch.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// Records what would open instead of opening it.
class _Launcher extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  final opened = <String>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    return true;
  }
}

/// Links from the API open only when they're web pages: never script,
/// data, files or another app's intents.
void main() {
  late _Launcher launcher;
  setUp(() => UrlLauncherPlatform.instance = launcher = _Launcher());

  test('https and http open', () async {
    expect(await safeLaunch('https://maps.google.com/?q=1,2'), isTrue);
    expect(await safeLaunch('http://example.com'), isTrue);
    expect(launcher.opened, hasLength(2));
  });

  test('script, data, file and intent links never open', () async {
    for (final url in [
      'javascript:alert(1)',
      'JavaScript:alert(1)',
      'data:text/html,<script>alert(1)</script>',
      'file:///etc/passwd',
      'intent://scan/#Intent;scheme=zxing;end',
      'not a link',
      '',
      null,
    ]) {
      expect(await safeLaunch(url), isFalse, reason: '$url');
    }
    expect(launcher.opened, isEmpty);
  });

  test('another scheme only when asked for (the authenticator)', () async {
    const uri = 'otpauth://totp/Tam%20Elite:sara?secret=ABC';
    expect(await safeLaunch(uri), isFalse);
    expect(await safeLaunch(uri, extraSchemes: const {'otpauth'}), isTrue);
  });
}
