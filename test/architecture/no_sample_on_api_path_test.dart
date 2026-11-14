import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The owner: no mock data on the API path. The sample (`data/sample/`,
/// `core/sample/`, `sample_*.dart`) is for tests and `SAMPLE_DATA=true`
/// only. An API repository, a screen or a widget never imports it; only
/// the providers that choose Sample or Api by mode may.
void main() {
  bool isSample(String path) =>
      path.contains('/data/sample/') ||
      path.contains('/core/sample/') ||
      RegExp(r'(^|/)sample_[a-z_]*\.dart$').hasMatch(path);

  final importRe = RegExp(r'''^import\s+['"]([^'"]+)['"]''', multiLine: true);

  List<String> sampleImports(File f) => [
    for (final m in importRe.allMatches(f.readAsStringSync()))
      if (isSample(m[1]!)) m[1]!,
  ];

  final files = [
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart') && !isSample(f.path)) f,
  ];

  test('no API repository imports a sample module', () {
    final bad = {
      for (final f in files)
        if (RegExp(r'/data/repositories/(api_[a-z_]*|[a-z_]*_impl)\.dart$')
                .hasMatch(f.path) ||
            f.path.contains('/data/datasources/'))
          if (sampleImports(f) case final s when s.isNotEmpty) f.path: s,
    };
    expect(bad, isEmpty);
  });

  test('no screen or widget imports a sample module', () {
    final bad = {
      for (final f in files)
        if (f.path.contains('/presentation/') &&
            !f.path.contains('/presentation/providers/'))
          if (sampleImports(f) case final s when s.isNotEmpty) f.path: s,
    };
    expect(bad, isEmpty);
  });
}
