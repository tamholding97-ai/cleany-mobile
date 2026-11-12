import 'dart:io';

import 'package:cleany/core/storage/hive_service.dart';
import 'package:hive/hive.dart';

/// Sets up a real (file-backed, temp-dir) Hive instance for tests, so
/// `HiveService`/`CacheManager` tests exercise actual (de)serialization
/// instead of a hand-rolled fake. Bypasses `HiveService.init()` (which
/// calls `Hive.initFlutter()`, a plugin call that needs a running app) —
/// `Hive.init()` is pure Dart and sufficient for `HiveService`'s own
/// methods, which only ever call `Hive.openBox`.
class HiveTestHarness {
  late Directory _tempDir;
  late HiveService hiveService;

  Future<void> setUp() async {
    _tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(_tempDir.path);
    hiveService = HiveService();
  }

  Future<void> tearDown() async {
    await hiveService.closeAll();
    await Hive.deleteFromDisk();
    if (_tempDir.existsSync()) {
      _tempDir.deleteSync(recursive: true);
    }
  }
}

/// In memory, for widget tests: real Hive does file I/O, which never
/// completes under `testWidgets`' fake clock.
class MemoryHiveService extends HiveService {
  final _boxes = <String, Map<String, dynamic>>{};

  @override
  Future<void> write(String boxName, String key, dynamic value) async =>
      (_boxes[boxName] ??= {})[key] = value;

  @override
  Future<T?> read<T>(String boxName, String key) async =>
      _boxes[boxName]?[key] as T?;

  @override
  Future<bool> contains(String boxName, String key) async =>
      _boxes[boxName]?.containsKey(key) ?? false;

  @override
  Future<void> delete(String boxName, String key) async =>
      _boxes[boxName]?.remove(key);

  @override
  Future<void> clear(String boxName) async => _boxes[boxName]?.clear();

  @override
  Future<void> clearWithPrefix(String boxName, String prefix) async =>
      _boxes[boxName]?.removeWhere((k, _) => k.startsWith(prefix));

  @override
  Future<void> closeAll() async => _boxes.clear();
}
