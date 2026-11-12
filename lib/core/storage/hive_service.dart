import 'package:hive_flutter/hive_flutter.dart';

/// Thin abstraction over Hive so feature code never touches `Box`
/// directly. Boxes store plain JSON-compatible values (`Map`, `List`,
/// primitives) — no generated `TypeAdapter`s, so there's no build step.
class HiveService {
  final Map<String, Box<dynamic>> _openBoxes = {};

  Future<void> init() async {
    await Hive.initFlutter();
  }

  Future<Box<dynamic>> _box(String boxName) async {
    final existing = _openBoxes[boxName];
    if (existing != null && existing.isOpen) return existing;
    final box = await Hive.openBox<dynamic>(boxName);
    _openBoxes[boxName] = box;
    return box;
  }

  Future<void> write(String boxName, String key, dynamic value) async {
    final box = await _box(boxName);
    await box.put(key, value);
  }

  Future<T?> read<T>(String boxName, String key) async {
    final box = await _box(boxName);
    return box.get(key) as T?;
  }

  Future<bool> contains(String boxName, String key) async {
    final box = await _box(boxName);
    return box.containsKey(key);
  }

  Future<void> delete(String boxName, String key) async {
    final box = await _box(boxName);
    await box.delete(key);
  }

  /// Deletes every entry in [boxName] without deleting the box itself.
  Future<void> clear(String boxName) async {
    final box = await _box(boxName);
    await box.clear();
  }

  /// Deletes every key in [boxName] whose name starts with [prefix]. Used
  /// to scope-clear a single user's cached entries without wiping shared
  /// public cache.
  Future<void> clearWithPrefix(String boxName, String prefix) async {
    final box = await _box(boxName);
    final keys = box.keys.where((k) => k.toString().startsWith(prefix));
    await box.deleteAll(keys);
  }

  Future<void> closeAll() async {
    for (final box in _openBoxes.values) {
      if (box.isOpen) await box.close();
    }
    _openBoxes.clear();
  }
}
