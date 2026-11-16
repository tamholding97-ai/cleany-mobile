// The Cleany booking form's rules: `data/bookingForm.js`, line for line.
// Which fields each kind of service asks for, the checks, the time-of-day
// windows and the price estimate. The same rules as cleany.qa/book.
import 'dart:math' as math;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/i18n.dart' show iso;
import '../../../../core/utils/qatar_phone.dart';
import 'booking_areas.dart';
import 'booking_kit_data.dart';

/// A booking-form answer sheet: the same JSON the website posts.
typedef BookingPayload = Map<String, dynamic>;

Map<String, dynamic> _map(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : <String, dynamic>{};

List<dynamic> _list(Object? v) => v is List ? v : const [];

/// A deep copy of a payload (`clone`).
BookingPayload clonePayload(BookingPayload p) {
  Object? copy(Object? v) {
    if (v is Map) {
      return <String, dynamic>{
        for (final e in v.entries) '${e.key}': copy(e.value),
      };
    }
    if (v is List) return <dynamic>[for (final x in v) copy(x)];
    return v;
  }

  return copy(p)! as BookingPayload;
}

/// A price line of the estimate: one chosen service type.
class EstimateLine {
  EstimateLine({
    required this.k,
    required this.h,
    required this.n,
    required this.rate,
    required this.auto,
    required this.min,
  });

  final String k;
  double h;
  final int n;
  final num rate;
  final bool auto;
  final num min;
  double amount = 0;
}

/// `BK.estimate`: [quote] is why it can't stand (`family`, `type`, `mixed`,
/// `big`, `empty`), or null.
class KitEstimate {
  String? quote;
  final lines = <EstimateLine>[];
  int workers = 0;
  double hours = 0, workerHours = 0, materials = 0, vat = 0, subtotal = 0;
  double total = 0;
}

double _round100(num v) => (v * 100).round() / 100;

/// `3` for 3.0, `2.5` for 2.5, for the kit's `{h}` placeholders.
String numText(num v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

abstract final class BK {
  static Map<String, dynamic> _kit = bookingKitData;

  /// The form: the server's (`GET /booking/form` + `/catalog`) once
  /// [useServerKit] ran (API mode); the prototype's demo kit in sample
  /// mode and the tests.
  static Map<String, dynamic> get kit => _kit;

  /// Whether the server's form is in use (API mode).
  static bool get serverRules => !identical(_kit, bookingKitData);

  /// The form from the server only (API mode): `GET /booking/form` (steps,
  /// each family's fields with `required` / `when`, `conditions`, labels,
  /// options, limits, texts) and `GET /catalog?include=types,providers`
  /// (categories and their types with each type's `estimate`, `booking`
  /// hours, windows, `estimate` and limits). Nothing of the demo kit is
  /// kept: what the server leaves out is left out. [rates] are Cleany's
  /// hourly prices per type (the estimate's money is the server's,
  /// `POST /estimate`; these only order the lines).
  static void useServerKit({
    required Map<String, dynamic> form,
    required Map<String, dynamic> catalog,
    Map<String, int> rates = const {},
  }) => _kit = serverKit(form: form, catalog: catalog, rates: rates);

  /// [useServerKit]'s kit, built without installing it.
  static Map<String, dynamic> serverKit({
    required Map<String, dynamic> form,
    required Map<String, dynamic> catalog,
    Map<String, int> rates = const {},
  }) {
    // `{key, name, subtitle, …}` (the request's language) → the kit's
    // `{k, en, ar, sub_en, sub_ar, …}`.
    Map<String, dynamic> named(Object? v) {
      final m = _map(v);
      final out = <String, dynamic>{};
      for (final e in m.entries) {
        switch (e.key) {
          case 'key':
            out['k'] = e.value;
          case 'name':
            out['en'] = out['ar'] = e.value;
          case 'subtitle':
            out['sub_en'] = out['sub_ar'] = e.value;
          default:
            out[e.key] = e.value;
        }
      }
      return out;
    }

    // A field's words: `name`, `name_<variant>`, `placeholder`, `hint`,
    // `btn`, `unit` → `en`/`ar`, `en_<variant>`, `ph_en`, `hint_en`…
    Map<String, dynamic> field(Object? v) {
      final out = <String, dynamic>{};
      for (final e in _map(v).entries) {
        final k = e.key;
        if (k == 'name') {
          out['en'] = out['ar'] = e.value;
        } else if (k.startsWith('name_')) {
          final variant = k.substring(5);
          out['en_$variant'] = out['ar_$variant'] = e.value;
        } else if (k == 'placeholder') {
          out['ph_en'] = out['ph_ar'] = e.value;
        } else if (const ['hint', 'btn', 'unit'].contains(k)) {
          out['${k}_en'] = out['${k}_ar'] = e.value;
        } else {
          out[k] = e.value;
        }
      }
      return out;
    }

    // `[{key, required, when}]` → the kit's `{key: 1 | 0 | when}`.
    Map<String, dynamic> rules(Object? v) => {
      for (final x in _list(v))
        if (_map(x)['key'] case final String key)
          key: _map(x)['when'] ?? (_map(x)['required'] == true ? 1 : 0),
    };

    final booking = _map(catalog['booking']);
    final est = _map(booking['estimate']);
    final policy = _map(booking['policy']);
    final options = <String, dynamic>{
      for (final e in _map(form['options']).entries)
        e.key: <dynamic>[for (final o in _list(e.value)) named(o)],
    };
    // The catalogue's times of day are the ones booked against.
    if (_list(booking['windows']).isNotEmpty) {
      options['window'] = <dynamic>[
        for (final w in _list(booking['windows']))
          <String, dynamic>{
            'k': _map(w)['k'] ?? _map(w)['key'],
            'en': _map(w)['name'] ?? _map(w)['k'],
            'ar': _map(w)['name'] ?? _map(w)['k'],
            'from': _map(w)['from'],
            'to': _map(w)['to'],
          },
      ];
    }
    return <String, dynamic>{
      'version': form['version'],
      'steps': <dynamic>[for (final x in _list(form['steps'])) named(x)],
      'families': <String, dynamic>{
        for (final f in _list(form['families'])) '${_map(f)['key']}': named(f),
      },
      'categories': <dynamic>[
        for (final c in _list(catalog['categories']))
          <String, dynamic>{
            'k': _map(c)['key'],
            'en': _map(c)['name'],
            'ar': _map(c)['name'],
            'd_en': _map(c)['description'],
            'd_ar': _map(c)['description'],
            'family': _map(c)['family'],
            'icon': _map(c)['icon'],
            'types': <dynamic>[
              for (final t in _list(_map(c)['types']))
                <String, dynamic>{
                  'k': _map(t)['key'],
                  'en': _map(t)['name'],
                  'ar': _map(t)['name'],
                  // null: quoted.
                  if (_map(_map(t)['estimate']) case final e when e.isNotEmpty)
                    'est': <String, dynamic>{
                      'rate': rates['${_map(t)['key']}'] ?? 0,
                      'min_h': e['minHours'] ?? _map(t)['minHours'] ?? 0,
                      'base': e['base'] ?? 0,
                      'room': e['room'] ?? 0,
                      'bath': e['bath'] ?? 0,
                      'sqm': e['sqm'],
                    },
                },
            ],
          },
      ],
      'form': <String, dynamic>{
        for (final e in _map(form['form']).entries)
          e.key: <String, dynamic>{
            for (final st in _map(e.value).entries) st.key: rules(st.value),
          },
      },
      'common': <String, dynamic>{
        for (final e in _map(form['common']).entries)
          e.key: <String, dynamic>{
            for (final r in rules(e.value).entries)
              // The location is the address's map pin (owner, 15 Nov): no
              // Google Maps link field.
              if (r.key != 'map') r.key: r.value,
          },
      },
      'conditions': _map(form['conditions']),
      'fields': <String, dynamic>{
        for (final e in _map(form['fields']).entries) e.key: field(e.value),
      },
      'options': options,
      'estimate': <String, dynamic>{
        // Each company has its own materials rate (`materialsRate`).
        'materials_per_hour': null,
        'vat_rate': booking['vatRate'],
        'round_to': est['roundTo'],
        'max_visit_hours': booking['maxVisitHours'],
        'max_types': booking['maxTypes'],
        'max_type_hours': booking['maxTypeHours'],
        'max_workers': est['maxWorkers'],
        'auto_workers': est['autoWorkers'],
      },
      'hours': <String, dynamic>{
        'days': _map(booking['hours']),
        'lead_minutes': booking['leadMinutes'],
        'days_ahead': booking['daysAhead'],
        'closed_days': <dynamic>[
          for (final d in _list(booking['closedDays'])) d is Map ? d['day'] : d,
        ],
      },
      'limits': _map(form['limits']),
      'policy': policy,
      'text': <String, dynamic>{
        for (final e in _map(form['text']).entries) e.key: named(e.value),
      },
    };
  }

  /// Back to the kit's own demo values (sample mode, tests).
  static void useSampleRules() => _kit = bookingKitData;

  /// API mode before `GET /booking/form` is in: an empty server form, so
  /// nothing of the demo kit (rates, texts, areas, 5 workers, chips) can
  /// show while it loads or if it fails (A-9); the form shows its
  /// skeleton or the error until [useServerKit] runs.
  static void useEmptyServerKit() {
    if (!serverRules) _kit = serverKit(form: const {}, catalog: const {});
  }

  // ---------------------------------------------------------- labels
  static String L(Object? o, String lang, [String? key]) {
    if (o == null) return '';
    if (o is String) return o;
    final m = _map(o);
    final l = lang == 'ar' ? 'ar' : 'en';
    if (key != null) {
      return (m['${key}_$l'] ?? m['${key}_en'] ?? '') as String;
    }
    return (m[l] ?? m['en'] ?? '') as String;
  }

  /// The server's `{placeholders}` filled from [vars]; one with no value
  /// is left out, never shown as raw braces (QA r5: "{company}").
  static String fill(Object? s, Map<String, Object?>? vars) => '${s ?? ''}'
      .replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
        final v = vars?[m[1]];
        if (v == null) return '';
        return v is num ? numText(v) : '$v';
      })
      .replaceAll(RegExp(r' {2,}'), ' ')
      .replaceAll(RegExp(r' ([.,،])'), r'$1')
      .trim();

  /// A server text about who confirms the visit, for [company]'s booking:
  /// its `{company}` filled; a partner's booking never says "Cleany
  /// confirms…" (the server's pricing subtitle names Cleany for every
  /// company, C148): the company's name in its place.
  static String forCompany(
    String text,
    String company, {
    required bool cleany,
  }) {
    final filled = fill(text, {'company': company});
    if (cleany || company.isEmpty) return filled;
    return filled
        .replaceAll(RegExp(r'\bCleany\b'), company)
        .replaceAll('كليني', company);
  }

  /// Whether the server's text [k] takes a `{name}` placeholder.
  static bool textTakes(String k, String name) =>
      L(_map(kit['text'])[k], 'en').contains('{$name}');

  static String text(String k, String lang, [Map<String, Object?>? vars]) =>
      fill(L(_map(kit['text'])[k], lang), vars);

  static List<Map<String, dynamic>> opts(String list) => [
    for (final o in _list(_map(kit['options'])[list])) _map(o),
  ];

  /// The server's ready-made notes ([list]: `access_suggestions`,
  /// `request_suggestions`) in [lang]; empty when it sent none.
  static List<String> suggestions(String list, String lang) => [
    for (final o in opts(list))
      if (L(o, lang).trim().isNotEmpty) L(o, lang),
  ];

  static Map<String, dynamic>? opt(String list, Object? k) {
    final key = '$k';
    for (final o in opts(list)) {
      if (o['k'] == key) return o;
    }
    return null;
  }

  static String optLabel(String list, Object? k, String lang) {
    final x = opt(list, k);
    return x != null ? L(x, lang) : (k == null ? '' : '$k');
  }

  static List<Map<String, dynamic>> cats() => [
    for (final c in _list(kit['categories'])) _map(c),
  ];

  static Map<String, dynamic>? cat(Object? k) {
    for (final c in cats()) {
      if (c['k'] == k) return c;
    }
    return null;
  }

  static List<Map<String, dynamic>> typesOf(Map<String, dynamic> c) => [
    for (final t in _list(c['types'])) _map(t),
  ];

  /// `{type, cat}` of a service type, or null.
  static ({Map<String, dynamic> type, Map<String, dynamic> cat})? typeOf(
    Object? k,
  ) {
    for (final c in cats()) {
      for (final t in typesOf(c)) {
        if (t['k'] == k) return (type: t, cat: c);
      }
    }
    return null;
  }

  static String family(Object? catKey) =>
      (cat(catKey)?['family'] ?? '') as String;

  static String familyLabel(String fam, String lang) =>
      L(_map(kit['families'])[fam], lang);

  static Map<String, dynamic> get estimateRules => _map(kit['estimate']);

  static Map<String, dynamic> get limits => _map(kit['limits']);

  static Map<String, dynamic> get hours => _map(kit['hours']);

  static List<Map<String, dynamic>> get steps => [
    for (final s in _list(kit['steps'])) _map(s),
  ];

  /// The biggest team; null: the server didn't say (the kit's demo: 5).
  static int? get maxWorkers =>
      (estimateRules['max_workers'] as num?)?.toInt() ??
      (serverRules ? null : 5);

  /// How many services one visit can have; null: the server didn't say.
  static int? get maxTypes => estimateRules['max_types'] as int?;

  /// The most hours the customer can set for one service.
  static int? get maxTypeHours => estimateRules['max_type_hours'] as int?;

  /// VAT in percent; null: the server didn't say.
  static num? get vatPct => estimateRules['vat_rate'] as num?;

  /// The materials rate per worker-hour; null against the API (each
  /// company has its own `materialsRate`).
  static num? get materialsRate => estimateRules['materials_per_hour'] as num?;

  /// Photos a booking takes: the server's `files`, never more than the
  /// owner's 4.
  static int? get photoLimit {
    final n = limit('files');
    return n == null ? null : math.min(n, AppConstants.maxPhotos);
  }

  /// A limit of the form's uploads and texts (`files`, `description`...);
  /// against the API, the API's documented ones (null where it has none).
  static int? limit(String k) => limits[k] as int?;

  /// A `{max}` limit of the form (`cancel_note`, `review_comment`); null
  /// when the server didn't send it.
  static int? limitMax(String k) => (_map(limits[k])['max'] as num?)?.toInt();

  /// Days with no visits.
  static List<String> get closedDays => [
    for (final d in _list(hours['closed_days'])) '$d',
  ];

  /// A field's label, using the variant for this kind of service.
  static String fieldLabel(
    String k,
    String lang,
    String? fam, [
    Object? propType,
    String? part,
  ]) {
    final f = _map(_map(kit['fields'])[k]);
    final l = lang == 'ar' ? 'ar' : 'en';
    final p = part != null ? '${part}_' : '';
    final variants = <String>[];
    if (fam == 'maintenance' || fam == 'repair') variants.add(fam!);
    if (fam == 'facility') variants.add('facility');
    if ((fam == 'maintenance' || fam == 'repair') && k == 'equipment') {
      variants.add('maint');
    }
    if (propType == 'office' || propType == 'commercial') {
      variants.add('office');
    }
    for (final v in variants) {
      final key = '${part != null ? '${part}_$l' : l}_$v';
      final s = f[key];
      if (s is String && s.isNotEmpty) return s;
    }
    return (f['$p$l'] ?? f['${p}en'] ?? '') as String;
  }

  // ---------------------------------------------------------- payload
  static const _sections = <String, List<String>>{
    'customer': ['name', 'mobile', 'email', 'customer_type', 'company'],
    'service': [
      'category',
      'types',
      'description',
      'started',
      'urgency',
      'problem_location',
      'required_services',
      'contract',
    ],
    'property': [
      'property_type',
      'size',
      'rooms',
      'bathrooms',
      'frequency',
      'units',
      'facility_type',
      'total_area',
      'floors',
      'facility_units',
    ],
    'location': [
      'area',
      'street',
      'zone',
      'building_name',
      'building_number',
      'unit',
      'map',
      'access',
    ],
    'schedule': [
      'booking_type',
      'date',
      'window',
      'alt_date',
      'hours',
      'duration',
    ],
    'extras': [
      'instructions',
      'equipment',
      'materials',
      'workers',
      'attachments',
    ],
    'review': ['pricing', 'payment', 'tax_number', 'consent'],
  };

  static final Map<String, String> _section = {
    for (final e in _sections.entries)
      for (final k in e.value) k: e.key,
  };

  static BookingPayload blank() => {
    'customer': <String, dynamic>{'type': 'individual'},
    'service': <String, dynamic>{
      'types': <dynamic>[],
      'problem_location': <dynamic>[],
      'required_services': <dynamic>[],
    },
    'property': <String, dynamic>{},
    'location': <String, dynamic>{},
    'schedule': <String, dynamic>{
      'booking_type': 'scheduled',
      'hours': <String, dynamic>{},
    },
    'extras': <String, dynamic>{
      'equipment': 'cleany',
      'materials': 'cleany',
      'workers': 'auto',
    },
    'review': <String, dynamic>{
      'pricing': 'estimate',
      'payment': 'cash',
      'consent': false,
    },
  };

  static Object? get(BookingPayload? p, String k) {
    final s = _section[k];
    final key = k == 'customer_type' ? 'type' : k;
    final sec = p?[s];
    return sec is Map ? sec[key] : null;
  }

  static void set(BookingPayload p, String k, Object? v) {
    final s = _section[k]!;
    final key = k == 'customer_type' ? 'type' : k;
    p[s] ??= <String, dynamic>{};
    (p[s] as Map)[key] = v;
  }

  static List<String> typesIn(BookingPayload? p) => [
    for (final x in _list(_map(p?['service'])['types'])) '$x',
  ];

  static Object? _catOf(BookingPayload? p) => _map(p?['service'])['category'];

  // ---------------------------------------------------------- which fields
  /// The server's `conditions` (`{field, in}` each), when it sent them.
  static Map<String, dynamic> get _conditions => _map(kit['conditions']);

  static bool _condition(String name, BookingPayload? p) {
    final c = _map(_conditions[name]);
    final field = '${c['field'] ?? ''}';
    return field.isNotEmpty &&
        _list(c['in']).map((x) => '$x').contains('${get(p, field)}');
  }

  static bool isHome(BookingPayload? p) => _conditions.containsKey('home')
      ? _condition('home', p)
      : const ['apartment', 'villa'].contains(get(p, 'property_type'));

  static bool ruleOn(Object? rule, BookingPayload? p) {
    if (rule == 1 || rule == true) return true;
    if (rule == null || rule == 0 || rule == false || rule == '') return false;
    if (rule is String && _conditions.containsKey(rule)) {
      return _condition(rule, p);
    }
    if (rule == 'home') return isHome(p);
    if (rule == 'business') return get(p, 'customer_type') == 'business';
    if (rule == 'scheduled') return get(p, 'booking_type') != 'immediate';
    if (rule == 'size') {
      return const ['office', 'commercial'].contains(get(p, 'property_type'));
    }
    return false;
  }

  /// Whether the form asks for a place's [k] (`common.location`'s rule):
  /// a saved address follows the booking form's own.
  static bool locationRequired(String k) =>
      ruleOn(_map(_map(kit['common'])['location'])[k], null);

  /// The answers without those whose server condition (`when`) is off now:
  /// a size typed for an office, then Apartment chosen, mustn't make the
  /// estimate, the free times or the request (QA r3).
  static BookingPayload prune(BookingPayload p) {
    if (_conditions.isEmpty) return p;
    final famRaw = family(_catOf(p));
    final form = _map(_map(kit['form'])[famRaw.isEmpty ? 'cleaning' : famRaw]);
    final common = _map(kit['common']);
    BookingPayload? out;
    for (final step in [...form.values, ...common.values]) {
      for (final e in _map(step).entries) {
        final rule = e.value;
        if (rule is! String || !_conditions.containsKey(rule)) continue;
        if (ruleOn(rule, p) || _section[e.key] == null) continue;
        if (get(p, e.key) == null) continue;
        set(out ??= clonePayload(p), e.key, null);
      }
    }
    return out ?? p;
  }

  /// Fields of one step for this payload, in display order.
  static List<({String k, bool req})> fields(String step, BookingPayload? p) {
    final famRaw = family(_catOf(p));
    final fam = famRaw.isEmpty ? 'cleaning' : famRaw;
    final form = _map(_map(kit['form'])[fam]);
    final common = _map(kit['common']);
    final Map<String, dynamic> src;
    if (step == 'customer') {
      src = _map(common['customer']);
    } else if (step == 'review') {
      src = _map(common['review']);
    } else if (step == 'property') {
      src = {..._map(form['property']), ..._map(common['location'])};
    } else {
      src = _map(form[step]);
    }
    final out = <({String k, bool req})>[];
    for (final e in src.entries) {
      final k = e.key;
      if (k == 'company' && get(p, 'customer_type') != 'business') continue;
      if (k == 'tax_number' && get(p, 'customer_type') != 'business') continue;
      if ((k == 'date' || k == 'window') &&
          fam != 'facility' &&
          get(p, 'booking_type') == 'immediate') {
        continue;
      }
      if ((k == 'rooms' || k == 'bathrooms') &&
          !isHome(p) &&
          get(p, 'property_type') != 'office') {
        continue;
      }
      if (k == 'hours' && !estimable(p).any((x) => x != null)) continue;
      // The server's `when`: the question only applies while it's on.
      if (e.value is String &&
          _conditions.containsKey(e.value) &&
          !ruleOn(e.value, p)) {
        continue;
      }
      out.add((k: k, req: ruleOn(e.value, p)));
    }
    return out;
  }

  // ---------------------------------------------------------- estimate
  static double num_(Object? v) {
    final s = '${v ?? ''}'.replaceAll(RegExp(r'[^\d.]'), '');
    if (s.isEmpty) return 0;
    return double.tryParse(s) ?? 0;
  }

  static double _roundUp(double x, num step) =>
      (x / step - 1e-9).ceil() * step.toDouble();

  /// For each chosen type: its estimate rules, or null when it's quoted.
  static List<Map<String, dynamic>?> estimable(BookingPayload? p) => [
    for (final k in typesIn(p))
      () {
        final e = typeOf(k)?.type['est'];
        return e == null ? null : _map(e);
      }(),
  ];

  static KitEstimate estimate(BookingPayload raw, [Map<String, int>? rates]) {
    final p = prune(raw);
    final e = estimateRules;
    final fam = family(_catOf(p));
    final types = typesIn(p);
    final res = KitEstimate();
    if (fam != 'cleaning') return res..quote = 'family';
    if (types.isEmpty) return res..quote = 'empty';
    final rules = estimable(p);
    if (rules.every((r) => r == null)) return res..quote = 'type';
    final rooms = num_(get(p, 'rooms')).floor();
    final baths = num_(get(p, 'bathrooms')).floor();
    final size = num_(get(p, 'size'));
    final items = <({String k, Map<String, dynamic> r, double ch, num rate})>[];
    for (var i = 0; i < types.length; i++) {
      final r = rules[i];
      if (r == null) continue;
      final k = types[i];
      final sqm = r['sqm'] as num?;
      final a =
          (r['base'] as num) +
          (r['room'] as num) * rooms +
          (r['bath'] as num) * baths;
      final b = sqm != null && sqm != 0 && size != 0 ? size / sqm : 0.0;
      var ch = (a > b ? a : b).toDouble();
      if (!(ch > 0)) ch = (r['min_h'] as num).toDouble();
      items.add((k: k, r: r, ch: ch, rate: rates?[k] ?? (r['rate'] as num)));
    }
    final totalCh = items.fold<double>(0, (a, x) => a + x.ch);
    final w = int.tryParse('${get(p, 'workers') ?? 'auto'}') ?? 0;
    final most = maxWorkers;
    var workers = w >= 1 && (most == null || w <= most) ? w : 0;
    if (workers == 0) {
      workers = most ?? 1;
      for (final x in _list(e['auto_workers'])) {
        final pair = x as List;
        if (totalCh <= (pair[0] as num)) {
          workers = pair[1] as int;
          break;
        }
      }
    }
    final over = _map(_map(p['schedule'])['hours']);
    // No `roundTo` from the server: not rounded.
    final roundTo = e['round_to'] as num?;
    final lines = [
      for (final x in items)
        () {
          final o = num_(over[x.k]);
          final maxH = maxTypeHours;
          final isSet = o >= 1 && (maxH == null || o <= maxH);
          final calc = roundTo == null || roundTo <= 0
              ? x.ch / workers
              : _roundUp(x.ch / workers, roundTo);
          return EstimateLine(
            k: x.k,
            h: isSet ? o : (calc > 1 ? calc : 1.0),
            n: workers,
            rate: x.rate,
            auto: !isSet,
            min: x.r['min_h'] as num,
          );
        }(),
    ];
    final minVisit = lines.map((l) => l.min).reduce((a, b) => a > b ? a : b);
    final short = minVisit - lines.fold<double>(0, (a, l) => a + l.h);
    if (short > 0) {
      final l = lines.reduce((a, b) => b.min > a.min ? b : a);
      l.h += short;
    }
    var hours = 0.0;
    var sub = 0.0;
    for (final l in lines) {
      l.amount = _round100(l.h * workers * l.rate);
      res.lines.add(l);
      hours += l.h;
      sub += l.amount;
    }
    res.workers = workers;
    res.hours = hours;
    res.workerHours = hours * workers;
    // Against the API the money is the server's (`POST /estimate`): this
    // one only decides the form's steps, so an unknown rate counts as 0.
    final mat = materialsRate ?? 0;
    res.materials = get(p, 'materials') == 'customer'
        ? 0
        : _round100(mat * hours * workers);
    res.subtotal = _round100(sub + res.materials);
    res.vat = (res.subtotal * (vatPct ?? 0)).round() / 100;
    res.total = _round100(res.subtotal + res.vat);
    final maxVisit = e['max_visit_hours'] as num?;
    if (rules.any((r) => r == null)) {
      res.quote = 'mixed';
    } else if (maxVisit != null && hours > maxVisit) {
      res.quote = 'big';
    }
    return res;
  }

  /// `estimate` only when the estimate stands and the customer accepted it.
  static String pricing(BookingPayload p) {
    final e = estimate(p);
    if (e.quote != null) return 'quote';
    return get(p, 'pricing') == 'quote' ? 'quote' : 'estimate';
  }

  // ---------------------------------------------------------- dates (Qatar)
  static const _doha = 3 * 3600 * 1000;

  static String _pad(int n) => n.toString().padLeft(2, '0');

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_pad(d.month)}-${_pad(d.day)}';

  static DateTime _utcDay(String day) {
    final b = day.split('-').map(int.parse).toList();
    return DateTime.utc(b[0], b[1], b[2]);
  }

  static String today(int now) =>
      _ymd(DateTime.fromMillisecondsSinceEpoch(now + _doha, isUtc: true));

  static String addDays(String day, int n) {
    final d = _utcDay(day);
    return _ymd(DateTime.utc(d.year, d.month, d.day + n));
  }

  static const _dows = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

  static String dow(String day) => _dows[_utcDay(day).weekday % 7];

  static int mins(String? t) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(t ?? '');
    return m == null ? 0 : int.parse(m[1]!) * 60 + int.parse(m[2]!);
  }

  static int dayTs(String day, [int minutes = 0]) =>
      _utcDay(day).millisecondsSinceEpoch - _doha + minutes * 60000;

  /// Noon on a Qatar day, for formatting that day.
  static DateTime dayNoon(String day) =>
      DateTime.fromMillisecondsSinceEpoch(dayTs(day, 12 * 60), isUtc: true);

  /// The part of a window Cleany works on that day, in minutes, or null.
  static List<int>? windowSpan(String day, Object? w) {
    final win = opt('window', w);
    final hrs = _map(hours['days'])[dow(day)];
    if (win == null || hrs is! List || hrs.length < 2) return null;
    if (closedDays.contains(day)) return null;
    final from = mins(win['from'] as String?);
    final to = mins(win['to'] as String?);
    final h0 = mins(hrs[0] as String?);
    final h1 = mins(hrs[1] as String?);
    final a = from > h0 ? from : h0;
    final b = to < h1 ? to : h1;
    return b > a ? [a, b] : null;
  }

  /// At least an hour of the window must remain after the lead time (the
  /// demo's rule; against the API any of it, the server's free times
  /// deciding the rest).
  static bool windowOpen(String day, Object? w, int now) {
    final sp = windowSpan(day, w);
    if (sp == null) return false;
    final first = today(now);
    final last = addDays(first, hours['days_ahead'] as int);
    if (day.compareTo(first) < 0 || day.compareTo(last) > 0) return false;
    final earliest = now + (hours['lead_minutes'] as int) * 60000;
    final a = dayTs(day, sp[0]);
    final start = a > earliest ? a : earliest;
    return dayTs(day, sp[1]) - start >= (serverRules ? 1 : 3600000);
  }

  /// The time visits start on [day] ("1 PM"), when it's later than on
  /// most days (Friday): from the service hours (the server's in API
  /// mode); null on a usual day.
  static String? lateStart(String day, String lang) {
    final days = _map(hours['days']);
    final starts = <String, int>{};
    for (final v in days.values) {
      if (v is List && v.isNotEmpty) {
        starts.update('${v[0]}', (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final own = days[dow(day)];
    if (starts.isEmpty || own is! List || own.isEmpty) return null;
    final usual = starts.entries.reduce((a, b) => b.value > a.value ? b : a);
    final start = '${own[0]}';
    return mins(start) > mins(usual.key) ? fmtTime(start, lang, true) : null;
  }

  static bool dayOpen(String day, int now) =>
      opts('window').any((w) => windowOpen(day, w['k'], now));

  static List<String> days(int now) {
    final t = today(now);
    return [
      for (var i = 0; i <= (hours['days_ahead'] as int); i++) addDays(t, i),
    ];
  }

  /// Compact drops ":00" ("8 AM"); exact arrival times keep the minutes.
  static String fmtTime(String hm, String lang, [bool compact = false]) {
    final m = mins(hm);
    var h = m ~/ 60;
    final mm = _pad(m % 60);
    final pm = h >= 12;
    h = h % 12 == 0 ? 12 : h % 12;
    final t = compact && mm == '00' ? '$h' : '$h:$mm';
    return lang == 'ar' ? '$t ${pm ? 'م' : 'ص'}' : '$t ${pm ? 'PM' : 'AM'}';
  }

  static String windowText(String? day, Object? w, String lang) {
    final win = opt('window', w);
    if (win == null) return '';
    final sp = day != null ? windowSpan(day, w) : null;
    final a = sp != null
        ? '${_pad(sp[0] ~/ 60)}:${_pad(sp[0] % 60)}'
        : win['from'] as String;
    final b = sp != null
        ? '${_pad(sp[1] ~/ 60)}:${_pad(sp[1] % 60)}'
        : win['to'] as String;
    return '${L(win, lang)}${lang == 'ar' ? '، ' : ', '}'
        '${fmtTime(a, lang, true)}–${fmtTime(b, lang, true)}';
  }

  static const _enDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _arDays = [
    'الأحد',
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
  ];
  static const _enMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static const _arMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// As Chrome's `Intl` words it: "Mon 9 Nov", "الاثنين، 9 نوفمبر".
  static String dateText(String? day, String lang) {
    if (day == null || day.isEmpty) return '';
    final d = _utcDay(day);
    final w = d.weekday % 7;
    return lang == 'ar'
        ? '${_arDays[w]}، ${d.day} ${_arMonths[d.month - 1]}'
        : '${_enDays[w]} ${d.day} ${_enMonths[d.month - 1]}';
  }

  static String whenText(BookingPayload p, String lang) {
    final s = _map(p['schedule']);
    if (family(_catOf(p)) != 'facility' && s['booking_type'] == 'immediate') {
      final o = opt('booking_type', 'immediate');
      return '${L(o, lang)} · ${L(o, lang, 'sub')}';
    }
    final date = s['date'] as String?;
    if (date == null || date.isEmpty) return '';
    return dateText(date, lang) +
        (s['window'] != null
            ? ' · ${windowText(date, s['window'], lang)}'
            : '');
  }

  // ---------------------------------------------------------- text
  static String typesText(BookingPayload p, String lang) => [
    for (final k in typesIn(p))
      () {
        final x = typeOf(k);
        return x != null ? L(x.type, lang) : k;
      }(),
  ].join(lang == 'ar' ? '، ' : ', ');

  static String addressText(BookingPayload p, String lang) {
    final l = _map(p['location']);
    final ar = lang == 'ar';
    final area = opt('areas', l['area']) != null
        ? optLabel('areas', l['area'], lang)
        : '${l['area'] ?? ''}';
    bool isNum(Object? v) => RegExp(r'^\d+$').hasMatch('${v ?? ''}'.trim());
    String str(Object? v) => '${v ?? ''}';
    final parts = [
      str(l['building_name']),
      str(l['unit']),
      if (str(l['building_number']).isNotEmpty)
        '${ar ? 'مبنى ' : 'Bldg '}${l['building_number']}',
      if (str(l['street']).isNotEmpty)
        '${isNum(l['street']) ? (ar ? 'شارع ' : 'St ') : ''}${l['street']}',
      if (str(l['zone']).isNotEmpty) '${ar ? 'منطقة ' : 'Zone '}${l['zone']}',
      area,
    ];
    // Each part one run (QA B #16: English street names split the line).
    return parts.where((x) => x.isNotEmpty).map(iso).join(ar ? '، ' : ', ');
  }

  static String phoneDigits(Object? s) => qatarLocalDigits(s);

  static bool phoneOk(Object? s) => isQatarMobile(s);

  static String fmtPhone(Object? s) {
    final d = phoneDigits(s);
    return d.length == 8
        ? '+974 ${d.substring(0, 4)} ${d.substring(4)}'
        : '${s ?? ''}';
  }

  static bool emailOk(Object? s) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch('${s ?? ''}'.trim());

  /// A Google Maps link (exact hosts only) or "lat,lng".
  static bool mapOk(Object? v) {
    final s = '${v ?? ''}'.trim();
    if (s.isEmpty ||
        RegExp(r'^-?\d{1,2}\.\d+,\s*-?\d{1,3}\.\d+$').hasMatch(s)) {
      return true;
    }
    if (RegExp(r'[\s\\]').hasMatch(s)) return false;
    final m = RegExp(
      r'^(https?):\/\/([^/?#]*)([^?#]*)',
      caseSensitive: false,
    ).firstMatch(s);
    if (m == null || RegExp('[@:]').hasMatch(m[2]!)) return false;
    final h = m[2]!.toLowerCase();
    final maps = m[3]!.startsWith('/maps');
    if (const [
      'maps.app.goo.gl',
      'maps.google.com',
      'maps.google.com.qa',
    ].contains(h)) {
      return true;
    }
    return maps &&
        const [
          'goo.gl',
          'google.com',
          'www.google.com',
          'google.com.qa',
          'www.google.com.qa',
        ].contains(h);
  }

  static String mapUrl(String s) {
    if (s.isEmpty) return '';
    return RegExp(r'^-?\d').hasMatch(s)
        ? 'https://www.google.com/maps?q=${Uri.encodeComponent(s.replaceAll(RegExp(r'\s'), ''))}'
        : s;
  }

  // ---------------------------------------------------------- checks
  static bool _empty(Object? v) =>
      v == null || (v is List ? v.isEmpty : '$v'.trim().isEmpty);

  /// Errors of one step: `{field: code}`.
  static Map<String, String> validateStep(
    String step,
    BookingPayload p,
    int now,
  ) {
    final err = <String, String>{};
    final fam = family(_catOf(p));
    for (final f in fields(step, p)) {
      final k = f.k;
      final v = get(p, k);
      if (k == 'attachments' || k == 'hours') continue;
      if (k == 'consent') {
        if (v != true) err['consent'] = 'required';
        continue;
      }
      if (f.req && _empty(v)) {
        err[k] = 'required';
        continue;
      }
      if (_empty(v)) continue;
      if (k == 'mobile' && !phoneOk(v)) {
        err[k] = 'phone';
      } else if (k == 'email' && !emailOk(v)) {
        err[k] = 'email';
      } else if (k == 'description' &&
          f.req &&
          '$v'.trim().length < (limit('description_min') ?? 1)) {
        err[k] = 'short';
      } else if (const [
            'size',
            'rooms',
            'bathrooms',
            'units',
            'total_area',
            'floors',
            'facility_units',
          ].contains(k) &&
          !(num_(v) >=
              (k == 'size' || k == 'total_area'
                  ? limit('min_area') ?? 1
                  : k == 'bathrooms' || k == 'rooms'
                  ? 0
                  : 1))) {
        err[k] = 'number';
      } else if (BookingLimits.max[k] case final most? when num_(v) > most) {
        // The spec's most (`POST /bookings`): under the field, not at Send.
        err[k] = 'too_big';
      } else if (BookingLimits.lengthOf(k) case final most?
          when '$v'.trim().length > most) {
        err[k] = 'too_long';
      } else if (k == 'map' && !mapOk(v)) {
        err[k] = 'map';
      } else if (k == 'types' &&
          maxTypes != null &&
          (v! as List).length > maxTypes!) {
        err[k] = 'too_many';
      }
    }
    if (step == 'schedule') {
      final s = _map(p['schedule']);
      final sched = fam == 'facility' || s['booking_type'] != 'immediate';
      final date = s['date'] as String?;
      final daysAhead = hours['days_ahead'] as int;
      if (sched && date != null && !_empty(date) && err['date'] == null) {
        final first = today(now);
        final last = addDays(first, daysAhead);
        if (date.compareTo(first) < 0) {
          err['date'] = 'past';
        } else if (date.compareTo(last) > 0) {
          err['date'] = 'far';
        } else if (!dayOpen(date, now)) {
          err['date'] = 'closed';
        } else if (s['window'] != null && !windowOpen(date, s['window'], now)) {
          err['window'] = 'closed';
        }
      }
      final alt = s['alt_date'] as String?;
      if (alt != null && alt.isNotEmpty) {
        final first = today(now);
        final last = addDays(first, daysAhead);
        if (alt.compareTo(first) < 0) {
          err['alt_date'] = 'past';
        } else if (alt.compareTo(last) > 0) {
          err['alt_date'] = 'far';
        } else if (sched && alt == date) {
          err['alt_date'] = 'same';
        }
      }
    }
    return err;
  }

  static List<String> stepKeys() => [for (final s in steps) s['k'] as String];

  static Map<String, Map<String, String>> validateAll(
    BookingPayload p,
    int now,
  ) {
    final out = <String, Map<String, String>>{};
    for (final s in stepKeys()) {
      final e = validateStep(s, p, now);
      if (e.isNotEmpty) out[s] = e;
    }
    return out;
  }

  /// A copy of the payload with only the fields that apply.
  static BookingPayload clean(BookingPayload p) {
    final out = <String, dynamic>{
      'lang': p['lang'] ?? 'en',
      'source': p['source'] ?? 'website',
    };
    for (final s in stepKeys()) {
      for (final f in fields(s, p)) {
        if (f.k == 'attachments') continue;
        final v = get(p, f.k);
        if (v == null ||
            (v is String && v.trim().isEmpty) ||
            (v is List && v.isEmpty)) {
          continue;
        }
        set(out, f.k, v is String ? v.trim() : v);
      }
    }
    final sched = out['schedule'];
    if (sched is Map && sched['hours'] != null) {
      final keep = <String, dynamic>{
        for (final l in estimate(p).lines)
          if (!l.auto) l.k: l.h,
      };
      if (keep.isNotEmpty) {
        sched['hours'] = keep;
      } else {
        sched.remove('hours');
      }
    }
    final review = (out['review'] ??= <String, dynamic>{}) as Map;
    review['pricing'] = pricing(p);
    return out;
  }
}
