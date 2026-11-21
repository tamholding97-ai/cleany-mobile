// The demo shops for `SAMPLE_DATA=true`: Cleany (the original catalogue),
// Lulu and Al Meera, each with its own categories, products, fees and
// hours. Against the API every value here comes from `GET /shop/stores`
// and `GET /shop?store=` instead.
import '../../../../core/utils/i18n.dart' show Bilingual;
import '../../domain/entities/shop_entities.dart';
import 'sample_shop_catalog.dart';

/// One demo shop: its card (`GET /shop/stores`) and its catalogue.
class SampleStoreSeed {
  const SampleStoreSeed({
    required this.id,
    required this.name,
    required this.tagline,
    required this.tags,
    required this.rating,
    required this.ratingCount,
    required this.eta,
    required this.fee,
    required this.freeOver,
    required this.minOrder,
    required this.categories,
    required this.products,
    this.promo,
    this.closedUntilHour,
    this.also = const {},
  });

  final String id;
  final Bilingual name, tagline;
  final Bilingual? promo;
  final List<Bilingual> tags;
  final double rating;
  final int ratingCount;
  final (int, int) eta;
  final num fee, freeOver, minOrder;
  final List<ShopCategory> categories;
  final List<ShopSeedProduct> products;

  /// Closed now, opening at this hour (Qatar time) next.
  final int? closedUntilHour;

  /// Extra search words per product.
  final Map<String, String> also;
}

const _cleanyId = 'cleany';

/// The product's shop: its id's prefix (`lulu-dish` → `lulu`), Cleany's
/// own products have none.
String sampleStoreOf(String productId) {
  final i = productId.indexOf('-');
  if (i <= 0) return _cleanyId;
  final prefix = productId.substring(0, i);
  return sampleStores.any((s) => s.id == prefix) ? prefix : _cleanyId;
}

SampleStoreSeed sampleStore(String id) =>
    sampleStores.firstWhere((s) => s.id == id, orElse: () => sampleStores[0]);

/// Cleany's offers: the price before the discount.
const _cleanyWas = <String, num>{'diffuser': 85, 'cloths': 30, 'candle': 55};

List<ShopSeedProduct> _cleanyProducts() => [
  for (final p in shopProducts)
    _cleanyWas[p.id] == null
        ? p
        : ShopSeedProduct(
            id: p.id,
            category: p.category,
            art: p.art,
            name: p.name,
            size: p.size,
            price: p.price,
            stock: p.stock,
            rating: p.rating,
            reviews: p.reviews,
            desc: p.desc,
            how: p.how,
            best: p.best,
            team: p.team,
            wasPrice: _cleanyWas[p.id],
          ),
];

final sampleStores = <SampleStoreSeed>[
  SampleStoreSeed(
    id: _cleanyId,
    name: const Bilingual('Cleany Shop', 'متجر كليني'),
    tagline: const Bilingual(
      'What our teams use, delivered to your door',
      'ما تستخدمه فرقنا، يصلك إلى باب بيتك',
    ),
    tags: const [
      Bilingual('Cleaning', 'تنظيف'),
      Bilingual('Fragrance', 'معطرات'),
      Bilingual('Pro picks', 'اختيار المحترفين'),
    ],
    rating: 4.9,
    ratingCount: 1240,
    eta: (25, 35),
    fee: ShopRules.fee,
    freeOver: ShopRules.freeOver,
    // The original shop keeps its rules: no minimum.
    minOrder: 0,
    promo: const Bilingual('Free with your visit', 'مجانًا مع زيارتك'),
    categories: shopCategories,
    products: _cleanyProducts(),
    also: shopProductAlso,
  ),
  const SampleStoreSeed(
    id: 'lulu',
    name: Bilingual('Lulu Hypermarket', 'لولو هايبرماركت'),
    tagline: Bilingual(
      'Household essentials at everyday prices',
      'مستلزمات البيت بأسعار كل يوم',
    ),
    tags: [
      Bilingual('Groceries', 'بقالة'),
      Bilingual('Cleaning', 'تنظيف'),
      Bilingual('Offers', 'عروض'),
    ],
    rating: 4.6,
    ratingCount: 3870,
    eta: (35, 50),
    fee: 12,
    freeOver: 100,
    minOrder: 40,
    promo: Bilingual('Up to 25% off', 'خصم حتى 25%'),
    categories: [
      ShopCategory(
        key: 'lulu.household',
        name: Bilingual('Household', 'المنزل'),
        desc: Bilingual('Cleaners and sprays.', 'منظفات وبخاخات.'),
        tint1: 0xFFE4EEF0,
        tint2: 0xFFCDE0E4,
      ),
      ShopCategory(
        key: 'lulu.laundry',
        name: Bilingual('Laundry', 'الغسيل'),
        desc: Bilingual('Powders, gels and softeners.', 'مساحيق وجل ومنعّمات.'),
        tint1: 0xFFECE8F6,
        tint2: 0xFFDAD3F0,
      ),
      ShopCategory(
        key: 'lulu.kitchen',
        name: Bilingual('Kitchen & paper', 'المطبخ والمناديل'),
        desc: Bilingual(
          'Dish care, sponges, wipes.',
          'غسيل الصحون والإسفنج والمناديل.',
        ),
        tint1: 0xFFF5EBDD,
        tint2: 0xFFEBD8BE,
      ),
    ],
    products: [
      ShopSeedProduct(
        id: 'lulu-surface',
        category: 'lulu.household',
        art: 'surface',
        name: Bilingual('Lemon Multi-Surface Spray', 'بخاخ الأسطح بالليمون'),
        size: Bilingual('1 L', '1 لتر'),
        price: 9.5,
        wasPrice: 12.5,
        stock: 60,
        rating: 4.5,
        reviews: 412,
        desc: Bilingual(
          'An everyday lemon spray for tables, counters and appliances.',
          'بخاخ يومي برائحة الليمون للطاولات والأسطح والأجهزة.',
        ),
        how: Bilingual(
          'Spray and wipe with a dry cloth.',
          'رشّه وامسحه بقطعة قماش جافة.',
        ),
        best: true,
      ),
      ShopSeedProduct(
        id: 'lulu-glass',
        category: 'lulu.household',
        art: 'glass',
        name: Bilingual('Streak-Free Glass Cleaner', 'منظف الزجاج بدون خطوط'),
        size: Bilingual('750 ml', '750 مل'),
        price: 8,
        stock: 45,
        rating: 4.4,
        reviews: 198,
        desc: Bilingual(
          'For windows, mirrors and glass tables.',
          'للنوافذ والمرايا والطاولات الزجاجية.',
        ),
        how: Bilingual(
          'Spray from 20 cm, wipe in circles.',
          'رشّه من مسافة 20 سم وامسحه بحركة دائرية.',
        ),
      ),
      ShopSeedProduct(
        id: 'lulu-disinfectant',
        category: 'lulu.household',
        art: 'disinfectant',
        name: Bilingual('Antibacterial Disinfectant', 'مطهر مضاد للبكتيريا'),
        size: Bilingual('2 L', '2 لتر'),
        price: 21,
        stock: 4,
        rating: 4.7,
        reviews: 633,
        desc: Bilingual(
          'Kills 99.9% of germs on floors and hard surfaces.',
          'يقضي على 99.9% من الجراثيم على الأرضيات والأسطح الصلبة.',
        ),
        how: Bilingual(
          'Dilute one cap in 5 L of water for floors.',
          'خفّف غطاءً واحدًا في 5 لترات ماء للأرضيات.',
        ),
      ),
      ShopSeedProduct(
        id: 'lulu-detergent',
        category: 'lulu.laundry',
        art: 'detergent',
        name: Bilingual(
          'Automatic Washing Powder',
          'مسحوق الغسيل الأوتوماتيكي',
        ),
        size: Bilingual('3 kg', '3 كغ'),
        price: 32,
        wasPrice: 39,
        stock: 30,
        rating: 4.6,
        reviews: 921,
        desc: Bilingual(
          'Deep clean for whites and colours, front and top loaders.',
          'تنظيف عميق للملابس البيضاء والملوّنة، لكل الغسالات.',
        ),
        how: Bilingual(
          'One scoop for a normal load.',
          'مكيال واحد لحمولة عادية.',
        ),
        best: true,
      ),
      ShopSeedProduct(
        id: 'lulu-softener',
        category: 'lulu.laundry',
        art: 'softener',
        name: Bilingual('Spring Fabric Softener', 'منعّم الأقمشة بعطر الربيع'),
        size: Bilingual('3 L', '3 لتر'),
        price: 18,
        stock: 25,
        rating: 4.5,
        reviews: 305,
        desc: Bilingual(
          'Soft, fresh laundry that lasts for days.',
          'غسيل ناعم ومنعش يدوم لأيام.',
        ),
        how: Bilingual(
          'Pour into the softener drawer.',
          'اسكبه في درج المنعّم.',
        ),
      ),
      ShopSeedProduct(
        id: 'lulu-stain',
        category: 'lulu.laundry',
        art: 'stain',
        name: Bilingual('Oxi Stain Remover', 'مزيل البقع بالأكسجين'),
        size: Bilingual('1 kg', '1 كغ'),
        price: 24,
        stock: 0,
        rating: 4.3,
        reviews: 147,
        desc: Bilingual(
          'Lifts tough stains in cold water.',
          'يزيل البقع الصعبة بالماء البارد.',
        ),
        how: Bilingual(
          'Add half a scoop with your detergent.',
          'أضف نصف مكيال مع مسحوق الغسيل.',
        ),
      ),
      ShopSeedProduct(
        id: 'lulu-dish',
        category: 'lulu.kitchen',
        art: 'dish',
        name: Bilingual(
          'Dishwashing Liquid, Lemon',
          'سائل غسيل الصحون بالليمون',
        ),
        size: Bilingual('1.5 L', '1.5 لتر'),
        price: 11,
        stock: 80,
        rating: 4.7,
        reviews: 1106,
        desc: Bilingual(
          'Concentrated, cuts grease fast and is gentle on hands.',
          'مركّز، يزيل الدهون بسرعة ولطيف على اليدين.',
        ),
        how: Bilingual(
          'A few drops on a wet sponge.',
          'بضع قطرات على إسفنجة مبللة.',
        ),
        best: true,
      ),
      ShopSeedProduct(
        id: 'lulu-sponge',
        category: 'lulu.kitchen',
        art: 'sponge',
        name: Bilingual('Scrub Sponges, 10 pack', 'إسفنج تنظيف، 10 قطع'),
        size: Bilingual('10 pieces', '10 قطع'),
        price: 7.5,
        stock: 120,
        rating: 4.4,
        reviews: 256,
        desc: Bilingual(
          'Two-sided sponges for pots and pans.',
          'إسفنج بوجهين للقدور والمقالي.',
        ),
        how: Bilingual(
          'Rinse and dry between uses.',
          'اشطفه وجفّفه بين الاستخدامات.',
        ),
      ),
      ShopSeedProduct(
        id: 'lulu-wipes',
        category: 'lulu.kitchen',
        art: 'wipes',
        name: Bilingual('Kitchen Wipes, 3 pack', 'مناديل المطبخ، 3 عبوات'),
        size: Bilingual('3 × 80', '3 × 80'),
        price: 19,
        wasPrice: 24,
        stock: 40,
        rating: 4.5,
        reviews: 188,
        desc: Bilingual(
          'Thick wipes for quick clean-ups.',
          'مناديل سميكة للتنظيف السريع.',
        ),
        how: Bilingual(
          'Wipe and let the surface dry.',
          'امسح واترك السطح يجف.',
        ),
      ),
      ShopSeedProduct(
        id: 'lulu-cloths',
        category: 'lulu.kitchen',
        art: 'cloths',
        name: Bilingual('Microfibre Cloths, 6 pack', 'قطع مايكروفايبر، 6 قطع'),
        size: Bilingual('6 pieces', '6 قطع'),
        price: 15,
        stock: 50,
        rating: 4.6,
        reviews: 340,
        desc: Bilingual(
          'Lint-free cloths for every room.',
          'قطع لا تترك وبرًا لكل الغرف.',
        ),
        how: Bilingual(
          'Machine wash at 40°, no softener.',
          'تُغسل في الغسالة على 40° بدون منعّم.',
        ),
      ),
    ],
    also: {
      'lulu-dish': 'dishes plates washing up صحون جلي',
      'lulu-detergent': 'washing powder laundry غسيل مسحوق',
      'lulu-surface': 'spray cleaner lemon بخاخ منظف ليمون',
    },
  ),
  const SampleStoreSeed(
    id: 'almeera',
    name: Bilingual('Al Meera', 'الميرة'),
    tagline: Bilingual('Your neighbourhood market', 'سوق الحي القريب منك'),
    tags: [
      Bilingual('Groceries', 'بقالة'),
      Bilingual('Bathroom', 'الحمّام'),
      Bilingual('Local', 'محلي'),
    ],
    rating: 4.5,
    ratingCount: 2015,
    eta: (20, 30),
    fee: 8,
    freeOver: 80,
    minOrder: 25,
    closedUntilHour: 8,
    categories: [
      ShopCategory(
        key: 'almeera.essentials',
        name: Bilingual('Essentials', 'الأساسيات'),
        desc: Bilingual('Everyday cleaners.', 'منظفات كل يوم.'),
        tint1: 0xFFE6F0E8,
        tint2: 0xFFCFE3D4,
      ),
      ShopCategory(
        key: 'almeera.bathroom',
        name: Bilingual('Bathroom', 'الحمّام'),
        desc: Bilingual('Toilet and shower care.', 'العناية بالمرحاض والدش.'),
        tint1: 0xFFE3ECF4,
        tint2: 0xFFCFDEEE,
      ),
      ShopCategory(
        key: 'almeera.fragrance',
        name: Bilingual('Home fragrance', 'معطرات البيت'),
        desc: Bilingual(
          'Oud, bakhoor and air fresheners.',
          'العود والبخور ومعطرات الجو.',
        ),
        tint1: 0xFFF4EAD6,
        tint2: 0xFFE9D6B0,
      ),
    ],
    products: [
      ShopSeedProduct(
        id: 'almeera-degreaser',
        category: 'almeera.essentials',
        art: 'degreaser',
        name: Bilingual('Kitchen Degreaser', 'مزيل دهون المطبخ'),
        size: Bilingual('500 ml', '500 مل'),
        price: 12,
        stock: 30,
        rating: 4.5,
        reviews: 97,
        desc: Bilingual(
          'For hobs, hoods and tiles.',
          'للمواقد والشفاطات والبلاط.',
        ),
        how: Bilingual(
          'Spray, wait a minute, wipe.',
          'رشّه وانتظر دقيقة ثم امسحه.',
        ),
        best: true,
      ),
      ShopSeedProduct(
        id: 'almeera-surface',
        category: 'almeera.essentials',
        art: 'surface',
        name: Bilingual('Floor Cleaner, Jasmine', 'منظف الأرضيات بالياسمين'),
        size: Bilingual('3 L', '3 لتر'),
        price: 16,
        wasPrice: 19,
        stock: 22,
        rating: 4.6,
        reviews: 154,
        desc: Bilingual(
          'Fresh jasmine scent for tiles and marble.',
          'رائحة الياسمين المنعشة للبلاط والرخام.',
        ),
        how: Bilingual(
          'One cap in a bucket of water.',
          'غطاء واحد في دلو ماء.',
        ),
      ),
      ShopSeedProduct(
        id: 'almeera-brush',
        category: 'almeera.essentials',
        art: 'brush',
        name: Bilingual('Scrubbing Brush', 'فرشاة تنظيف'),
        size: Bilingual('1 piece', 'قطعة واحدة'),
        price: 9,
        stock: 18,
        rating: 4.2,
        reviews: 41,
        desc: Bilingual(
          'Firm bristles for grout and corners.',
          'شعيرات قوية للفواصل والزوايا.',
        ),
        how: Bilingual(
          'Use with a cleaner, rinse after.',
          'استخدمها مع منظف ثم اشطفها.',
        ),
      ),
      ShopSeedProduct(
        id: 'almeera-toilet',
        category: 'almeera.bathroom',
        art: 'toilet',
        name: Bilingual('Toilet Gel, Pine', 'جل المرحاض بالصنوبر'),
        size: Bilingual('750 ml', '750 مل'),
        price: 10,
        stock: 35,
        rating: 4.4,
        reviews: 120,
        desc: Bilingual(
          'Thick gel that clings under the rim.',
          'جل كثيف يلتصق تحت الحافة.',
        ),
        how: Bilingual(
          'Squeeze under the rim, brush after 10 minutes.',
          'اضغطه تحت الحافة ونظّفه بالفرشاة بعد 10 دقائق.',
        ),
        best: true,
      ),
      ShopSeedProduct(
        id: 'almeera-bathroom',
        category: 'almeera.bathroom',
        art: 'bathroom',
        name: Bilingual('Shower & Tile Spray', 'بخاخ الدش والبلاط'),
        size: Bilingual('750 ml', '750 مل'),
        price: 14,
        stock: 3,
        rating: 4.5,
        reviews: 66,
        desc: Bilingual(
          'Removes soap scum and limescale.',
          'يزيل بقايا الصابون والترسبات الكلسية.',
        ),
        how: Bilingual(
          'Spray, leave 2 minutes, rinse.',
          'رشّه واتركه دقيقتين ثم اشطفه.',
        ),
      ),
      ShopSeedProduct(
        id: 'almeera-wipes',
        category: 'almeera.bathroom',
        art: 'wipes',
        name: Bilingual('Bathroom Wipes', 'مناديل الحمّام'),
        size: Bilingual('60 wipes', '60 منديلًا'),
        price: 8.5,
        stock: 0,
        rating: 4.1,
        reviews: 33,
        desc: Bilingual(
          'Quick wipes for sinks and taps.',
          'مناديل سريعة للمغاسل والحنفيات.',
        ),
        how: Bilingual('Wipe and let dry.', 'امسح واتركه يجف.'),
      ),
      ShopSeedProduct(
        id: 'almeera-roomspray',
        category: 'almeera.fragrance',
        art: 'roomspray',
        name: Bilingual('Oud Air Freshener', 'معطر جو بالعود'),
        size: Bilingual('300 ml', '300 مل'),
        price: 15,
        wasPrice: 20,
        stock: 40,
        rating: 4.8,
        reviews: 512,
        desc: Bilingual(
          'A warm oud scent for majlis and bedrooms.',
          'رائحة عود دافئة للمجلس وغرف النوم.',
        ),
        how: Bilingual('Two sprays into the air.', 'رشّتان في الهواء.'),
        best: true,
      ),
      ShopSeedProduct(
        id: 'almeera-diffuser',
        category: 'almeera.fragrance',
        art: 'diffuser',
        name: Bilingual('Amber Reed Diffuser', 'فواحة أعواد بالعنبر'),
        size: Bilingual('150 ml', '150 مل'),
        price: 45,
        stock: 12,
        rating: 4.7,
        reviews: 88,
        desc: Bilingual('Lasts up to eight weeks.', 'تدوم حتى ثمانية أسابيع.'),
        how: Bilingual(
          'Turn the reeds once a week.',
          'اقلب الأعواد مرة كل أسبوع.',
        ),
      ),
      ShopSeedProduct(
        id: 'almeera-candle',
        category: 'almeera.fragrance',
        art: 'candle',
        name: Bilingual('Bakhoor Scented Candle', 'شمعة معطرة بالبخور'),
        size: Bilingual('200 g', '200 غ'),
        price: 29,
        stock: 15,
        rating: 4.6,
        reviews: 74,
        desc: Bilingual(
          'Hand-poured soy wax, 40 hours.',
          'شمع صويا مصبوب يدويًا، 40 ساعة.',
        ),
        how: Bilingual(
          'Trim the wick before each use.',
          'قصّ الفتيل قبل كل استخدام.',
        ),
      ),
    ],
    also: {
      'almeera-roomspray': 'air freshener oud scent معطر جو عود',
      'almeera-toilet': 'wc toilet مرحاض حمام',
    },
  ),
];
