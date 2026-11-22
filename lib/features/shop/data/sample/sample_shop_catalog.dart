// The catalogue: `data/shopCatalog.js`. Names, sizes, prices, stock and
// ratings are placeholders until the dashboard holds the real ones.
import '../../../../core/utils/i18n.dart' show Bilingual;
import '../../domain/entities/shop_entities.dart';

const shopCategories = <ShopCategory>[
  ShopCategory(
    key: 'solutions',
    name: Bilingual('Cleaning Solutions', 'منظفات الأسطح'),
    desc: Bilingual(
      'Surface cleaners, disinfectants and sprays.',
      'منظفات الأسطح والمطهرات والبخاخات.',
    ),
    tint1: 0xFFE3ECF4,
    tint2: 0xFFCFDEEE,
  ),
  ShopCategory(
    key: 'laundry',
    name: Bilingual('Laundry Care', 'العناية بالغسيل'),
    desc: Bilingual(
      'Detergents, fabric softeners and stain removers.',
      'منظفات الغسيل ومنعّمات الأقمشة ومزيلات البقع.',
    ),
    tint1: 0xFFEBE8F6,
    tint2: 0xFFD9D4F0,
  ),
  ShopCategory(
    key: 'kitchen',
    name: Bilingual('Kitchen Care', 'العناية بالمطبخ'),
    desc: Bilingual(
      'Dishwashing and kitchen cleaning essentials.',
      'مستلزمات غسيل الصحون وتنظيف المطبخ.',
    ),
    tint1: 0xFFF6EFD6,
    tint2: 0xFFEFE2B6,
  ),
  ShopCategory(
    key: 'tools',
    name: Bilingual('Cleaning Tools', 'أدوات التنظيف'),
    desc: Bilingual(
      'Cloths, brushes, sponges and accessories.',
      'المناشف والفرش والإسفنج والإكسسوارات.',
    ),
    tint1: 0xFFE2EFE7,
    tint2: 0xFFCDE5D6,
  ),
  ShopCategory(
    key: 'fragrance',
    name: Bilingual('Home Fragrance', 'معطّرات المنزل'),
    desc: Bilingual(
      'Room sprays and home fragrances.',
      'معطّرات الغرف وروائح المنزل.',
    ),
    tint1: 0xFFF5E8E4,
    tint2: 0xFFECD6CF,
  ),
  ShopCategory(
    key: 'bathroom',
    name: Bilingual('Bathroom Care', 'العناية بالحمّام'),
    desc: Bilingual(
      'Bathroom and toilet cleaning products.',
      'منتجات تنظيف الحمّام والمرحاض.',
    ),
    tint1: 0xFFE0F0F1,
    tint2: 0xFFC9E5E8,
  ),
];

/// A catalogue line: id, stock at the start of the demo.
class ShopSeedProduct {
  const ShopSeedProduct({
    required this.id,
    required this.category,
    required this.art,
    required this.name,
    required this.size,
    required this.price,
    required this.stock,
    required this.rating,
    required this.reviews,
    required this.desc,
    required this.how,
    this.best = false,
    this.team = false,
    this.wasPrice,
    this.offer,
  });

  final String id, category, art;
  final num? wasPrice;
  final ProductOffer? offer;
  final Bilingual name, size, desc, how;
  final num price;
  final int stock;
  final double rating;
  final int reviews;
  final bool best, team;
}

const shopProducts = <ShopSeedProduct>[
  ShopSeedProduct(
    id: 'degreaser',
    category: 'solutions',
    art: 'degreaser',
    name: Bilingual('All-Purpose Degreaser', 'مزيل الدهون متعدد الاستخدامات'),
    size: Bilingual('750 ml', '750 مل'),
    price: 18,
    stock: 40,
    rating: 4.8,
    reviews: 126,
    desc: Bilingual(
      'Cuts through grease on kitchen tops, hobs and tiles. Spray, leave for a minute and wipe clean. Safe on most hard surfaces.',
      'يزيل الدهون عن أسطح المطبخ والمواقد والبلاط. رشّه واتركه دقيقة ثم امسحه. آمن على معظم الأسطح الصلبة.',
    ),
    how: Bilingual(
      'Spray from 20 cm, leave for one minute and wipe with a damp microfiber cloth. Try it on a small hidden spot first.',
      'رشّه من مسافة 20 سم واتركه دقيقة ثم امسحه بقطعة مايكروفايبر رطبة. جرّبه أولًا على جزء صغير غير ظاهر.',
    ),
    best: true,
    team: true,
  ),
  ShopSeedProduct(
    id: 'surface',
    category: 'solutions',
    art: 'surface',
    name: Bilingual('Multi-Surface Cleaner', 'منظف الأسطح المتعددة'),
    size: Bilingual('750 ml', '750 مل'),
    price: 16,
    stock: 35,
    rating: 4.7,
    reviews: 88,
    desc: Bilingual(
      'A gentle everyday cleaner for tables, counters, doors and appliances. Leaves no streaks, just a light fresh scent.',
      'منظف لطيف للاستخدام اليومي على الطاولات والأسطح والأبواب والأجهزة، لا يترك خطوطًا ويمنح رائحة منعشة خفيفة.',
    ),
    how: Bilingual(
      'Spray onto the surface or onto a cloth and wipe. No rinsing needed.',
      'رشّه على السطح أو على قطعة القماش ثم امسح، ولا يحتاج إلى شطف.',
    ),
  ),
  ShopSeedProduct(
    id: 'glass',
    category: 'solutions',
    art: 'glass',
    name: Bilingual('Glass Cleaner', 'منظف الزجاج'),
    size: Bilingual('750 ml', '750 مل'),
    price: 15,
    stock: 28,
    rating: 4.7,
    reviews: 64,
    desc: Bilingual(
      'Clear, streak-free windows, mirrors and glass tables. Dries fast without leaving a film.',
      'نوافذ ومرايا وطاولات زجاجية لامعة بلا خطوط، يجف بسرعة دون أن يترك أثرًا.',
    ),
    how: Bilingual(
      'Spray lightly and wipe in one direction with a dry microfiber cloth.',
      'رشّ كمية خفيفة وامسح باتجاه واحد بقطعة مايكروفايبر جافة.',
    ),
  ),
  ShopSeedProduct(
    id: 'disinfectant',
    category: 'solutions',
    art: 'disinfectant',
    name: Bilingual('Disinfectant Spray', 'بخاخ مطهّر'),
    size: Bilingual('400 ml', '400 مل'),
    price: 22,
    stock: 3,
    rating: 4.8,
    reviews: 97,
    desc: Bilingual(
      'For handles, switches and the other hard surfaces hands touch every day. Light citrus scent.',
      'للمقابض ومفاتيح الإضاءة وغيرها من الأسطح الصلبة التي تلمسها الأيدي كل يوم، برائحة حمضيات خفيفة.',
    ),
    how: Bilingual(
      'Spray until the surface is wet, leave for five minutes, then wipe or let it dry.',
      'رشّه حتى يبتل السطح واتركه خمس دقائق ثم امسحه أو اتركه يجف.',
    ),
  ),
  ShopSeedProduct(
    id: 'detergent',
    category: 'laundry',
    art: 'detergent',
    name: Bilingual('Laundry Detergent', 'منظف الغسيل السائل'),
    size: Bilingual('3 L', '3 لتر'),
    price: 45,
    stock: 22,
    rating: 4.8,
    reviews: 143,
    desc: Bilingual(
      'Concentrated liquid detergent for whites and colours, in hot or cold washes. About 60 washes.',
      'منظف سائل مركّز للملابس البيضاء والملوّنة في الغسيل الساخن أو البارد، يكفي نحو 60 غسلة.',
    ),
    how: Bilingual(
      'One cap for a normal load, a cap and a half for heavy soiling. Pour into the drawer or onto the clothes.',
      'غطاء واحد للحمولة العادية وغطاء ونصف للاتساخ الكثير، اسكبه في درج الغسالة أو على الملابس.',
    ),
    best: true,
  ),
  ShopSeedProduct(
    id: 'softener',
    category: 'laundry',
    art: 'softener',
    name: Bilingual('Fabric Softener', 'منعّم الأقمشة'),
    size: Bilingual('1.5 L', '1.5 لتر'),
    price: 24,
    stock: 30,
    rating: 4.6,
    reviews: 71,
    desc: Bilingual(
      'Soft towels and bedding with a clean cotton scent that lasts.',
      'مناشف ومفارش ناعمة برائحة قطن نظيفة تدوم طويلًا.',
    ),
    how: Bilingual(
      'Add half a cap to the softener drawer. Do not pour it straight onto clothes.',
      'أضف نصف غطاء في درج المنعّم، ولا تسكبه مباشرة على الملابس.',
    ),
  ),
  ShopSeedProduct(
    id: 'stain',
    category: 'laundry',
    art: 'stain',
    name: Bilingual('Stain Remover', 'مزيل البقع'),
    size: Bilingual('500 ml', '500 مل'),
    price: 19,
    stock: 18,
    rating: 4.6,
    reviews: 52,
    desc: Bilingual(
      'Lifts coffee, food and make-up stains before the wash. Safe on most colours.',
      'يزيل بقع القهوة والطعام ومستحضرات التجميل قبل الغسيل، وآمن على معظم الألوان.',
    ),
    how: Bilingual(
      'Spray on the stain, rub gently, leave for five minutes and wash as usual.',
      'رشّه على البقعة وافركها برفق واتركه خمس دقائق ثم اغسل كالمعتاد.',
    ),
  ),
  ShopSeedProduct(
    id: 'kitchen',
    category: 'kitchen',
    art: 'kitchen',
    name: Bilingual('Kitchen Degreaser', 'مزيل دهون المطبخ'),
    size: Bilingual('750 ml', '750 مل'),
    price: 20,
    stock: 26,
    rating: 4.7,
    reviews: 69,
    desc: Bilingual(
      'Made for cooker hoods, ovens and the wall behind the hob. Lemon fresh.',
      'مخصّص لشفاطات المطبخ والأفران والجدار خلف الموقد، برائحة الليمون.',
    ),
    how: Bilingual(
      'Spray on a cool surface, leave for two minutes, then wipe and rinse with a damp cloth.',
      'رشّه على سطح بارد واتركه دقيقتين ثم امسحه واشطفه بقطعة قماش رطبة.',
    ),
  ),
  ShopSeedProduct(
    id: 'dish',
    category: 'kitchen',
    art: 'dish',
    name: Bilingual('Dishwashing Liquid', 'سائل غسيل الصحون'),
    size: Bilingual('1 L', '1 لتر'),
    price: 12,
    stock: 50,
    rating: 4.7,
    reviews: 110,
    desc: Bilingual(
      'Rich foam that cuts grease and is kind to hands. Lemon scent.',
      'رغوة غنية تزيل الدهون ولطيفة على اليدين، برائحة الليمون.',
    ),
    how: Bilingual(
      'A few drops in warm water or on a sponge are enough for a full sink.',
      'بضع قطرات في ماء دافئ أو على الإسفنجة تكفي لحوض كامل.',
    ),
    best: true,
  ),
  ShopSeedProduct(
    id: 'sponge',
    category: 'kitchen',
    art: 'sponge',
    name: Bilingual('Scrub Sponges', 'إسفنج التنظيف'),
    size: Bilingual('Pack of 6', 'عبوة 6 قطع'),
    price: 10,
    stock: 60,
    rating: 4.5,
    reviews: 58,
    desc: Bilingual(
      'A soft side for dishes and a scrub side for pans. Rinse and squeeze dry after use.',
      'وجه ناعم للصحون ووجه خشن للقدور، اشطفها واعصرها بعد الاستخدام.',
    ),
    how: Bilingual(
      'Use the green side on stubborn spots only: it can scratch delicate surfaces.',
      'استخدم الوجه الأخضر على البقع الصعبة فقط، فقد يخدش الأسطح الحساسة.',
    ),
  ),
  ShopSeedProduct(
    id: 'cloths',
    category: 'tools',
    art: 'cloths',
    name: Bilingual('Microfiber Cloths', 'مناشف مايكروفايبر'),
    size: Bilingual('Pack of 5', 'عبوة 5 قطع'),
    price: 25,
    stock: 45,
    rating: 4.9,
    reviews: 131,
    desc: Bilingual(
      'The cloths our teams use: lint-free, absorbent and washable up to 300 times.',
      'المناشف التي تستخدمها فرقنا: لا تترك وبرًا، عالية الامتصاص، وقابلة للغسل حتى 300 مرة.',
    ),
    how: Bilingual(
      'Use them dry on glass and damp on surfaces. Wash at 60 °C without softener.',
      'استخدمها جافة على الزجاج ورطبة على الأسطح، واغسلها على 60 درجة دون منعّم.',
    ),
    best: true,
    team: true,
  ),
  ShopSeedProduct(
    id: 'brush',
    category: 'tools',
    art: 'brush',
    name: Bilingual('Scrub Brush', 'فرشاة التنظيف'),
    size: Bilingual('Wooden handle', 'مقبض خشبي'),
    price: 14,
    stock: 20,
    rating: 4.6,
    reviews: 41,
    desc: Bilingual(
      'A firm brush with a wooden handle for grout, tiles and outdoor areas.',
      'فرشاة متينة بمقبض خشبي للفواصل والبلاط والمساحات الخارجية.',
    ),
    how: Bilingual(
      'Dip in soapy water and scrub in small circles. Rinse and hang it up to dry.',
      'اغمسها في ماء وصابون وافرك بحركات دائرية صغيرة، ثم اشطفها وعلّقها لتجف.',
    ),
  ),
  ShopSeedProduct(
    id: 'diffuser',
    category: 'fragrance',
    art: 'diffuser',
    name: Bilingual('Reed Diffuser', 'معطّر بالأعواد'),
    size: Bilingual('200 ml', '200 مل'),
    price: 65,
    stock: 14,
    rating: 4.9,
    reviews: 84,
    desc: Bilingual(
      'Oud and amber for living rooms and entrances. Lasts about eight weeks.',
      'رائحة العود والعنبر لغرف المعيشة والمداخل، تدوم نحو ثمانية أسابيع.',
    ),
    how: Bilingual(
      'Put the reeds in the bottle and turn them over once a week for a stronger scent.',
      'ضع الأعواد في الزجاجة واقلبها مرة في الأسبوع لرائحة أقوى.',
    ),
    best: true,
    team: true,
  ),
  ShopSeedProduct(
    id: 'roomspray',
    category: 'fragrance',
    art: 'roomspray',
    name: Bilingual('Room Spray Oud & Amber', 'معطّر الغرف عود وعنبر'),
    size: Bilingual('300 ml', '300 مل'),
    price: 35,
    stock: 25,
    rating: 4.7,
    reviews: 63,
    desc: Bilingual(
      'A quick fresh scent for rooms, the majlis and wardrobes.',
      'رائحة منعشة سريعة للغرف والمجلس وخزائن الملابس.',
    ),
    how: Bilingual(
      'Spray two or three times into the air, away from fabrics and polished wood.',
      'رشّه مرتين أو ثلاثًا في الهواء بعيدًا عن الأقمشة والخشب المصقول.',
    ),
    best: true,
  ),
  ShopSeedProduct(
    id: 'candle',
    category: 'fragrance',
    art: 'candle',
    name: Bilingual('Scented Candle', 'شمعة معطّرة'),
    size: Bilingual('180 g', '180 غرام'),
    price: 48,
    stock: 0,
    rating: 4.8,
    reviews: 39,
    desc: Bilingual(
      'Soy wax with oud and vanilla, about 40 hours of burning.',
      'شمع الصويا برائحة العود والفانيليا، تشتعل نحو 40 ساعة.',
    ),
    how: Bilingual(
      'Burn it for two hours the first time so the top melts evenly. Never leave it burning alone.',
      'أشعلها ساعتين في المرة الأولى ليذوب سطحها بالتساوي، ولا تتركها مشتعلة دون مراقبة.',
    ),
  ),
  ShopSeedProduct(
    id: 'toilet',
    category: 'bathroom',
    art: 'toilet',
    name: Bilingual('Toilet Cleaner', 'منظف المرحاض'),
    size: Bilingual('750 ml', '750 مل'),
    price: 14,
    stock: 34,
    rating: 4.6,
    reviews: 77,
    desc: Bilingual(
      'A thick gel that clings under the rim and removes limescale.',
      'جل كثيف يلتصق تحت الحافة ويزيل الترسبات الكلسية.',
    ),
    how: Bilingual(
      'Squeeze under the rim, leave for ten minutes, brush and flush.',
      'اضغط العبوة تحت الحافة واتركه عشر دقائق، ثم نظّف بالفرشاة واسحب الماء.',
    ),
  ),
  ShopSeedProduct(
    id: 'bathroom',
    category: 'bathroom',
    art: 'bathroom',
    name: Bilingual('Bathroom Cleaner', 'منظف الحمّام'),
    size: Bilingual('750 ml', '750 مل'),
    price: 17,
    stock: 30,
    rating: 4.7,
    reviews: 66,
    desc: Bilingual(
      'Removes soap marks and water spots from tiles, taps and glass screens.',
      'يزيل آثار الصابون وبقع الماء عن البلاط والصنابير والحواجز الزجاجية.',
    ),
    how: Bilingual(
      'Spray, leave for a minute, wipe and rinse. Keep it away from natural stone.',
      'رشّه واتركه دقيقة ثم امسحه واشطفه، وأبعده عن الحجر الطبيعي.',
    ),
  ),
  ShopSeedProduct(
    id: 'wipes',
    category: 'bathroom',
    art: 'wipes',
    name: Bilingual('Disinfectant Wipes', 'مناديل مطهّرة'),
    size: Bilingual('Pack of 80', 'عبوة 80 منديلًا'),
    price: 16,
    stock: 40,
    rating: 4.7,
    reviews: 92,
    desc: Bilingual(
      'Large wipes for quick clean-ups in the bathroom, the kitchen and the car.',
      'مناديل كبيرة للتنظيف السريع في الحمّام والمطبخ والسيارة.',
    ),
    how: Bilingual(
      'Wipe the surface and let it dry. Close the lid so the wipes stay moist.',
      'امسح السطح واتركه يجف، وأغلق الغطاء لتبقى المناديل رطبة.',
    ),
  ),
];

/// Extra words people type that the names don't contain.
const shopProductAlso = <String, String>{
  'degreaser': 'grease oil spray kitchen cleaner دهون بخاخ منظف',
  'surface': 'all purpose table counter surfaces cleaner اسطح طاولات منظف',
  'glass': 'window windows mirror mirrors نوافذ نافذه مرايا مرايه زجاج',
  'disinfectant':
      'germs sanitiser sanitizer antibacterial جراثيم معقم تعقيم مطهر',
  'detergent': 'washing powder laundry soap clothes غسيل ملابس صابون مسحوق',
  'softener': 'fabric conditioner softner منعم ملابس',
  'stain': 'spots stains بقع',
  'kitchen': 'oven hood cooker grease فرن شفاط مطبخ دهون',
  'dish': 'dishes plates washing up liquid صحون اواني جلي',
  'sponge': 'sponges scrubber scourer اسفنج ليفه',
  'cloths': 'microfibre microfiber towel towels duster rag مناشف قماش فوطه',
  'brush': 'scrubbing brush فرشاه',
  'diffuser': 'scent fragrance perfume oud reeds عطر معطر عود',
  'roomspray': 'air freshener scent perfume oud amber معطر جو عود عنبر',
  'candle': 'candles scented شمعه شموع',
  'toilet': 'wc loo limescale مرحاض حمام',
  'bathroom': 'shower tiles bath حمام دش بلاط',
  'wipes': 'tissues wet wipes مناديل مبلله',
};

/// Extra words people type that the names don't contain.
const shopCategoryAlso = <String, String>{
  'solutions': 'cleaners sprays cleaning منظفات بخاخات تنظيف',
  'laundry': 'washing clothes laundry غسيل ملابس',
  'kitchen': 'dishes kitchen مطبخ صحون',
  'tools': 'cloths brushes sponges tools ادوات مناشف فرش',
  'fragrance': 'scent perfume oud fragrance معطرات عطور عود',
  'bathroom': 'toilet bath bathroom حمام مرحاض',
};

/// Delivery windows, minutes after midnight in Qatar. Fridays from 2 PM.
const shopWindows = <({String id, int from, int to})>[
  (id: 'w10', from: 10 * 60, to: 14 * 60),
  (id: 'w14', from: 14 * 60, to: 18 * 60),
  (id: 'w18', from: 18 * 60, to: 21 * 60),
];

/// `AREAS`: the places Cleany delivers to, for an address's line.
const shopAreas = <String, Bilingual>{
  'lusail': Bilingual('Lusail', 'لوسيل'),
  'pearl': Bilingual('The Pearl', 'اللؤلؤة'),
  'westbay': Bilingual('West Bay', 'الخليج الغربي'),
  'waab': Bilingual('Al Waab', 'الوعب'),
  'sadd': Bilingual('Al Sadd', 'السد'),
  'msheireb': Bilingual('Msheireb', 'مشيرب'),
  'wakrah': Bilingual('Al Wakrah', 'الوكرة'),
  'rayyan': Bilingual('Al Rayyan', 'الريان'),
  'gharrafa': Bilingual('Al Gharrafa', 'الغرافة'),
  'educity': Bilingual('Education City', 'المدينة التعليمية'),
  'oldairport': Bilingual('Old Airport', 'المطار القديم'),
  'khor': Bilingual('Al Khor', 'الخور'),
};

/// `shopProduct(id).cat`: the category whose tint a line's art takes.
String? productCategoryOf(String id) {
  for (final p in shopProducts) {
    if (p.id == id) return p.category;
  }
  return null;
}
