// GENERATED once from the prototype's data files (`source/src/data/catalog.js`
// and `bookingKit.js`); edit by hand from now on. Sample content only.
// ignore_for_file: lines_longer_than_80_chars

import '../../../../core/utils/i18n.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/entities/kit_entities.dart';

const sampleServices = <CatalogService>[
  CatalogService(
    id: 'regular',
    icon: 'broom',
    img: 'svc-regular',
    pos: '42% 40%',
    rate: 40,
    minHours: 2,
    defaultHours: 3,
    recCleaners: 1,
    kind: 'home',
    name: Bilingual('Regular Home Cleaning', 'التنظيف المنزلي المنتظم'),
    short: Bilingual(
      'Keep your home fresh and tidy, week after week.',
      'منزل مرتب ومنتعش أسبوعًا بعد أسبوع.',
    ),
    desc: Bilingual(
      'A trained Cleany team member tidies and cleans your living areas, bedrooms, kitchen and bathrooms, using the right tools for each surface. Ideal for weekly upkeep or a quick refresh before guests arrive.',
      'يتولى أحد أفراد فريق كليني المدرَّب ترتيب وتنظيف غرف المعيشة والنوم والمطبخ والحمامات، باستخدام الأدوات المناسبة لكل سطح. مثالي للعناية الأسبوعية أو لتجديد سريع قبل وصول الضيوف.',
    ),
    included: [
      Bilingual(
        'Dusting and wiping all reachable surfaces',
        'إزالة الغبار ومسح جميع الأسطح التي يمكن الوصول إليها',
      ),
      Bilingual(
        'Vacuuming and mopping floors',
        'كنس الأرضيات بالمكنسة الكهربائية ومسحها',
      ),
      Bilingual(
        'Kitchen counters, sink and appliance exteriors',
        'أسطح المطبخ والمغسلة والواجهات الخارجية للأجهزة',
      ),
      Bilingual(
        'Bathrooms: toilet, shower, sink and mirrors',
        'الحمامات: المرحاض والدش والمغسلة والمرايا',
      ),
      Bilingual('Making beds and tidying rooms', 'ترتيب الأسرّة والغرف'),
      Bilingual('Emptying bins', 'تفريغ سلال المهملات'),
    ],
    excluded: [
      Bilingual(
        'Inside the oven, fridge or cabinets',
        'داخل الفرن والثلاجة والخزائن',
      ),
      Bilingual(
        'Walls, ceilings and exterior windows',
        'الجدران والأسقف والنوافذ الخارجية',
      ),
      Bilingual('Moving heavy furniture', 'تحريك الأثاث الثقيل'),
      Bilingual('Laundry and ironing', 'الغسيل والكي'),
    ],
  ),
  CatalogService(
    id: 'deep',
    icon: 'sparkle',
    img: 'svc-deep',
    pos: '50% 35%',
    rate: 55,
    minHours: 3,
    defaultHours: 4,
    recCleaners: 2,
    kind: 'home',
    name: Bilingual('Deep Cleaning', 'التنظيف العميق'),
    short: Bilingual(
      'A top-to-bottom clean for built-up dirt, stains and odors.',
      'تنظيف شامل يزيل الأوساخ المتراكمة والبقع والروائح.',
    ),
    desc: Bilingual(
      'Comprehensive, deep home cleaning by trained staff: rooms, surfaces, kitchens and bathrooms, plus sofas, seating areas and upholstery. We remove built-up dirt, stains and odors throughout the home, with the right tools and equipment for every surface.',
      'تنظيف منزلي شامل وعميق على يد فريق مدرَّب، يشمل الغرف والأسطح والمطابخ والحمامات، إلى جانب الكنب والمجالس والمفروشات، مع إزالة الأوساخ المتراكمة والبقع والروائح من مختلف أرجاء المنزل باستخدام أدوات ومعدات مناسبة لكل سطح.',
    ),
    included: [
      Bilingual(
        'Everything in Regular Home Cleaning',
        'كل ما يشمله التنظيف المنزلي المنتظم',
      ),
      Bilingual(
        'Inside the oven, fridge and microwave',
        'داخل الفرن والثلاجة والميكروويف',
      ),
      Bilingual(
        'Inside empty cabinets and drawers',
        'داخل الخزائن والأدراج الفارغة',
      ),
      Bilingual(
        'Limescale and grout in kitchen and bathrooms',
        'إزالة الترسبات وتنظيف الفواصل في المطبخ والحمامات',
      ),
      Bilingual(
        'Sofas, seating areas and upholstery',
        'الكنب والمجالس والمفروشات',
      ),
      Bilingual(
        'Doors, skirting, switches and interior glass',
        'الأبواب والوزرات والمفاتيح والزجاج الداخلي',
      ),
    ],
    excluded: [
      Bilingual('Exterior facade glass', 'زجاج الواجهات الخارجية'),
      Bilingual('Pest control', 'مكافحة الحشرات'),
      Bilingual('Mould treatment and repairs', 'معالجة العفن وأعمال الإصلاح'),
    ],
  ),
  CatalogService(
    id: 'move',
    icon: 'package',
    img: 'svc-move',
    pos: '50% 50%',
    rate: 55,
    minHours: 4,
    defaultHours: 5,
    recCleaners: 2,
    kind: 'home',
    name: Bilingual('Move-in / Move-out Cleaning', 'تنظيف الانتقال'),
    short: Bilingual(
      'An empty-home clean before you move in or hand back the keys.',
      'تنظيف المنزل الفارغ قبل السكن أو عند تسليم المفاتيح.',
    ),
    desc: Bilingual(
      'Designed for empty homes. We clean every room from top to bottom: inside wardrobes, cabinets and appliances, bathrooms descaled, floors scrubbed and windows, frames and tracks wiped, so the home is ready for its next chapter.',
      'مصمم للمنازل الفارغة. ننظف كل غرفة من الأعلى إلى الأسفل، بما في ذلك داخل الدواليب والخزائن والأجهزة، مع إزالة الترسبات من الحمامات وتنظيف الأرضيات بعمق ومسح النوافذ وإطاراتها ومجاريها، ليصبح المنزل جاهزًا لمرحلته الجديدة.',
    ),
    included: [
      Bilingual(
        'Inside wardrobes, cabinets and drawers',
        'داخل الدواليب والخزائن والأدراج',
      ),
      Bilingual('Inside all kitchen appliances', 'داخل جميع أجهزة المطبخ'),
      Bilingual(
        'Bathrooms descaled and sanitized',
        'إزالة الترسبات من الحمامات وتعقيمها',
      ),
      Bilingual(
        'Floors scrubbed and skirting wiped',
        'تنظيف الأرضيات بعمق ومسح الوزرات',
      ),
      Bilingual(
        'Interior windows, frames and tracks',
        'النوافذ الداخلية وإطاراتها ومجاريها',
      ),
      Bilingual('Balcony swept and wiped', 'كنس الشرفة ومسحها'),
    ],
    excluded: [
      Bilingual('Moving furniture or boxes', 'نقل الأثاث أو الصناديق'),
      Bilingual(
        'Painting and repairs (request maintenance)',
        'الدهان والإصلاحات (اطلبها من الصيانة)',
      ),
      Bilingual('Removing bulky waste', 'التخلص من المخلفات الكبيرة'),
    ],
  ),
  CatalogService(
    id: 'postfinish',
    icon: 'hardhat',
    img: 'svc-postfinish',
    pos: '50% 50%',
    rate: 60,
    minHours: 4,
    defaultHours: 5,
    recCleaners: 2,
    kind: 'home',
    name: Bilingual('Post-Finishing Cleaning', 'تنظيف ما بعد التشطيب'),
    short: Bilingual(
      'Clears construction dust and residue so your space is ready to use.',
      'يزيل غبار ومخلفات التشطيب ليصبح المكان جاهزًا للاستخدام.',
    ),
    desc: Bilingual(
      'We prepare homes and facilities for use once finishing work is done: fine dust and construction residue removed, then floors, glass, kitchens, bathrooms, surfaces and fittings cleaned in detail, ending with a final check of every room.',
      'نجهّز المنازل والمنشآت للاستخدام بعد انتهاء أعمال التشطيب، بإزالة الغبار الناعم ومخلفات البناء، ثم تنظيف الأرضيات والزجاج والمطابخ والحمامات والأسطح والتجهيزات بدقة، مع فحص نهائي لكل غرفة.',
    ),
    included: [
      Bilingual(
        'Fine dust removed from every surface and vent',
        'إزالة الغبار الناعم من كل الأسطح وفتحات التهوية',
      ),
      Bilingual(
        'Paint drops and cement traces on glass and fittings',
        'إزالة بقع الدهان وآثار الإسمنت عن الزجاج والتجهيزات',
      ),
      Bilingual(
        'AC grilles and light fittings wiped',
        'مسح فتحات المكيفات ووحدات الإنارة',
      ),
      Bilingual(
        'Kitchens and bathrooms detailed',
        'تنظيف دقيق للمطابخ والحمامات',
      ),
      Bilingual('Floors cleaned and polished', 'تنظيف الأرضيات وتلميعها'),
      Bilingual('Final walk-through check', 'جولة فحص نهائية'),
    ],
    excluded: [
      Bilingual('Debris haulage and skip hire', 'نقل المخلفات وتأجير الحاويات'),
      Bilingual('Touch-up painting and repairs', 'الدهان التصحيحي والإصلاحات'),
      Bilingual('AC duct cleaning', 'تنظيف مجاري المكيفات'),
    ],
  ),
  CatalogService(
    id: 'office',
    icon: 'office',
    img: 'svc-office',
    pos: '50% 55%',
    rate: 45,
    minHours: 2,
    defaultHours: 3,
    recCleaners: 1,
    kind: 'business',
    name: Bilingual('Office Cleaning', 'تنظيف المكاتب'),
    short: Bilingual(
      'A clean, healthy workplace on a schedule that suits your hours.',
      'بيئة عمل نظيفة وصحية وفق جدول يناسب ساعات عملكم.',
    ),
    desc: Bilingual(
      'Complete cleaning for offices: workstations, floors, glass, restrooms, kitchens and reception areas, with dusting, waste removal and sanitizing of high-touch surfaces. Book outside your busiest hours to keep work running smoothly.',
      'تنظيف متكامل للمكاتب يشمل مساحات العمل والأرضيات والزجاج ودورات المياه والمطابخ ومناطق الاستقبال، مع إزالة الغبار والمخلفات وتعقيم الأسطح كثيرة الاستخدام. احجز خارج ساعات الذروة ليستمر العمل بسلاسة.',
    ),
    included: [
      Bilingual(
        'Workstations and meeting rooms',
        'مساحات العمل وغرف الاجتماعات',
      ),
      Bilingual('Floors vacuumed and mopped', 'كنس الأرضيات ومسحها'),
      Bilingual('Restrooms and pantry', 'دورات المياه والمطبخ'),
      Bilingual('Glass partitions and doors', 'الفواصل والأبواب الزجاجية'),
      Bilingual(
        'High-touch surfaces sanitized',
        'تعقيم الأسطح كثيرة الاستخدام',
      ),
      Bilingual('Waste removed', 'إزالة المخلفات'),
    ],
    excluded: [
      Bilingual('Inside IT equipment', 'الأجزاء الداخلية للأجهزة الإلكترونية'),
      Bilingual('Carpet shampooing', 'غسيل السجاد بالشامبو'),
      Bilingual('Exterior facade glass', 'زجاج الواجهات الخارجية'),
    ],
  ),
];

const sampleMaintenance = <QuoteService>[
  QuoteService(
    id: 'ac',
    img: 'mt-ac',
    icon: 'snowflake',
    name: Bilingual('AC Maintenance', 'صيانة المكيفات'),
  ),
  QuoteService(
    id: 'plumbing',
    img: 'mt-plumbing',
    icon: 'drop',
    name: Bilingual('Plumbing', 'أعمال السباكة'),
  ),
  QuoteService(
    id: 'electrical',
    img: 'mt-electrical',
    icon: 'lightning',
    name: Bilingual('Electrical', 'أعمال الكهرباء'),
  ),
  QuoteService(
    id: 'painting',
    img: 'mt-painting',
    icon: 'paint',
    name: Bilingual('Painting', 'أعمال الدهان'),
  ),
  QuoteService(
    id: 'carpentry',
    img: 'mt-carpentry',
    icon: 'hammer',
    name: Bilingual('Carpentry', 'أعمال النجارة'),
  ),
  QuoteService(
    id: 'pool',
    img: 'mt-pool',
    icon: 'pool',
    name: Bilingual('Pool & Facility', 'صيانة المسابح والمرافق'),
  ),
  QuoteService(
    id: 'parquet',
    img: 'mt-parquet',
    icon: 'parquet',
    name: Bilingual('Parquet & Finishing', 'الباركيه والتشطيبات'),
  ),
  QuoteService(
    id: 'ceiling',
    img: 'mt-ceiling',
    icon: 'ceiling',
    name: Bilingual('False Ceilings', 'الأسقف المستعارة'),
  ),
  QuoteService(
    id: 'aluminium',
    img: 'mt-aluminium',
    icon: 'window',
    name: Bilingual(
      'Aluminium, Windows & Doors',
      'الألمنيوم والشبابيك والأبواب',
    ),
  ),
];

const sampleExtraServices = <QuoteService>[
  QuoteService(
    id: 'hospitality',
    img: null,
    icon: 'coffee',
    name: Bilingual('Hospitality Services', 'خدمات الضيافة'),
  ),
  QuoteService(
    id: 'carwash',
    img: null,
    icon: 'car',
    name: Bilingual('Car Wash', 'غسيل السيارات'),
  ),
  QuoteService(
    id: 'babysitting',
    img: null,
    icon: 'baby',
    name: Bilingual('Babysitting', 'جليسة الأطفال'),
  ),
  QuoteService(
    id: 'dishwasher',
    img: null,
    icon: 'wrench',
    name: Bilingual('Dishwasher Maintenance', 'صيانة جلاية الصحون'),
  ),
  QuoteService(
    id: 'parking',
    img: null,
    icon: 'parking',
    name: Bilingual('Parking Area Works', 'أعمال المواقف'),
  ),
  QuoteService(
    id: 'screed',
    img: null,
    icon: 'hardhat',
    name: Bilingual('Screed & Civil Works', 'السكريد والأعمال المدنية'),
  ),
];

const samplePartnerServices = <QuoteService>[
  QuoteService(
    id: 'pest',
    img: null,
    icon: 'bug',
    name: Bilingual('Pest Control', 'مكافحة الحشرات'),
  ),
  QuoteService(
    id: 'landscaping',
    img: null,
    icon: 'plant',
    name: Bilingual('Landscaping & Gardens', 'تنسيق الحدائق'),
  ),
  QuoteService(
    id: 'facade',
    img: null,
    icon: 'buildings',
    name: Bilingual('Window & Facade Cleaning', 'تنظيف النوافذ والواجهات'),
  ),
  QuoteService(
    id: 'upholstery',
    img: null,
    icon: 'couch',
    name: Bilingual('Upholstery & Carpet Cleaning', 'تنظيف المفروشات والسجاد'),
  ),
];

const sampleBadges = <String, CompanyBadge>{
  'inhouse': CompanyBadge(
    icon: 'sparkle',
    label: Bilingual('Cleany\'s own team', 'فريق كليني'),
  ),
  'verified': CompanyBadge(
    icon: 'sealFill',
    label: Bilingual('Checked by Cleany', 'موثّقة من كليني'),
  ),
  'eco': CompanyBadge(
    icon: 'leaf',
    label: Bilingual('Eco products', 'منتجات صديقة للبيئة'),
  ),
  'business': CompanyBadge(
    icon: 'briefcase',
    label: Bilingual('Company accounts', 'حسابات الشركات'),
  ),
  'value': CompanyBadge(
    icon: 'tag',
    label: Bilingual('Great value', 'أسعار مناسبة'),
  ),
  'fresh': CompanyBadge(
    icon: 'sparkle',
    label: Bilingual('New on Cleany', 'جديدة على كليني'),
  ),
};

/// Cleany first, then the eleven sample partner companies.
const sampleCompanies = <Company>[
  Company(
    id: 'cleany',
    mark: 'cleany',
    color: 0xFF1D1610,
    color2: 0xFF4A3824,
    coverImg: 'co-cleany',
    coverPos: '55% 35%',
    name: Bilingual('Cleany', 'كليني'),
    tagline: Bilingual('Cleany\'s own trained team', 'فريق كليني المدرَّب'),
    about: Bilingual(
      'Cleany\'s in-house team, employed, trained and supervised by Cleany. Cleaning, maintenance and support services for homes, offices and facilities across Doha and Lusail.',
      'فريق كليني الداخلي، موظفون لدى كليني ومدرّبون تحت إشرافها. خدمات النظافة والصيانة والخدمات المساندة للمنازل والمكاتب والمنشآت في الدوحة ولوسيل.',
    ),
    rating: 4.9,
    reviews: 1284,
    jobs: 5200,
    since: 2024,
    response: 5,
    languages: Bilingual(
      'English, Arabic, Tagalog, Hindi',
      'الإنجليزية، العربية، التاغالوغية، الهندية',
    ),
    badges: ['inhouse', 'verified'],
    services: {
      'regular': 40,
      'deep': 55,
      'move': 55,
      'postfinish': 60,
      'office': 45,
    },
    quotes: [
      'ac',
      'plumbing',
      'electrical',
      'painting',
      'carpentry',
      'pool',
      'parquet',
      'ceiling',
      'aluminium',
      'hospitality',
      'carwash',
      'babysitting',
      'dishwasher',
      'parking',
      'screed',
      'pest',
      'facade',
      'upholstery',
    ],
    kitExtra: [],
    reviewsList: [
      SampleReview(
        name: Bilingual('Hessa A.', 'حصة ع.'),
        rating: 5,
        days: 3,
        text: Bilingual(
          'Ana was on time and left the kitchen spotless. Booking took a minute.',
          'وصلت آنا في الموعد وتركت المطبخ نظيفًا تمامًا. والحجز استغرق دقيقة.',
        ),
      ),
      SampleReview(
        name: Bilingual('Daniel P.', 'دانيال ب.'),
        rating: 5,
        days: 9,
        text: Bilingual(
          'Deep clean before we moved in. Two cleaners, very thorough, good communication.',
          'تنظيف عميق قبل انتقالنا. عاملتان ودقة عالية وتواصل جيد.',
        ),
      ),
      SampleReview(
        name: Bilingual('Mariam K.', 'مريم ك.'),
        rating: 4,
        days: 16,
        text: Bilingual(
          'Good work overall. The balcony was missed, but support sent someone back the next day.',
          'عمل جيد بشكل عام. فاتهم تنظيف الشرفة، لكن الدعم أرسل من يكمله في اليوم التالي.',
        ),
      ),
    ],
  ),
  Company(
    id: 'lumen',
    mark: 'sun',
    color: 0xFF4F6B51,
    color2: 0xFF8AA37F,
    coverImg: 'co-lumen',
    coverPos: '50% 62%',
    name: Bilingual('Lumen Home Care', 'لومن للعناية المنزلية'),
    tagline: Bilingual(
      'Home cleaning with eco-friendly products',
      'تنظيف منزلي بمنتجات صديقة للبيئة',
    ),
    about: Bilingual(
      'A home-cleaning company for apartments and villas that uses plant-based products by default. Teams of two for deep cleans, and the same cleaner for weekly visits where possible.',
      'شركة تنظيف منزلي للشقق والفلل تستخدم المنتجات النباتية افتراضيًا. فريق من عاملتين للتنظيف العميق، والعاملة نفسها للزيارات الأسبوعية قدر الإمكان.',
    ),
    rating: 4.8,
    reviews: 642,
    jobs: 2300,
    since: 2019,
    response: 10,
    languages: Bilingual(
      'English, Arabic, Spanish',
      'الإنجليزية، العربية، الإسبانية',
    ),
    badges: ['verified', 'eco'],
    services: {'regular': 38, 'deep': 52, 'move': 54},
    quotes: [],
    kitExtra: [],
    promo: CompanyPromo(pct: 12, services: ['deep']),
    reviewsList: [
      SampleReview(
        name: Bilingual('Sarah L.', 'سارة ل.'),
        rating: 5,
        days: 5,
        text: Bilingual(
          'Love that they use plant-based products. The apartment smelled fresh, not of chemicals.',
          'أحب أنهم يستخدمون منتجات نباتية. رائحة الشقة منعشة وليست كيميائية.',
        ),
      ),
      SampleReview(
        name: Bilingual('Omar F.', 'عمر ف.'),
        rating: 5,
        days: 12,
        text: Bilingual(
          'Rosa has cleaned for us every week for two months. Consistent and careful.',
          'تنظف روزا لنا أسبوعيًا منذ شهرين. ثابتة في مستواها ودقيقة.',
        ),
      ),
    ],
  ),
  Company(
    id: 'sahab',
    mark: 'cloud',
    color: 0xFF34506D,
    color2: 0xFF7891AB,
    coverImg: 'co-sahab',
    coverPos: '50% 55%',
    name: Bilingual('Sahab Facility Cleaning', 'سحاب لتنظيف المنشآت'),
    tagline: Bilingual(
      'Offices and post-finishing cleaning',
      'تنظيف المكاتب وما بعد التشطيب',
    ),
    about: Bilingual(
      'Specialists in offices, showrooms and handovers after finishing works. Evening and weekend visits for businesses, with monthly invoices for company accounts.',
      'متخصصون في المكاتب والمعارض والتسليم بعد أعمال التشطيب. زيارات مسائية وفي عطلات نهاية الأسبوع للشركات، مع فواتير شهرية لحسابات الشركات.',
    ),
    rating: 4.7,
    reviews: 318,
    jobs: 1450,
    since: 2016,
    response: 15,
    languages: Bilingual(
      'English, Arabic, Hindi, Sinhala',
      'الإنجليزية، العربية، الهندية، السنهالية',
    ),
    badges: ['verified', 'business'],
    services: {'office': 42, 'postfinish': 58, 'deep': 56},
    quotes: [],
    kitExtra: ['com_shop', 'com_restaurant', 'com_building'],
    reviewsList: [
      SampleReview(
        name: Bilingual('Khalid M.', 'خالد م.'),
        rating: 5,
        days: 7,
        text: Bilingual(
          'Evening clean for an office of 30 desks. In and out on time, invoice the next morning.',
          'تنظيف مسائي لمكتب من 30 مكتبًا. وصلوا وغادروا في الوقت، والفاتورة في صباح اليوم التالي.',
        ),
      ),
      SampleReview(
        name: Bilingual('Aisha S.', 'عائشة س.'),
        rating: 4,
        days: 20,
        text: Bilingual(
          'Post-finishing clean of our villa. Lots of dust removed; a few paint spots left on one window.',
          'تنظيف ما بعد التشطيب لفيلتنا. أزالوا الكثير من الغبار، وبقيت بعض بقع الدهان على نافذة واحدة.',
        ),
      ),
    ],
  ),
  Company(
    id: 'najma',
    mark: 'star',
    color: 0xFF8D4F3B,
    color2: 0xFFC98A6A,
    coverImg: 'co-najma',
    coverPos: '50% 58%',
    name: Bilingual('Najma Home Services', 'نجمة للخدمات المنزلية'),
    tagline: Bilingual(
      'Friendly weekly cleaning at lower rates',
      'تنظيف أسبوعي ودود بأسعار أقل',
    ),
    about: Bilingual(
      'Small, friendly teams for weekly home cleaning at lower hourly rates. Popular with families who book the same day every week.',
      'فرق صغيرة وودودة للتنظيف المنزلي الأسبوعي بأسعار ساعة أقل. يفضّلها كثير من العائلات التي تحجز اليوم نفسه كل أسبوع.',
    ),
    rating: 4.6,
    reviews: 455,
    jobs: 1900,
    since: 2018,
    response: 20,
    languages: Bilingual(
      'English, Arabic, Malay, Swahili',
      'الإنجليزية، العربية، الملايوية، السواحيلية',
    ),
    badges: ['verified', 'value'],
    services: {'regular': 35, 'deep': 50},
    quotes: [],
    kitExtra: [],
    promo: CompanyPromo(pct: 10, services: ['regular']),
    reviewsList: [
      SampleReview(
        name: Bilingual('Ahmed R.', 'أحمد ر.'),
        rating: 5,
        days: 4,
        text: Bilingual(
          'Great value for weekly cleaning. Friendly team, always on time.',
          'قيمة ممتازة للتنظيف الأسبوعي. فريق لطيف ودائمًا في الموعد.',
        ),
      ),
      SampleReview(
        name: Bilingual('Noura H.', 'نورة ح.'),
        rating: 4,
        days: 14,
        text: Bilingual(
          'Good regular clean. I add supplies at checkout since they don\'t always carry everything.',
          'تنظيف دوري جيد. أضيف المستلزمات عند الحجز لأنهم لا يحملون كل شيء دائمًا.',
        ),
      ),
    ],
  ),
  Company(
    id: 'breeze',
    mark: 'wind',
    color: 0xFF225E68,
    color2: 0xFF5FA3A8,
    coverImg: 'co-breeze',
    coverPos: '50% 45%',
    name: Bilingual('Breeze Technical Services', 'بريز للخدمات الفنية'),
    tagline: Bilingual(
      'AC, electrical and plumbing',
      'المكيفات والكهرباء والسباكة',
    ),
    about: Bilingual(
      'Technicians for AC servicing, electrical and plumbing work in homes and offices. A free inspection first, then a written quote before any work starts.',
      'فنيون لصيانة المكيفات وأعمال الكهرباء والسباكة في المنازل والمكاتب. معاينة مجانية أولًا، ثم عرض سعر مكتوب قبل بدء أي عمل.',
    ),
    rating: 4.8,
    reviews: 211,
    jobs: 980,
    since: 2015,
    response: 30,
    languages: Bilingual(
      'English, Arabic, Hindi',
      'الإنجليزية، العربية، الهندية',
    ),
    badges: ['verified', 'fresh'],
    services: {},
    quotes: ['ac', 'electrical', 'plumbing', 'dishwasher'],
    kitExtra: [],
    reviewsList: [
      SampleReview(
        name: Bilingual('Yousef T.', 'يوسف ت.'),
        rating: 5,
        days: 6,
        text: Bilingual(
          'Came for the inspection the same afternoon, quote by evening, AC fixed the next day.',
          'جاؤوا للمعاينة عصر اليوم نفسه، ووصل العرض مساءً، وأُصلح المكيف في اليوم التالي.',
        ),
      ),
      SampleReview(
        name: Bilingual('Lina B.', 'لينا ب.'),
        rating: 5,
        days: 18,
        text: Bilingual(
          'Clear quote, no surprises. The electrician explained everything.',
          'عرض سعر واضح دون مفاجآت، وشرح الكهربائي كل شيء.',
        ),
      ),
    ],
  ),
  Company(
    id: 'wadi',
    mark: 'waves',
    color: 0xFF2D5683,
    color2: 0xFF6B97C4,
    coverImg: 'co-wadi',
    coverPos: '50% 55%',
    name: Bilingual('Wadi Pools & Facilities', 'وادي للمسابح والمرافق'),
    tagline: Bilingual(
      'Pools, painting and finishing work',
      'المسابح والدهان وأعمال التشطيب',
    ),
    about: Bilingual(
      'Pool cleaning and maintenance, painting, carpentry and parquet for villas and compounds. Weekly pool plans or one-off jobs after a free inspection.',
      'تنظيف المسابح وصيانتها، والدهان والنجارة والباركيه للفلل والمجمعات. باقات أسبوعية للمسابح أو أعمال لمرة واحدة بعد معاينة مجانية.',
    ),
    rating: 4.6,
    reviews: 97,
    jobs: 420,
    since: 2020,
    response: 45,
    languages: Bilingual(
      'English, Arabic, Urdu',
      'الإنجليزية، العربية، الأردية',
    ),
    badges: ['verified'],
    services: {},
    quotes: ['pool', 'painting', 'carpentry', 'parquet'],
    kitExtra: [],
    reviewsList: [
      SampleReview(
        name: Bilingual('Fahad N.', 'فهد ن.'),
        rating: 5,
        days: 8,
        text: Bilingual(
          'Weekly pool service for our compound villa. The water has been clear all season.',
          'خدمة أسبوعية لمسبح فيلتنا في المجمع، والماء صافٍ طوال الموسم.',
        ),
      ),
      SampleReview(
        name: Bilingual('Rania W.', 'رانيا و.'),
        rating: 4,
        days: 25,
        text: Bilingual(
          'Repainted two bedrooms neatly. Took a day longer than quoted.',
          'أعادوا دهان غرفتين بعناية، واستغرق العمل يومًا أكثر من المتوقع.',
        ),
      ),
    ],
  ),
  Company(
    id: 'sidra',
    mark: 'tree',
    color: 0xFF55663A,
    color2: 0xFF9AAB6C,
    coverImg: null,
    coverPos: null,
    name: Bilingual('Sidra Cleaning Services', 'سدرة لخدمات التنظيف'),
    tagline: Bilingual(
      'Homes and offices, with the same team each week',
      'المنازل والمكاتب، بالفريق نفسه كل أسبوع',
    ),
    about: Bilingual(
      'A family-run cleaning company named after the sidra tree. Fixed teams for weekly home visits, evening office cleaning, and sofa and carpet care after a free inspection.',
      'شركة تنظيف عائلية تحمل اسم شجرة السدرة. فرق ثابتة للزيارات المنزلية الأسبوعية، وتنظيف المكاتب مساءً، والعناية بالكنب والسجاد بعد معاينة مجانية.',
    ),
    rating: 4.9,
    reviews: 388,
    jobs: 1650,
    since: 2017,
    response: 10,
    languages: Bilingual(
      'English, Arabic, Tagalog',
      'الإنجليزية، العربية، التاغالوغية',
    ),
    badges: ['verified'],
    services: {'regular': 37, 'deep': 51, 'move': 53, 'office': 43},
    quotes: ['upholstery'],
    kitExtra: [],
    reviewsList: [
      SampleReview(
        name: Bilingual('Huda M.', 'هدى م.'),
        rating: 5,
        days: 2,
        text: Bilingual(
          'Same two ladies every Sunday. They know exactly how we like the house.',
          'السيدتان نفسهما كل أحد، وتعرفان تمامًا كيف نحب ترتيب البيت.',
        ),
      ),
      SampleReview(
        name: Bilingual('Peter G.', 'بيتر ج.'),
        rating: 5,
        days: 11,
        text: Bilingual(
          'Move-out clean for our flat. The agent returned the full deposit.',
          'تنظيف شقتنا عند المغادرة، وأعاد الوكيل التأمين كاملًا.',
        ),
      ),
    ],
  ),
  Company(
    id: 'haris',
    mark: 'bug',
    color: 0xFF5C4A2C,
    color2: 0xFFA68A55,
    coverImg: null,
    coverPos: null,
    name: Bilingual('Haris Pest Control', 'حارس لمكافحة الحشرات'),
    tagline: Bilingual(
      'Licensed pest control for homes and businesses',
      'مكافحة حشرات مرخّصة للمنازل والشركات',
    ),
    about: Bilingual(
      'Licensed technicians for cockroaches, ants, bed bugs, termites and rodents. A free inspection, a written treatment plan, and a follow-up visit included.',
      'فنيون مرخّصون لمكافحة الصراصير والنمل وبق الفراش والنمل الأبيض والقوارض. معاينة مجانية وخطة علاج مكتوبة وزيارة متابعة مشمولة.',
    ),
    rating: 4.8,
    reviews: 264,
    jobs: 1320,
    since: 2012,
    response: 25,
    languages: Bilingual(
      'English, Arabic, Hindi, Urdu',
      'الإنجليزية، العربية، الهندية، الأردية',
    ),
    badges: ['verified'],
    services: {},
    quotes: ['pest'],
    kitExtra: [],
    reviewsList: [
      SampleReview(
        name: Bilingual('Salman K.', 'سلمان ك.'),
        rating: 5,
        days: 4,
        text: Bilingual(
          'Explained what was safe for the children and came back after two weeks to check.',
          'شرحوا ما هو آمن للأطفال، وعادوا بعد أسبوعين للتأكد.',
        ),
      ),
      SampleReview(
        name: Bilingual('Grace O.', 'غريس أ.'),
        rating: 4,
        days: 19,
        text: Bilingual(
          'Ants gone after the second visit. Arrived a little late the first time.',
          'اختفى النمل بعد الزيارة الثانية، وتأخروا قليلًا في المرة الأولى.',
        ),
      ),
    ],
  ),
  Company(
    id: 'bareeq',
    mark: 'buildings',
    color: 0xFF4C4370,
    color2: 0xFF8D82B5,
    coverImg: null,
    coverPos: null,
    name: Bilingual('Bareeq Facade & Windows', 'بريق للواجهات والنوافذ'),
    tagline: Bilingual(
      'Rope-access window and facade cleaning',
      'تنظيف النوافذ والواجهات بالحبال',
    ),
    about: Bilingual(
      'Certified rope-access teams for towers, villas and showrooms: windows, glass facades, cladding and skylights. A free site inspection, then a fixed quote.',
      'فرق معتمدة للعمل بالحبال في الأبراج والفلل والمعارض: النوافذ والواجهات الزجاجية والكسوة والمناور. معاينة مجانية للموقع، ثم عرض سعر ثابت.',
    ),
    rating: 4.7,
    reviews: 176,
    jobs: 760,
    since: 2014,
    response: 30,
    languages: Bilingual(
      'English, Arabic, Nepali',
      'الإنجليزية، العربية، النيبالية',
    ),
    badges: ['verified', 'business'],
    services: {},
    quotes: ['facade', 'aluminium'],
    kitExtra: [],
    reviewsList: [
      SampleReview(
        name: Bilingual('Tariq A.', 'طارق ع.'),
        rating: 5,
        days: 6,
        text: Bilingual(
          'All 40 floors of our tower done in a week, with no disruption for residents.',
          'نظّفوا طوابق برجنا الأربعين خلال أسبوع دون إزعاج السكان.',
        ),
      ),
      SampleReview(
        name: Bilingual('Melissa D.', 'ميليسا د.'),
        rating: 4,
        days: 23,
        text: Bilingual(
          'Spotless villa windows. Booking the date took a few calls.',
          'نوافذ الفيلا نظيفة تمامًا، لكن تحديد الموعد احتاج إلى عدة مكالمات.',
        ),
      ),
    ],
  ),
  Company(
    id: 'majlis',
    mark: 'couch',
    color: 0xFF7A3F50,
    color2: 0xFFC07E8C,
    coverImg: null,
    coverPos: null,
    name: Bilingual('Majlis Upholstery Care', 'المجلس للعناية بالمفروشات'),
    tagline: Bilingual(
      'Sofas, majlis seating, carpets and curtains',
      'الكنب والمجالس والسجاد والستائر',
    ),
    about: Bilingual(
      'Steam and dry cleaning for sofas, majlis cushions, carpets, rugs and curtains at your home. Quick-dry methods, so the room is ready the same evening.',
      'تنظيف بالبخار والتنظيف الجاف للكنب ووسائد المجالس والسجاد والبسط والستائر في منزلك، بطرق سريعة الجفاف لتعود الغرفة جاهزة في المساء نفسه.',
    ),
    rating: 4.9,
    reviews: 41,
    jobs: 150,
    since: 2023,
    response: 20,
    languages: Bilingual(
      'English, Arabic, Bengali',
      'الإنجليزية، العربية، البنغالية',
    ),
    badges: ['verified', 'fresh'],
    services: {},
    quotes: ['upholstery'],
    kitExtra: [],
    reviewsList: [
      SampleReview(
        name: Bilingual('Alanoud S.', 'العنود س.'),
        rating: 5,
        days: 3,
        text: Bilingual(
          'Our majlis looks new again, and it was dry by dinner.',
          'عاد مجلسنا كأنه جديد، وجفّ قبل العشاء.',
        ),
      ),
      SampleReview(
        name: Bilingual('Ravi P.', 'رافي ب.'),
        rating: 5,
        days: 15,
        text: Bilingual(
          'Coffee stains out of a cream rug. Fair price.',
          'أزالوا بقع القهوة عن سجادة كريمية بسعر عادل.',
        ),
      ),
    ],
  ),
  Company(
    id: 'rawdah',
    mark: 'plant',
    color: 0xFF2F5D43,
    color2: 0xFF6FA27F,
    coverImg: null,
    coverPos: null,
    name: Bilingual('Rawdah Landscaping', 'روضة لتنسيق الحدائق'),
    tagline: Bilingual(
      'Gardens, irrigation and outdoor areas',
      'الحدائق والري والمساحات الخارجية',
    ),
    about: Bilingual(
      'Garden design and upkeep for villas and compounds: lawns, planting, irrigation repairs and pool surrounds. Monthly plans or one-off work after a free visit.',
      'تصميم الحدائق والعناية بها للفلل والمجمعات: المسطحات الخضراء والزراعة وإصلاح الري ومحيط المسابح. باقات شهرية أو أعمال لمرة واحدة بعد زيارة مجانية.',
    ),
    rating: 4.5,
    reviews: 58,
    jobs: 210,
    since: 2021,
    response: 40,
    languages: Bilingual(
      'English, Arabic, Malayalam',
      'الإنجليزية، العربية، المالايالامية',
    ),
    badges: ['verified', 'fresh'],
    services: {},
    quotes: ['landscaping', 'pool'],
    kitExtra: [],
    reviewsList: [
      SampleReview(
        name: Bilingual('Jassim H.', 'جاسم ح.'),
        rating: 5,
        days: 9,
        text: Bilingual(
          'Fixed the drip irrigation and replanted the front garden before the cool season.',
          'أصلحوا الري بالتنقيط وأعادوا زراعة الحديقة الأمامية قبل موسم الاعتدال.',
        ),
      ),
      SampleReview(
        name: Bilingual('Claire B.', 'كلير ب.'),
        rating: 4,
        days: 27,
        text: Bilingual(
          'Good work on the lawn. The quote took two days to arrive.',
          'عمل جيد في المسطح الأخضر، لكن عرض السعر وصل بعد يومين.',
        ),
      ),
    ],
  ),
  Company(
    id: 'saqr',
    mark: 'bird',
    color: 0xFF2F4250,
    color2: 0xFF6F8796,
    coverImg: null,
    coverPos: null,
    name: Bilingual('Al Saqr Facility Management', 'الصقر لإدارة المرافق'),
    tagline: Bilingual(
      'Office cleaning and building services',
      'تنظيف المكاتب وخدمات المباني',
    ),
    about: Bilingual(
      'Facility services for offices, clinics and residential buildings: daily and post-finishing cleaning, plus AC, electrical, pest and facade work after a free inspection.',
      'خدمات المرافق للمكاتب والعيادات والمباني السكنية: التنظيف اليومي وتنظيف ما بعد التشطيب، إلى جانب أعمال المكيفات والكهرباء ومكافحة الحشرات والواجهات بعد معاينة مجانية.',
    ),
    rating: 4.7,
    reviews: 529,
    jobs: 3100,
    since: 2011,
    response: 15,
    languages: Bilingual(
      'English, Arabic, Hindi, Tagalog',
      'الإنجليزية، العربية، الهندية، التاغالوغية',
    ),
    badges: ['verified', 'business'],
    services: {'office': 44, 'postfinish': 59, 'deep': 57},
    quotes: ['facade', 'ac', 'electrical', 'pest'],
    kitExtra: [
      'com_shop',
      'com_building',
      'fm_integrated',
      'fm_soft',
      'fm_hard',
    ],
    reviewsList: [
      SampleReview(
        name: Bilingual('Noor E.', 'نور ع.'),
        rating: 5,
        days: 5,
        text: Bilingual(
          'They clean our clinic every evening and handle the AC contract too. One call for everything.',
          'ينظفون عيادتنا كل مساء ويتولون عقد المكيفات أيضًا، اتصال واحد لكل شيء.',
        ),
      ),
      SampleReview(
        name: Bilingual('Martin L.', 'مارتن ل.'),
        rating: 4,
        days: 13,
        text: Bilingual(
          'Solid post-finishing clean of two office floors. A few vents needed a second pass.',
          'تنظيف جيد لطابقين من المكاتب بعد التشطيب، واحتاجت بعض فتحات التهوية إلى جولة ثانية.',
        ),
      ),
    ],
  ),
];

const sampleCategoryGroups = <CategoryGroup>[
  CategoryGroup(
    id: 'cleaning',
    icon: 'broom',
    tint: 0xFFB38446,
    img: 'svc-deep',
    name: Bilingual('Cleaning services', 'خدمات التنظيف'),
    sub: Bilingual(
      'Book by the hour, one or several services in one visit',
      'احجز بالساعة، خدمة واحدة أو عدة خدمات في زيارة واحدة',
    ),
    kit: [
      'residential_cleaning',
      'deep_cleaning',
      'office_cleaning',
      'commercial_cleaning',
    ],
  ),
  CategoryGroup(
    id: 'maintenance',
    icon: 'wrench',
    tint: 0xFF2F7480,
    img: 'mt-ac',
    name: Bilingual('Maintenance services', 'خدمات الصيانة'),
    sub: Bilingual(
      'A free inspection first, then a clear quote',
      'معاينة مجانية أولًا، ثم عرض سعر واضح',
    ),
    kit: [
      'ac_maintenance',
      'electrical_maintenance',
      'plumbing',
      'general_repairs',
      'pest_control',
      'facility_management',
      'other_services',
    ],
  ),
];

const sampleKitCategories = <KitCategory>[
  KitCategory(
    k: 'residential_cleaning',
    family: 'cleaning',
    name: Bilingual('Residential Cleaning', 'تنظيف المنازل'),
    desc: Bilingual('Apartments, villas and homes', 'الشقق والفلل والمنازل'),
    types: [
      KitType(
        k: 'res_regular',
        name: Bilingual('Regular home cleaning', 'تنظيف منزلي دوري'),
        partnerOnly: false,
        estRate: 40,
      ),
      KitType(
        k: 'res_move',
        name: Bilingual(
          'Move-in / move-out cleaning',
          'تنظيف الانتقال (دخول أو خروج)',
        ),
        partnerOnly: false,
        estRate: 55,
      ),
      KitType(
        k: 'res_postfinish',
        name: Bilingual('After-finishing cleaning', 'تنظيف ما بعد التشطيب'),
        partnerOnly: false,
        estRate: 60,
      ),
    ],
  ),
  KitCategory(
    k: 'commercial_cleaning',
    family: 'cleaning',
    name: Bilingual('Commercial Cleaning', 'التنظيف التجاري'),
    desc: Bilingual(
      'Shops, restaurants, buildings and facades',
      'المحلات والمطاعم والمباني والواجهات',
    ),
    types: [
      KitType(
        k: 'com_shop',
        name: Bilingual('Shops and showrooms', 'المحلات وصالات العرض'),
        partnerOnly: false,
        estRate: 45,
      ),
      KitType(
        k: 'com_restaurant',
        name: Bilingual('Restaurants and cafés', 'المطاعم والمقاهي'),
        partnerOnly: false,
        estRate: 50,
      ),
      KitType(
        k: 'com_building',
        name: Bilingual(
          'Buildings and common areas',
          'المباني والمناطق المشتركة',
        ),
        partnerOnly: false,
        estRate: 45,
      ),
      KitType(
        k: 'com_facade',
        name: Bilingual('Glass facade cleaning', 'تنظيف واجهات الزجاج'),
        partnerOnly: false,
      ),
      KitType(
        k: 'com_hospital',
        name: Bilingual(
          'Hospital and clinic cleaning and disinfection',
          'تنظيف وتعقيم المستشفيات والعيادات',
        ),
        partnerOnly: false,
      ),
    ],
  ),
  KitCategory(
    k: 'deep_cleaning',
    family: 'cleaning',
    name: Bilingual('Deep Cleaning', 'التنظيف العميق'),
    desc: Bilingual(
      'Top to bottom, kitchens, bathrooms and upholstery',
      'تنظيف شامل للمطابخ والحمامات والمفروشات',
    ),
    types: [
      KitType(
        k: 'deep_home',
        name: Bilingual('Full home deep cleaning', 'تنظيف عميق للمنزل بالكامل'),
        partnerOnly: false,
        estRate: 55,
      ),
      KitType(
        k: 'deep_kitchen',
        name: Bilingual('Kitchen deep cleaning', 'تنظيف عميق للمطبخ'),
        partnerOnly: false,
        estRate: 55,
      ),
      KitType(
        k: 'deep_bath',
        name: Bilingual('Bathroom deep cleaning', 'تنظيف عميق للحمامات'),
        partnerOnly: false,
        estRate: 55,
      ),
      KitType(
        k: 'deep_upholstery',
        name: Bilingual(
          'Sofas, carpets and mattresses',
          'الكنب والسجاد والمراتب',
        ),
        partnerOnly: false,
      ),
    ],
  ),
  KitCategory(
    k: 'office_cleaning',
    family: 'cleaning',
    name: Bilingual('Office Cleaning', 'تنظيف المكاتب'),
    desc: Bilingual('Offices and company premises', 'المكاتب ومقرات الشركات'),
    types: [
      KitType(
        k: 'off_regular',
        name: Bilingual('Regular office cleaning', 'تنظيف مكتبي دوري'),
        partnerOnly: false,
        estRate: 45,
      ),
      KitType(
        k: 'off_deep',
        name: Bilingual('Deep office cleaning', 'تنظيف عميق للمكاتب'),
        partnerOnly: false,
        estRate: 55,
      ),
    ],
  ),
  KitCategory(
    k: 'facility_management',
    family: 'facility',
    name: Bilingual('Facility Management', 'إدارة المرافق'),
    desc: Bilingual(
      'Buildings, compounds and service contracts',
      'المباني والمجمعات وعقود الخدمات',
    ),
    types: [
      KitType(
        k: 'fm_integrated',
        name: Bilingual(
          'Integrated facility management',
          'إدارة مرافق متكاملة',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'fm_soft',
        name: Bilingual(
          'Soft services (cleaning, hospitality)',
          'الخدمات المساندة (التنظيف والضيافة)',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'fm_hard',
        name: Bilingual(
          'Technical maintenance (MEP)',
          'الصيانة الفنية (الكهروميكانيكية)',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'fm_pools',
        name: Bilingual(
          'Pool and facility maintenance',
          'صيانة برك المياه والمرافق',
        ),
        partnerOnly: false,
      ),
    ],
  ),
  KitCategory(
    k: 'ac_maintenance',
    family: 'maintenance',
    name: Bilingual('AC Maintenance', 'صيانة المكيفات'),
    desc: Bilingual(
      'Servicing, repairs, gas and installation',
      'الصيانة والإصلاح وتعبئة الغاز والتركيب',
    ),
    types: [
      KitType(
        k: 'ac_service',
        name: Bilingual('AC servicing and cleaning', 'صيانة وتنظيف المكيفات'),
        partnerOnly: false,
      ),
      KitType(
        k: 'ac_repair',
        name: Bilingual('AC not cooling / repair', 'المكيف لا يبرّد / إصلاح'),
        partnerOnly: false,
      ),
      KitType(
        k: 'ac_gas',
        name: Bilingual('Gas refill', 'تعبئة غاز'),
        partnerOnly: false,
      ),
      KitType(
        k: 'ac_install',
        name: Bilingual('Installation or relocation', 'تركيب أو نقل مكيف'),
        partnerOnly: false,
      ),
      KitType(
        k: 'ac_duct',
        name: Bilingual('Duct cleaning', 'تنظيف مجاري الهواء'),
        partnerOnly: false,
      ),
    ],
  ),
  KitCategory(
    k: 'electrical_maintenance',
    family: 'maintenance',
    name: Bilingual('Electrical Maintenance', 'الصيانة الكهربائية'),
    desc: Bilingual(
      'Power, lights, sockets and wiring',
      'الكهرباء والإنارة والمقابس والتمديدات',
    ),
    types: [
      KitType(
        k: 'el_power',
        name: Bilingual(
          'Power cut or tripping breaker',
          'انقطاع الكهرباء أو فصل القاطع',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'el_lights',
        name: Bilingual('Lights and fittings', 'الإنارة والتركيبات'),
        partnerOnly: false,
      ),
      KitType(
        k: 'el_sockets',
        name: Bilingual('Sockets and switches', 'المقابس والمفاتيح'),
        partnerOnly: false,
      ),
      KitType(
        k: 'el_wiring',
        name: Bilingual(
          'Wiring and distribution board',
          'التمديدات ولوحة التوزيع',
        ),
        partnerOnly: false,
      ),
    ],
  ),
  KitCategory(
    k: 'plumbing',
    family: 'maintenance',
    name: Bilingual('Plumbing', 'السباكة'),
    desc: Bilingual(
      'Leaks, blockages, heaters and fixtures',
      'التسريبات والانسدادات والسخانات والتركيبات',
    ),
    types: [
      KitType(
        k: 'pl_leak',
        name: Bilingual('Water leak', 'تسريب مياه'),
        partnerOnly: false,
      ),
      KitType(
        k: 'pl_block',
        name: Bilingual('Blocked drain or toilet', 'انسداد صرف أو مرحاض'),
        partnerOnly: false,
      ),
      KitType(
        k: 'pl_heater',
        name: Bilingual('Water heater', 'سخان المياه'),
        partnerOnly: false,
      ),
      KitType(
        k: 'pl_fixtures',
        name: Bilingual(
          'Taps, sinks and fixtures',
          'الحنفيات والمغاسل والتركيبات',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'pl_pump',
        name: Bilingual('Water pump or tank', 'مضخة أو خزان المياه'),
        partnerOnly: false,
      ),
    ],
  ),
  KitCategory(
    k: 'general_repairs',
    family: 'repair',
    name: Bilingual('General Repairs', 'الإصلاحات العامة'),
    desc: Bilingual(
      'Carpentry, painting, doors, ceilings and more',
      'النجارة والدهان والأبواب والأسقف وغيرها',
    ),
    types: [
      KitType(
        k: 'gr_carpentry',
        name: Bilingual(
          'Carpentry, doors and kitchens',
          'النجارة والأبواب والمطابخ',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'gr_painting',
        name: Bilingual('Painting and walls', 'الدهان والجدران'),
        partnerOnly: false,
      ),
      KitType(
        k: 'gr_aluminium',
        name: Bilingual(
          'Aluminium, windows and metalwork',
          'الألمنيوم والشبابيك والحدادة',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'gr_floors',
        name: Bilingual(
          'Parquet, tiles and finishing',
          'الباركيه والبلاط والتشطيبات',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'gr_ceilings',
        name: Bilingual('False ceilings', 'الأسقف المستعارة'),
        partnerOnly: false,
      ),
      KitType(
        k: 'gr_civil',
        name: Bilingual('Screed and civil works', 'السكريد والأعمال المدنية'),
        partnerOnly: false,
      ),
      KitType(
        k: 'gr_appliance',
        name: Bilingual(
          'Appliances (dishwasher and others)',
          'الأجهزة المنزلية (الجلاية وغيرها)',
        ),
        partnerOnly: false,
      ),
      KitType(
        k: 'gr_other',
        name: Bilingual('Another repair', 'إصلاح آخر'),
        partnerOnly: false,
      ),
    ],
  ),
  KitCategory(
    k: 'pest_control',
    family: 'maintenance',
    name: Bilingual('Pest Control', 'مكافحة الحشرات'),
    desc: Bilingual(
      'Insects, rodents and termites',
      'الحشرات والقوارض والنمل الأبيض',
    ),
    types: [
      KitType(
        k: 'pc_general',
        name: Bilingual('Cockroaches and ants', 'الصراصير والنمل'),
        partnerOnly: false,
      ),
      KitType(
        k: 'pc_bedbugs',
        name: Bilingual('Bed bugs', 'بق الفراش'),
        partnerOnly: false,
      ),
      KitType(
        k: 'pc_rodents',
        name: Bilingual('Rats and mice', 'الفئران والجرذان'),
        partnerOnly: false,
      ),
      KitType(
        k: 'pc_termites',
        name: Bilingual('Termites', 'النمل الأبيض'),
        partnerOnly: false,
      ),
      KitType(
        k: 'pc_flying',
        name: Bilingual('Mosquitoes and flies', 'البعوض والذباب'),
        partnerOnly: false,
      ),
    ],
  ),
  KitCategory(
    k: 'other_services',
    family: 'other',
    name: Bilingual('Other Services', 'خدمات أخرى'),
    desc: Bilingual(
      'Hospitality, car wash, babysitting and more',
      'الضيافة وغسيل السيارات وجليسة الأطفال وغيرها',
    ),
    types: [
      KitType(
        k: 'ot_hospitality',
        name: Bilingual('Hospitality services', 'خدمات الضيافة'),
        partnerOnly: false,
      ),
      KitType(
        k: 'ot_carwash',
        name: Bilingual('Car wash', 'غسيل السيارات'),
        partnerOnly: false,
      ),
      KitType(
        k: 'ot_babysitting',
        name: Bilingual('Babysitting', 'جليسة الأطفال'),
        partnerOnly: false,
      ),
      KitType(
        k: 'ot_parking',
        name: Bilingual('Parking area works', 'أعمال المواقف'),
        partnerOnly: false,
      ),
      KitType(
        k: 'ot_landscaping',
        name: Bilingual(
          'Landscaping and gardens',
          'تنسيق الحدائق والعناية بها',
        ),
        partnerOnly: true,
      ),
      KitType(
        k: 'ot_other',
        name: Bilingual('Something else', 'خدمة أخرى'),
        partnerOnly: false,
      ),
    ],
  ),
];

const sampleFamilies = <String, Bilingual>{
  'cleaning': Bilingual('Cleaning', 'التنظيف'),
  'maintenance': Bilingual('Maintenance', 'الصيانة'),
  'repair': Bilingual('Repairs', 'الإصلاحات'),
  'facility': Bilingual('Facility management', 'إدارة المرافق'),
  'other': Bilingual('Other services', 'خدمات أخرى'),
};

const sampleWindows = <KitWindow>[
  KitWindow(
    k: 'morning',
    name: Bilingual('Morning', 'صباحًا'),
    from: '08:00',
    to: '12:00',
  ),
  KitWindow(
    k: 'afternoon',
    name: Bilingual('Afternoon', 'ظهرًا'),
    from: '12:00',
    to: '16:00',
  ),
  KitWindow(
    k: 'evening',
    name: Bilingual('Evening', 'مساءً'),
    from: '16:00',
    to: '20:00',
  ),
];

const sampleHours = KitHours(
  days: {
    'sat': ['08:00', '20:00'],
    'sun': ['08:00', '20:00'],
    'mon': ['08:00', '20:00'],
    'tue': ['08:00', '20:00'],
    'wed': ['08:00', '20:00'],
    'thu': ['08:00', '20:00'],
    'fri': ['13:00', '20:00'],
  },
  leadMinutes: 120,
  daysAhead: 30,
);

const sampleConfirmNote = Bilingual(
  'Cleany confirms the exact arrival time within your preferred time of day.',
  'تؤكد كليني موعد الوصول بالضبط ضمن الفترة التي اخترتها.',
);
