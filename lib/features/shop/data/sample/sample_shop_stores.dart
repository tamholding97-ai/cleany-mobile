// The demo shops for `SAMPLE_DATA=true`, as in the Shop design document
// (22 Nov): Lulu, Carrefour, Al Meera, Monoprix, CleanPro Supplies, Family
// Food Centre (closed) and Cleany's own shop, each with the eight
// categories and its own prices and offers. Against the API every value
// here comes from `GET /shop/stores` and `GET /shop?store=` instead.
import '../../../../core/utils/i18n.dart' show Bilingual;
import '../../domain/entities/shop_entities.dart';
import 'sample_shop_catalog.dart';

/// One demo branch: its card (`GET /shop/stores`) and its catalogue.
class SampleStoreSeed {
  const SampleStoreSeed({
    required this.id,
    required this.brand,
    required this.name,
    required this.tags,
    required this.rating,
    required this.ratingCount,
    required this.eta,
    required this.fee,
    required this.minOrder,
    required this.categories,
    required this.products,
    this.branch,
    this.distanceKm,
    this.tagline,
    this.feeBefore,
    this.freeOver,
    this.offer,
    this.featured = false,
    this.closedUntilHour,
    this.areas,
    this.also = const {},
  });

  final String id, brand;
  final Bilingual name;
  final Bilingual? branch, tagline;
  final num? distanceKm;
  final List<Bilingual> tags;
  final double rating;
  final int ratingCount;
  final (int, int) eta;

  /// Today's fee; [feeBefore] the usual one when it's waived.
  final num fee;
  final num? feeBefore, freeOver;
  final num minOrder;
  final ProductOffer? offer;
  final bool featured;
  final List<ShopCategory> categories;
  final List<ShopSeedProduct> products;

  /// Closed until this hour (Qatar time) tomorrow.
  final int? closedUntilHour;

  /// The areas this branch delivers to instead of its brand's main one;
  /// null: the brand's main branch.
  final Set<String>? areas;

  /// Extra search words per product.
  final Map<String, String> also;
}

const _cleanyId = 'cleany';

/// The product's branch: its id's prefix (`lulu-fairy` → `lulu`); Cleany's
/// own products have none.
String sampleStoreOf(String productId) {
  final i = productId.indexOf('-');
  if (i <= 0) return _cleanyId;
  final prefix = productId.substring(0, i);
  return sampleStores.any((s) => s.id == prefix) ? prefix : _cleanyId;
}

SampleStoreSeed sampleStore(String id) =>
    sampleStores.firstWhere((s) => s.id == id, orElse: () => sampleStores[0]);

/// The fee sheet's words (screen 5).
const sampleFeeInfo = FeeInfo(
  title: Bilingual(
    "We're changing how our fees work",
    'نغيّر طريقة احتساب الرسوم',
  ),
  heading: Bilingual('Delivery fee', 'رسوم التوصيل'),
  text: Bilingual(
    'This fee is based on your location and how far you are from the store.',
    'تعتمد هذه الرسوم على موقعك وبُعدك عن المتجر.',
  ),
  url: 'https://cleany.qa/fees',
);

// ------------------------------------------------------------ categories
ShopCategory _cat(String key, String en, String ar, int t1, int t2) =>
    ShopCategory(
      key: key,
      name: Bilingual(en, ar),
      desc: const Bilingual('', ''),
      tint1: t1,
      tint2: t2,
    );

final _categories = <ShopCategory>[
  _cat('laundry', 'Laundry', 'الغسيل', 0xFFE4EEF2, 0xFFCDDFE7),
  _cat('dish', 'Dish-washing', 'غسيل الصحون', 0xFFE6F0E6, 0xFFCFE3D0),
  _cat('floor', 'Floor & surface', 'الأرضيات والأسطح', 0xFFE8EAF4, 0xFFD3D8EC),
  _cat(
    'bathroom',
    'Bathroom & toilet',
    'الحمّام والمرحاض',
    0xFFF2EDE0,
    0xFFE7DCC2,
  ),
  _cat('kitchen', 'Kitchen cleaners', 'منظفات المطبخ', 0xFFF4E6EA, 0xFFEBD1D8),
  _cat('paper', 'Tissues & paper', 'المناديل والورق', 0xFFEDEEF0, 0xFFDDDFE3),
  _cat('fresh', 'Air fresheners', 'معطرات الجو', 0xFFEDE8F5, 0xFFDCD3EE),
  _cat('tools', 'Mops & tools', 'المماسح والأدوات', 0xFFE3EFEC, 0xFFCDE2DC),
];

// ------------------------------------------------------------ products
class _P {
  const _P(
    this.key,
    this.cat,
    this.art,
    this.en,
    this.ar,
    this.size,
    this.sizeAr,
    this.price, {
    this.offer,
    this.best = false,
  });

  final String key, cat, art, en, ar, size, sizeAr;
  final num price;
  final ProductOffer? offer;
  final bool best;
}

ProductOffer _pct(int n) =>
    ProductOffer(type: 'pct', value: n, label: Bilingual('$n% OFF', 'خصم $n%'));
const _bogo = ProductOffer(
  type: 'bogo',
  label: Bilingual('Buy 1 Get 1', 'اشترِ 1 واحصل على 1'),
);

final _base = <_P>[
  // Laundry (screen 3).
  _P(
    'ariel-powder',
    'laundry',
    'detergent',
    'Ariel Washing Powder Original',
    'مسحوق غسيل أريال الأصلي',
    '5 kg',
    '5 كغ',
    42,
    offer: _pct(15),
  ),
  const _P(
    'persil-liquid',
    'laundry',
    'detergent',
    'Persil Liquid Detergent',
    'منظف بيرسيل السائل',
    '3 L',
    '3 لتر',
    36.5,
  ),
  const _P(
    'comfort',
    'laundry',
    'softener',
    'Comfort Fabric Softener',
    'منعّم الأقمشة كومفورت',
    '2 L',
    '2 لتر',
    18.25,
    best: true,
  ),
  const _P(
    'vanish',
    'laundry',
    'stain',
    'Vanish Stain Remover',
    'مزيل البقع فانيش',
    '1 L',
    '1 لتر',
    21,
  ),
  const _P(
    'tide-powder',
    'laundry',
    'detergent',
    'Tide Automatic Powder',
    'مسحوق تايد الأوتوماتيكي',
    '3 kg',
    '3 كغ',
    29.75,
  ),
  const _P(
    'downy',
    'laundry',
    'softener',
    'Downy Concentrate Softener',
    'منعّم داوني المركّز',
    '1.5 L',
    '1.5 لتر',
    17.5,
    offer: _bogo,
  ),
  const _P(
    'dettol-laundry',
    'laundry',
    'disinfectant',
    'Dettol Laundry Sanitiser',
    'معقّم الغسيل ديتول',
    '1.5 L',
    '1.5 لتر',
    24,
  ),
  const _P(
    'omo-liquid',
    'laundry',
    'detergent',
    'Omo Liquid Detergent',
    'منظف أومو السائل',
    '2.5 L',
    '2.5 لتر',
    27.25,
  ),
  const _P(
    'ariel-liquid',
    'laundry',
    'detergent',
    'Ariel Liquid Detergent',
    'منظف أريال السائل',
    '2 L',
    '2 لتر',
    31,
  ),
  const _P(
    'persil-powder',
    'laundry',
    'detergent',
    'Persil Powder',
    'مسحوق بيرسيل',
    '1 kg',
    '1 كغ',
    19.5,
  ),
  const _P(
    'omo-powder',
    'laundry',
    'detergent',
    'Omo Washing Powder',
    'مسحوق غسيل أومو',
    '2.5 kg',
    '2.5 كغ',
    22,
  ),
  const _P(
    'tide-liquid',
    'laundry',
    'detergent',
    'Tide Liquid Original',
    'تايد السائل الأصلي',
    '1.8 L',
    '1.8 لتر',
    24.5,
  ),
  const _P(
    'ariel-pods',
    'laundry',
    'detergent',
    'Ariel Pods',
    'كبسولات أريال',
    '30 pcs',
    '30 حبة',
    45,
  ),
  // Dish-washing.
  const _P(
    'fairy',
    'dish',
    'dish',
    'Fairy Dish Liquid Lemon',
    'سائل الصحون فيري بالليمون',
    '1.5 L',
    '1.5 لتر',
    14.75,
    best: true,
  ),
  const _P(
    'finish',
    'dish',
    'dish',
    'Finish Dishwasher Tablets',
    'أقراص فينيش لغسالة الصحون',
    '40 pcs',
    '40 قرصًا',
    39,
  ),
  const _P(
    'pril',
    'dish',
    'dish',
    'Pril Dish Liquid Apple',
    'سائل الصحون بريل بالتفاح',
    '1 L',
    '1 لتر',
    9.5,
  ),
  // Floor & surface.
  const _P(
    'dettol',
    'floor',
    'disinfectant',
    'Dettol Antiseptic Liquid',
    'سائل ديتول المطهّر',
    '1 L',
    '1 لتر',
    28.5,
    best: true,
  ),
  const _P(
    'flash',
    'floor',
    'surface',
    'Flash All-Purpose Cleaner',
    'منظف فلاش متعدد الاستخدامات',
    '1 L',
    '1 لتر',
    12.25,
  ),
  const _P(
    'dettol-floor',
    'floor',
    'surface',
    'Dettol Floor Cleaner Pine',
    'منظف الأرضيات ديتول بالصنوبر',
    '1.8 L',
    '1.8 لتر',
    16,
  ),
  // Bathroom & toilet.
  _P(
    'harpic',
    'bathroom',
    'toilet',
    'Harpic Toilet Cleaner',
    'منظف المرحاض هاربيك',
    '750 ml',
    '750 مل',
    11.5,
    offer: _pct(10),
  ),
  const _P(
    'domestos',
    'bathroom',
    'toilet',
    'Domestos Thick Bleach',
    'مبيّض دومستوس الكثيف',
    '750 ml',
    '750 مل',
    10.75,
  ),
  const _P(
    'cif-bath',
    'bathroom',
    'bathroom',
    'Cif Bathroom Spray',
    'بخاخ الحمّام سِف',
    '500 ml',
    '500 مل',
    13.25,
  ),
  // Kitchen cleaners.
  const _P(
    'cif-cream',
    'kitchen',
    'kitchen',
    'Cif Cream Lemon',
    'كريم سِف بالليمون',
    '500 ml',
    '500 مل',
    9.75,
  ),
  const _P(
    'mr-muscle',
    'kitchen',
    'degreaser',
    'Mr Muscle Kitchen Cleaner',
    'منظف المطبخ مستر ماسل',
    '500 ml',
    '500 مل',
    14.5,
  ),
  const _P(
    'oven',
    'kitchen',
    'kitchen',
    'Easy-Off Oven Cleaner',
    'منظف الفرن إيزي أوف',
    '400 ml',
    '400 مل',
    22,
  ),
  // Tissues & paper.
  const _P(
    'kleenex',
    'paper',
    'wipes',
    'Kleenex Facial Tissues',
    'مناديل كلينكس',
    '3 × 150',
    '3 × 150',
    15,
    offer: _bogo,
  ),
  const _P(
    'fine-towels',
    'paper',
    'wipes',
    'Fine Kitchen Towels',
    'مناشف المطبخ فاين',
    '4 rolls',
    '4 لفات',
    12.5,
  ),
  const _P(
    'wet-wipes',
    'paper',
    'wipes',
    'Dettol Wet Wipes',
    'مناديل ديتول المبللة',
    '80 pcs',
    '80 منديلًا',
    13,
  ),
  // Air fresheners.
  const _P(
    'glade',
    'fresh',
    'roomspray',
    'Glade Air Freshener Lavender',
    'معطر الجو جليد باللافندر',
    '300 ml',
    '300 مل',
    9.25,
  ),
  const _P(
    'airwick',
    'fresh',
    'diffuser',
    'Air Wick Reed Diffuser',
    'فواحة أعواد إير ويك',
    '30 ml',
    '30 مل',
    24,
  ),
  const _P(
    'oud',
    'fresh',
    'roomspray',
    'Oud Room Spray',
    'بخاخ الغرف بالعود',
    '250 ml',
    '250 مل',
    35,
  ),
  // Mops & tools.
  const _P(
    'spin-mop',
    'tools',
    'brush',
    'Vileda Spin Mop Set',
    'طقم ممسحة فيليدا الدوّارة',
    '1 set',
    'طقم واحد',
    119,
  ),
  const _P(
    'sponges',
    'tools',
    'sponge',
    'Scotch-Brite Sponges',
    'إسفنج سكوتش برايت',
    '6 pcs',
    '6 قطع',
    11,
  ),
  const _P(
    'cloths',
    'tools',
    'cloths',
    'Microfibre Cloths',
    'قطع مايكروفايبر',
    '6 pcs',
    '6 قطع',
    18,
  ),
];

const _how = Bilingual(
  'Follow the directions on the pack.',
  'اتبع الإرشادات المكتوبة على العبوة.',
);

/// A branch's products: [keys] of the base list (all when null), prices
/// times [factor], [offers] replacing the base ones, [stock] per key.
List<ShopSeedProduct> _products(
  String store, {
  Set<String>? keys,
  num factor = 1,
  Map<String, ProductOffer?> offers = const {},
  Map<String, int> stock = const {},
}) => [
  for (final p in _base)
    if (keys == null || keys.contains(p.key))
      ShopSeedProduct(
        id: '$store-${p.key}',
        category: p.cat,
        art: p.art,
        name: Bilingual(p.en, p.ar),
        size: Bilingual(p.size, p.sizeAr),
        price: ((p.price * factor) * 4).round() / 4,
        stock: stock[p.key] ?? 40,
        rating: 0,
        reviews: 0,
        desc: Bilingual(p.en, p.ar),
        how: _how,
        best: p.best,
        offer: offers.containsKey(p.key) ? offers[p.key] : p.offer,
      ),
];

const _laundryWords = {
  'detergent': 'detergent washing powder laundry منظف مسحوق غسيل',
};

Map<String, String> _also(String store) => {
  for (final p in _base)
    '$store-${p.key}': [
      if (p.art == 'detergent') _laundryWords['detergent']!,
      if (p.cat == 'dish') 'dishes plates صحون',
    ].join(' '),
};

Bilingual _b(String en, String ar) => Bilingual(en, ar);

final sampleStores = <SampleStoreSeed>[
  SampleStoreSeed(
    id: 'lulu',
    brand: 'lulu',
    name: _b('Lulu Hypermarket', 'لولو هايبرماركت'),
    branch: _b('Al Gharrafa', 'الغرافة'),
    distanceKm: 3.2,
    tags: [_b('Groceries', 'بقالة'), _b('Cleaning', 'تنظيف')],
    rating: 4.6,
    ratingCount: 3870,
    eta: (25, 35),
    fee: 0,
    feeBefore: 9,
    minOrder: 30,
    offer: _pct(20),
    featured: true,
    categories: _categories,
    products: _products('lulu', stock: {'vanish': 4}),
    also: _also('lulu'),
  ),
  SampleStoreSeed(
    id: 'lulul',
    brand: 'lulu',
    name: _b('Lulu Hypermarket', 'لولو هايبرماركت'),
    branch: _b('Lusail', 'لوسيل'),
    distanceKm: 1.9,
    tags: [_b('Groceries', 'بقالة'), _b('Cleaning', 'تنظيف')],
    rating: 4.6,
    ratingCount: 1420,
    eta: (20, 30),
    fee: 0,
    feeBefore: 9,
    minOrder: 30,
    offer: _pct(20),
    featured: true,
    areas: const {'lusail', 'khor', 'wakrah'},
    categories: _categories,
    products: _products('lulul', factor: 1.02),
    also: _also('lulul'),
  ),
  SampleStoreSeed(
    id: 'carrefour',
    brand: 'carrefour',
    name: _b('Carrefour', 'كارفور'),
    branch: _b('City Center', 'سيتي سنتر'),
    distanceKm: 2.1,
    tags: [_b('Groceries', 'بقالة'), _b('Offers', 'عروض')],
    rating: 4.5,
    ratingCount: 2960,
    eta: (20, 30),
    fee: 5,
    freeOver: 100,
    minOrder: 25,
    offer: _bogo,
    featured: true,
    categories: _categories,
    products: _products(
      'carrefour',
      keys: {
        'tide-powder',
        'ariel-liquid',
        'persil-powder',
        'comfort',
        'downy',
        'fairy',
        'finish',
        'flash',
        'dettol',
        'harpic',
        'domestos',
        'cif-cream',
        'mr-muscle',
        'kleenex',
        'fine-towels',
        'glade',
        'sponges',
        'cloths',
      },
      offers: {'ariel-liquid': _bogo, 'downy': null},
    ),
    also: _also('carrefour'),
  ),
  SampleStoreSeed(
    id: 'almeera',
    brand: 'almeera',
    name: _b('Al Meera', 'الميرة'),
    branch: _b('Al Sadd', 'السد'),
    distanceKm: 0.8,
    tags: [_b('Groceries', 'بقالة'), _b('Local', 'محلي')],
    rating: 4.4,
    ratingCount: 2015,
    eta: (15, 25),
    fee: 0,
    feeBefore: 7,
    minOrder: 20,
    featured: true,
    categories: _categories,
    products: _products(
      'almeera',
      keys: {
        'omo-powder',
        'tide-liquid',
        'ariel-pods',
        'persil-liquid',
        'vanish',
        'fairy',
        'pril',
        'dettol-floor',
        'flash',
        'domestos',
        'cif-bath',
        'cif-cream',
        'wet-wipes',
        'fine-towels',
        'oud',
        'airwick',
        'sponges',
      },
      offers: {'oud': _pct(15)},
      stock: {'ariel-pods': 3, 'airwick': 0},
    ),
    also: _also('almeera'),
  ),
  SampleStoreSeed(
    id: 'monoprix',
    brand: 'monoprix',
    name: _b('Monoprix', 'مونوبري'),
    branch: _b('The Pearl', 'اللؤلؤة'),
    distanceKm: 6.4,
    tags: [_b('Premium', 'مميّز'), _b('Groceries', 'بقالة')],
    rating: 4.7,
    ratingCount: 860,
    eta: (35, 45),
    fee: 9,
    freeOver: 150,
    minOrder: 40,
    categories: _categories,
    products: _products(
      'monoprix',
      factor: 1.12,
      keys: {
        'persil-liquid',
        'ariel-pods',
        'comfort',
        'finish',
        'fairy',
        'dettol',
        'cif-bath',
        'oven',
        'kleenex',
        'airwick',
        'oud',
        'cloths',
        'spin-mop',
      },
      stock: {'finish': 0},
    ),
    also: _also('monoprix'),
  ),
  SampleStoreSeed(
    id: 'cleanpro',
    brand: 'cleanpro',
    name: _b('CleanPro Supplies', 'كلين برو للمستلزمات'),
    branch: _b('Industrial Area', 'المنطقة الصناعية'),
    distanceKm: 4.9,
    tags: [_b('Professional', 'للمحترفين'), _b('Cleaning', 'تنظيف')],
    rating: 4.8,
    ratingCount: 412,
    eta: (30, 40),
    fee: 7,
    freeOver: 120,
    minOrder: 50,
    offer: _pct(10),
    categories: _categories,
    products: _products(
      'cleanpro',
      factor: 0.95,
      keys: {
        'dettol',
        'flash',
        'dettol-floor',
        'harpic',
        'domestos',
        'mr-muscle',
        'oven',
        'spin-mop',
        'sponges',
        'cloths',
        'tide-powder',
        'fairy',
      },
      offers: {'spin-mop': _pct(10)},
    ),
    also: _also('cleanpro'),
  ),
  SampleStoreSeed(
    id: _cleanyId,
    brand: _cleanyId,
    name: _b('Cleany Shop', 'متجر كليني'),
    tagline: _b(
      'What our teams use, delivered to your door',
      'ما تستخدمه فرقنا، يصلك إلى باب بيتك',
    ),
    tags: [_b('Cleaning', 'تنظيف'), _b('Pro picks', 'اختيار المحترفين')],
    rating: 4.9,
    ratingCount: 1240,
    eta: (25, 35),
    fee: ShopRules.fee,
    freeOver: ShopRules.freeOver,
    // The original shop keeps its rules: no minimum.
    minOrder: 0,
    categories: shopCategories,
    products: shopProducts,
    also: shopProductAlso,
  ),
  SampleStoreSeed(
    id: 'familyfood',
    brand: 'familyfood',
    name: _b('Family Food Centre', 'فاميلي فود سنتر'),
    branch: _b('Old Airport', 'المطار القديم'),
    distanceKm: 2.7,
    tags: [_b('Groceries', 'بقالة')],
    rating: 4.3,
    ratingCount: 1120,
    eta: (25, 40),
    fee: 6,
    minOrder: 30,
    closedUntilHour: 7,
    categories: _categories,
    products: _products(
      'familyfood',
      factor: 0.97,
      keys: {
        'omo-powder',
        'tide-powder',
        'fairy',
        'pril',
        'flash',
        'harpic',
        'kleenex',
        'glade',
        'sponges',
      },
    ),
    also: _also('familyfood'),
  ),
];

/// The branches for an address in [area] (null: none set): per brand,
/// the branch whose [SampleStoreSeed.areas] has it, else the main one.
List<SampleStoreSeed> sampleStoresFor(String? area) {
  final out = <SampleStoreSeed>[];
  final brands = <String>{};
  for (final s in sampleStores) {
    if (!brands.add(s.brand)) continue;
    final local = sampleStores.where(
      (x) => x.brand == s.brand && (x.areas?.contains(area) ?? false),
    );
    out.add(local.isNotEmpty ? local.first : s);
  }
  return out;
}

/// Where the demo branches are (for the live map).
const sampleStoreLocations = <String, (double, double)>{
  'lulu': (25.3291, 51.4593),
  'lulul': (25.4192, 51.4905),
  'carrefour': (25.3262, 51.5311),
  'almeera': (25.2863, 51.4992),
  'monoprix': (25.3708, 51.5512),
  'cleanpro': (25.2004, 51.4403),
  'cleany': (25.2901, 51.5302),
  'familyfood': (25.2582, 51.5601),
};

/// A point in each delivery area (the demo addresses have no pin).
const sampleAreaPoints = <String, (double, double)>{
  'sadd': (25.2836, 51.5064),
  'pearl': (25.3721, 51.5503),
  'lusail': (25.4205, 51.4887),
  'westbay': (25.3203, 51.5302),
  'waab': (25.2610, 51.4790),
  'msheireb': (25.2866, 51.5268),
  'wakrah': (25.1712, 51.6033),
  'rayyan': (25.2920, 51.4240),
  'gharrafa': (25.3402, 51.4410),
  'educity': (25.3150, 51.4390),
  'oldairport': (25.2560, 51.5560),
  'khor': (25.6830, 51.4970),
};
