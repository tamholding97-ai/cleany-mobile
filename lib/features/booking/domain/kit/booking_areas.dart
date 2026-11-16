import '../../../../core/utils/i18n.dart';
import 'booking_kit.dart';

class ServiceArea {
  const ServiceArea(this.id, this.name, this.zone);

  final String id;
  final Bilingual name;
  final int zone;
}

/// `AREAS`: where Cleany works.
const serviceAreas = <ServiceArea>[
  ServiceArea('lusail', Bilingual('Lusail', 'لوسيل'), 69),
  ServiceArea('pearl', Bilingual('The Pearl', 'اللؤلؤة'), 66),
  ServiceArea('westbay', Bilingual('West Bay', 'الخليج الغربي'), 61),
  ServiceArea('waab', Bilingual('Al Waab', 'الوعب'), 55),
  ServiceArea('sadd', Bilingual('Al Sadd', 'السد'), 38),
  ServiceArea('msheireb', Bilingual('Msheireb', 'مشيرب'), 3),
  ServiceArea('wakrah', Bilingual('Al Wakrah', 'الوكرة'), 90),
  ServiceArea('rayyan', Bilingual('Al Rayyan', 'الريان'), 53),
  ServiceArea('gharrafa', Bilingual('Al Gharrafa', 'الغرافة'), 51),
  ServiceArea('educity', Bilingual('Education City', 'المدينة التعليمية'), 52),
  ServiceArea('oldairport', Bilingual('Old Airport', 'المطار القديم'), 45),
  ServiceArea('khor', Bilingual('Al Khor', 'الخور'), 74),
];

ServiceArea? serviceAreaById(String? id) {
  for (final a in serviceAreas) {
    if (a.id == id) return a;
  }
  return null;
}

/// What Google calls the places inside each area (neighbourhoods, and the
/// towns that are areas of their own), lower case.
const _areaNames = <String, String>{
  'the pearl': 'pearl',
  'the pearl-qatar': 'pearl',
  'medina centrale': 'pearl',
  'porto arabia': 'pearl',
  'qanat quartier': 'pearl',
  'viva bahriya': 'pearl',
  'lusail': 'lusail',
  'west bay': 'westbay',
  'diplomatic area': 'westbay',
  'al dafna': 'westbay',
  'al waab': 'waab',
  'al sadd': 'sadd',
  'msheireb': 'msheireb',
  'msheireb downtown doha': 'msheireb',
  'al wakrah': 'wakrah',
  'al gharrafa': 'gharrafa',
  'education city': 'educity',
  'qatar foundation': 'educity',
  'old airport': 'oldairport',
  'al matar al qadeem': 'oldairport',
  'al khor': 'khor',
};

/// Each area's rough outline on the real map (south, west, north, east),
/// checked in this order: the small areas inside a bigger one come first.
const _areaBoxes = <(String, double, double, double, double)>[
  ('pearl', 25.358, 51.539, 25.392, 51.566),
  ('msheireb', 25.281, 51.519, 25.293, 51.536),
  ('westbay', 25.308, 51.508, 25.347, 51.546),
  ('educity', 25.300, 51.418, 25.330, 51.456),
  ('sadd', 25.274, 51.488, 25.293, 51.516),
  ('oldairport', 25.238, 51.543, 25.272, 51.582),
  ('waab', 25.248, 51.438, 25.282, 51.490),
  ('gharrafa', 25.325, 51.428, 25.362, 51.472),
  ('lusail', 25.375, 51.466, 25.482, 51.565),
  ('rayyan', 25.255, 51.375, 25.325, 51.470),
  ('wakrah', 25.125, 51.565, 25.205, 51.635),
  ('khor', 25.635, 51.455, 25.725, 51.545),
];

/// The service area at a point on the real map: by what Google calls it
/// ([names]: neighbourhoods first, then towns), else by the areas'
/// outlines. Null outside every area.
String? areaAt(double lat, double lng, {List<String> names = const []}) {
  for (final n in names) {
    final id = _areaNames[n.trim().toLowerCase()];
    if (id != null) return id;
  }
  for (final (id, s, w, n, e) in _areaBoxes) {
    if (lat >= s && lat <= n && lng >= w && lng <= e) return id;
  }
  return null;
}

/// Booking-form area keys (kit) to the app's area ids.
const kitAreaIds = <String, String>{
  'lusail': 'lusail',
  'the_pearl': 'pearl',
  'west_bay': 'westbay',
  'al_waab': 'waab',
  'al_sadd': 'sadd',
  'msheireb': 'msheireb',
  'al_wakrah': 'wakrah',
  'al_rayyan': 'rayyan',
  'al_gharrafa': 'gharrafa',
  'education_city': 'educity',
  'old_airport': 'oldairport',
  'al_khor': 'khor',
};

String? areaToApp(String? k) => kitAreaIds[k];

String? areaToKit(String? id) {
  for (final e in kitAreaIds.entries) {
    if (e.value == id) return e.key;
  }
  return null;
}

class PropertyTypeOption {
  const PropertyTypeOption(this.id, this.name, this.icon);

  final String id, icon;
  final Bilingual name;
}

/// `PROPERTY_TYPES`: the five a saved address takes (`POST /addresses`
/// `propertyType`, the same as the booking form). No townhouse: it's
/// booked as a villa.
const propertyTypes = <PropertyTypeOption>[
  PropertyTypeOption('apartment', Bilingual('Apartment', 'شقة'), 'apartment'),
  PropertyTypeOption('villa', Bilingual('Villa', 'فيلا'), 'villa'),
  PropertyTypeOption('office', Bilingual('Office', 'مكتب'), 'office'),
  PropertyTypeOption('commercial', Bilingual('Commercial', 'تجاري'), 'store'),
  PropertyTypeOption('other', Bilingual('Other', 'أخرى'), 'dots'),
];

/// The booking form's limits: `GET /booking/form` `limits.fields`
/// (`{key: {min, max}}`), by the form's field key. The App API spec's
/// values (`POST /bookings`) stand in only for a key the server didn't
/// send (the demo kit, or an older form).
abstract final class BookingLimits {
  static const _max = <String, num>{
    'rooms': 50,
    'bathrooms': 50,
    'size': 100000,
    'total_area': 10000000,
    'floors': 300,
    'facility_units': 100000,
    'units': 1000,
  };

  static const _length = <String, int>{
    'name': 100,
    'email': 200,
    'company': 160,
    'tax_number': 40,
    'zone': 20,
    'street': 120,
    'building_number': 60,
    'building_name': 100,
    'unit': 60,
    'access': 500,
    'description': 2000,
    'instructions': 1000,
  };

  /// The keys whose `max` is a number's size, not a text's length.
  static const _numbers = {
    'rooms',
    'bathrooms',
    'size',
    'total_area',
    'floors',
    'facility_units',
    'units',
    'workers',
    'hours',
  };

  static Map<String, dynamic> get _server => _limitsMap(BK.limits['fields']);

  static num? _serverMax(String k) => _limitsMap(_server[k])['max'] as num?;

  /// The most each number may be.
  static Map<String, num> get max => {
    ..._max,
    for (final k in _server.keys)
      if (_numbers.contains(k))
        if (_serverMax(k) case final m?) k: m,
  };

  /// A field's longest text in the booking form. The address fields are
  /// saved as an address (`POST /addresses`), so theirs are the saved
  /// address limits (QA B #5: street took 120, the address allows 60).
  static int? lengthOf(String k) => AddressLimits.ofField(k) ?? length[k];

  /// Each text's longest length.
  static Map<String, int> get length => {
    ..._length,
    for (final k in _server.keys)
      if (!_numbers.contains(k))
        if (_serverMax(k) case final m?) k: m.toInt(),
  };
}

Map<String, dynamic> _limitsMap(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const {};

/// `POST /bookings`' field (as a VALIDATION_ERROR names it) → the form's.
String? formFieldOfApiKey(String key) => const {
  'size': 'size',
  'rooms': 'rooms',
  'bathrooms': 'bathrooms',
  'floors': 'floors',
  'units': 'units',
  'facilityUnits': 'facility_units',
  'totalArea': 'total_area',
  'description': 'description',
  'instructions': 'instructions',
  'taxNumber': 'tax_number',
  'contact.name': 'name',
  'contact.phone': 'mobile',
  'contact.email': 'email',
  'contact.business': 'company',
  'contact.vat': 'tax_number',
  'address.area': 'area',
  'address.zone': 'zone',
  'address.street': 'street',
  'address.building': 'building_number',
  'address.buildingName': 'building_name',
  'address.unit': 'unit',
  'address.notes': 'access',
  'name': 'name',
  'email': 'email',
  'phone': 'mobile',
  'business': 'company',
}[key];

/// A saved address's lengths: `GET /booking/form` `limits.saved_address`
/// (`{key: {max}}`); the App API spec's (`POST /addresses`) only for a key
/// the server didn't send. Any text.
abstract final class AddressLimits {
  static int _of(String k, int fallback) =>
      (_limitsMap(_limitsMap(BK.limits['saved_address'])[k])['max'] as num?)
          ?.toInt() ??
      fallback;

  /// Not in `saved_address`: the booking form's `area`.
  static int get area => BookingLimits.length['area'] ?? 60;
  static int get zone => _of('zone', 10);
  static int get street => _of('street', 60);
  static int get building => _of('building_number', 20);
  static int get buildingName => _of('building_name', 100);
  static int get unit => _of('unit', 40);
  static int get floor => _of('floor', 10);
  static int get label => _of('label', 40);
  static int get accessNotes => _of('access', 500);

  /// By the booking form's field key; null for a field that isn't part of
  /// an address.
  static int? ofField(String k) => switch (k) {
    'zone' => zone,
    'street' => street,
    'building_number' => building,
    'building_name' => buildingName,
    'unit' => unit,
    'floor' => floor,
    'access' => accessNotes,
    _ => null,
  };
}

/// `ACCESS_CHIPS`.
const accessChips = <Bilingual>[
  Bilingual('Call me on arrival', 'اتصلوا بي عند الوصول'),
  Bilingual('Key with the concierge', 'المفتاح لدى الاستقبال'),
  Bilingual('Security will let you in', 'سيسمح لكم الأمن بالدخول'),
  Bilingual('Someone will be home', 'سيكون أحد في المنزل'),
];

/// `PARKING_CHIPS`.
const parkingChips = <Bilingual>[
  Bilingual('Visitor parking available', 'مواقف الزوار متاحة'),
  Bilingual('Street parking', 'مواقف في الشارع'),
  Bilingual('Basement, tell security', 'القبو، أبلغوا الأمن'),
];

/// `REQUEST_CHIPS`.
const requestChips = <Bilingual>[
  Bilingual('Pet at home', 'يوجد حيوان أليف'),
  Bilingual('Focus on the kitchen', 'التركيز على المطبخ'),
  Bilingual('Focus on bathrooms', 'التركيز على الحمامات'),
];

class ReasonOption {
  const ReasonOption(this.id, this.name);

  final String id;
  final Bilingual name;
}

/// `CANCEL_REASONS`.
const cancelReasons = <ReasonOption>[
  ReasonOption('plans', Bilingual('My plans changed', 'تغيّرت خططي')),
  ReasonOption('mistake', Bilingual('I booked by mistake', 'حجزت بالخطأ')),
  ReasonOption(
    'time',
    Bilingual('I need a different time', 'أحتاج موعدًا آخر'),
  ),
  ReasonOption('price', Bilingual('The price', 'السعر')),
  ReasonOption('other', Bilingual('Something else', 'سبب آخر')),
];

/// `SKIP_REASONS`.
const skipReasons = <ReasonOption>[
  ReasonOption(
    'access',
    Bilingual('No access to this area', 'لا يمكن الوصول إلى هذه المنطقة'),
  ),
  ReasonOption(
    'customer',
    Bilingual('Customer asked to skip', 'طلب العميل التخطي'),
  ),
  ReasonOption('time', Bilingual('Not enough time', 'الوقت غير كافٍ')),
  ReasonOption('supplies', Bilingual('Missing supplies', 'نقص في المستلزمات')),
  ReasonOption('other', Bilingual('Other reason', 'سبب آخر')),
];

/// `CONFIG.support`, for the receipt's foot.
const supportPhone = '+974 3133 3973';
const supportEmail = 'info@cleany.qa';
const supportAddress = Bilingual(
  'Marina Twins Tower A, Floor 23, No. 234, Lusail, Doha, Qatar',
  'برج مارينا توينز A، الطابق 23، رقم 234، لوسيل، الدوحة، قطر',
);

/// A saved address's label that is only a kind's name ("Home", "Office",
/// "المنزل"…): that kind (`home`, `work`, `other`), so it's shown in the
/// app's language; null for the customer's own words (QA B #17: "Office"
/// stayed English while "Home" was translated).
String? kindOfLabel(String label) => switch (label.trim().toLowerCase()) {
  'home' || 'house' || 'المنزل' || 'البيت' => 'home',
  'work' || 'العمل' => 'work',
  // Not an API kind: a label word with its own translation.
  'office' || 'المكتب' => 'office',
  'other' || 'أخرى' || 'آخر' => 'other',
  _ => null,
};
