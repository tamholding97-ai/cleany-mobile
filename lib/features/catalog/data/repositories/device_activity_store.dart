import 'dart:async';
import 'dart:convert';

import '../../../../core/storage/hive_service.dart';
import '../../../../core/storage/local_storage_keys.dart';
import '../../domain/entities/catalog_activity.dart';
import '../../domain/repositories/catalog_repository.dart';

/// [ActivityStore] kept on the device (Hive), so the free-times pop-up's
/// last showing survives a restart (QA r5: shown twice in a day). Reads are
/// from memory; [ready] completes once the saved ones are in.
class DeviceActivityStore implements ActivityStore {
  DeviceActivityStore(this._hive) {
    ready = _load();
  }

  final HiveService _hive;
  final _byOwner = <String, CatalogActivity>{};
  late final Future<void> ready;

  static const _key = 'catalog_activity';

  Future<void> _load() async {
    try {
      final raw = await _hive.read<String>(SettingsKeys.box, _key);
      if (raw == null) return;
      final all = jsonDecode(raw) as Map<String, dynamic>;
      for (final e in all.entries) {
        _byOwner.putIfAbsent(e.key, () => activityFromJson(e.value as Map));
      }
    } catch (_) {
      // Nothing saved, or unreadable: start fresh.
    }
  }

  @override
  CatalogActivity read(String owner) =>
      _byOwner[owner] ?? const CatalogActivity();

  @override
  void write(String owner, CatalogActivity activity) {
    _byOwner[owner] = activity;
    unawaited(
      _hive
          .write(
            SettingsKeys.box,
            _key,
            jsonEncode({
              for (final e in _byOwner.entries) e.key: activityToJson(e.value),
            }),
          )
          .catchError((Object _) {}),
    );
  }
}

String? _t(DateTime? d) => d?.toIso8601String();
DateTime? _d(Object? v) => v is String ? DateTime.tryParse(v) : null;

Map<String, dynamic> activityToJson(CatalogActivity a) => {
  'viewed': a.viewed == null
      ? null
      : {
          'category': a.viewed!.category,
          'type': a.viewed!.type,
          'at': _t(a.viewed!.at),
        },
  'shownAt': _t(a.shownAt),
  'handledAt': _t(a.handledAt),
  'bookedAt': _t(a.bookedAt),
  'lastBookedCategory': a.lastBookedCategory,
  'lastBookedType': a.lastBookedType,
  'searches': a.searches,
};

CatalogActivity activityFromJson(Map<dynamic, dynamic> j) {
  final v = j['viewed'];
  return CatalogActivity(
    viewed: v is Map && v['category'] is String && _d(v['at']) != null
        ? ViewedService(
            category: v['category'] as String,
            type: v['type'] as String?,
            at: _d(v['at'])!,
          )
        : null,
    shownAt: _d(j['shownAt']),
    handledAt: _d(j['handledAt']),
    bookedAt: _d(j['bookedAt']),
    lastBookedCategory: j['lastBookedCategory'] as String?,
    lastBookedType: j['lastBookedType'] as String?,
    searches: [for (final s in (j['searches'] as List?) ?? const []) '$s'],
  );
}
