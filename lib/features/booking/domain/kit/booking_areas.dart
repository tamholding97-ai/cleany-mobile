import '../../../../core/utils/i18n.dart';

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

/// `PROPERTY_TYPES`.
const propertyTypes = <PropertyTypeOption>[
  PropertyTypeOption('apartment', Bilingual('Apartment', 'شقة'), 'apartment'),
  PropertyTypeOption('villa', Bilingual('Villa', 'فيلا'), 'villa'),
  PropertyTypeOption(
    'townhouse',
    Bilingual('Townhouse', 'تاون هاوس'),
    'townhouse',
  ),
  PropertyTypeOption('office', Bilingual('Office', 'مكتب'), 'office'),
];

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
