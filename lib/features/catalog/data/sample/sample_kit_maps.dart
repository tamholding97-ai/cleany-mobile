import '../../domain/entities/catalog.dart';
import '../../domain/entities/kit_entities.dart';

/// The prototype's demo ids (`regular`, `deep`, `ac`…) and their form
/// categories, types, pictures and icons (`kitMap.js`). **Sample mode and
/// the tests only**: the API's catalogue uses its own keys, names, photos
/// and icons (`ApiCatalogRepository`), never these.
const sampleKitMaps = KitMaps(
  serviceKits: sampleSvcKit,
  quoteKits: sampleQuoteKit,
  typeService: sampleKitSvc,
  serviceTypes: sampleSvcTypes,
  quoteTypes: sampleQuoteTypes,
  comboTypes: [('deep', 'office', 'off_deep')],
  looks: sampleCatLook,
  typeIcons: sampleTypeIcons,
  searchAlso: sampleSearchAlso,
);

const sampleSvcTypes = <String, List<String>>{
  'regular': ['res_regular'],
  'move': ['res_move'],
  'postfinish': ['res_postfinish'],
  'deep': ['deep_home', 'deep_kitchen', 'deep_bath'],
  'office': ['off_regular'],
};
const sampleQuoteTypes = <String, List<String>>{
  'ac': ['ac_service', 'ac_repair', 'ac_gas', 'ac_install', 'ac_duct'],
  'electrical': ['el_power', 'el_lights', 'el_sockets', 'el_wiring'],
  'plumbing': ['pl_leak', 'pl_block', 'pl_heater', 'pl_fixtures', 'pl_pump'],
  'pest': [
    'pc_general',
    'pc_bedbugs',
    'pc_rodents',
    'pc_termites',
    'pc_flying',
  ],
};

/// The trained service a form type needs (`KIT_SVC`).
const sampleKitSvc = <String, String>{
  'res_regular': 'regular',
  'res_move': 'move',
  'res_postfinish': 'postfinish',
  'com_shop': 'office',
  'com_restaurant': 'office',
  'com_building': 'office',
  'com_facade': 'office',
  'com_hospital': 'office',
  'deep_home': 'deep',
  'deep_kitchen': 'deep',
  'deep_bath': 'deep',
  'deep_upholstery': 'deep',
  'off_regular': 'office',
  'off_deep': 'deep',
  'fm_pools': 'tech',
  'ot_parking': 'tech',
};

/// `SVC_KIT`: hourly service id to the form's category and type.
const sampleSvcKit = <String, (String, String)>{
  'regular': ('residential_cleaning', 'res_regular'),
  'move': ('residential_cleaning', 'res_move'),
  'postfinish': ('residential_cleaning', 'res_postfinish'),
  'deep': ('deep_cleaning', 'deep_home'),
  'office': ('office_cleaning', 'off_regular'),
};

/// `QUOTE_KIT`: quoted service id to the form's category and type.
const sampleQuoteKit = <String, (String, String?)>{
  'ac': ('ac_maintenance', null),
  'plumbing': ('plumbing', null),
  'electrical': ('electrical_maintenance', null),
  'painting': ('general_repairs', 'gr_painting'),
  'carpentry': ('general_repairs', 'gr_carpentry'),
  'pool': ('facility_management', 'fm_pools'),
  'parquet': ('general_repairs', 'gr_floors'),
  'ceiling': ('general_repairs', 'gr_ceilings'),
  'aluminium': ('general_repairs', 'gr_aluminium'),
  'dishwasher': ('general_repairs', 'gr_appliance'),
  'screed': ('general_repairs', 'gr_civil'),
  'hospitality': ('other_services', 'ot_hospitality'),
  'carwash': ('other_services', 'ot_carwash'),
  'babysitting': ('other_services', 'ot_babysitting'),
  'parking': ('other_services', 'ot_parking'),
  'pest': ('pest_control', null),
  'facade': ('commercial_cleaning', 'com_facade'),
  'upholstery': ('deep_cleaning', 'deep_upholstery'),
  'landscaping': ('other_services', 'ot_landscaping'),
};

const sampleCatLook = <String, CatLook>{
  'residential_cleaning': CatLook(
    img: 'svc-regular',
    pos: '42% 40%',
    icon: 'home',
    tint: 0xFFB38446,
  ),
  'commercial_cleaning': CatLook(
    img: 'ob-3',
    pos: '50% 35%',
    icon: 'store',
    tint: 0xFF7A6A8E,
  ),
  'deep_cleaning': CatLook(
    img: 'svc-deep',
    pos: '50% 35%',
    icon: 'sparkle',
    tint: 0xFFA0716E,
  ),
  'office_cleaning': CatLook(
    img: 'svc-office',
    pos: '50% 40%',
    icon: 'briefcase',
    tint: 0xFF5F8E8A,
  ),
  'facility_management': CatLook(
    img: 'co-cleany',
    pos: '55% 35%',
    icon: 'buildings',
    tint: 0xFF4F6475,
  ),
  'ac_maintenance': CatLook(
    img: 'mt-ac',
    pos: '50% 40%',
    icon: 'snowflake',
    tint: 0xFF2F7480,
  ),
  'electrical_maintenance': CatLook(
    img: 'mt-electrical',
    pos: '50% 35%',
    icon: 'lightning',
    tint: 0xFFB38446,
  ),
  'plumbing': CatLook(
    img: 'mt-plumbing',
    pos: '50% 45%',
    icon: 'drop',
    tint: 0xFF34506D,
  ),
  'general_repairs': CatLook(
    img: 'mt-carpentry',
    pos: '50% 35%',
    icon: 'wrench',
    tint: 0xFF8D4F3B,
  ),
  'pest_control': CatLook(icon: 'bug', tint: 0xFF5C4A2C),
  'other_services': CatLook(icon: 'handshake', tint: 0xFF7A3F50),
};

const sampleTypeIcons = <String, String>{
  'res_regular': 'broom',
  'res_move': 'package',
  'res_postfinish': 'hardhat',
  'com_shop': 'store',
  'com_restaurant': 'coffee',
  'com_building': 'buildings',
  'com_facade': 'tower',
  'com_hospital': 'shield',
  'deep_home': 'sparkle',
  'deep_kitchen': 'kitchen',
  'deep_bath': 'bath',
  'deep_upholstery': 'couch',
  'off_regular': 'office',
  'off_deep': 'briefcase',
  'fm_integrated': 'buildings',
  'fm_soft': 'spray',
  'fm_hard': 'toolbox',
  'fm_pools': 'pool',
  'ac_service': 'snowflake',
  'ac_repair': 'thermo',
  'ac_gas': 'wind',
  'ac_install': 'toolbox',
  'ac_duct': 'waves',
  'el_power': 'lightning',
  'el_lights': 'bulb',
  'el_sockets': 'lightning',
  'el_wiring': 'toolbox',
  'pl_leak': 'drop',
  'pl_block': 'pipe',
  'pl_heater': 'thermo',
  'pl_fixtures': 'drop',
  'pl_pump': 'pipe',
  'gr_carpentry': 'hammer',
  'gr_painting': 'paint',
  'gr_aluminium': 'window',
  'gr_floors': 'parquet',
  'gr_ceilings': 'ceiling',
  'gr_civil': 'hardhat',
  'gr_appliance': 'wrench',
  'gr_other': 'wrench',
  'pc_general': 'bug',
  'pc_bedbugs': 'bed',
  'pc_rodents': 'bug',
  'pc_termites': 'bug',
  'pc_flying': 'bug',
  'ot_hospitality': 'coffee',
  'ot_carwash': 'car',
  'ot_babysitting': 'baby',
  'ot_parking': 'parking',
  'ot_landscaping': 'plant',
  'ot_other': 'dots',
};

/// Extra words people type that the names don't contain (`ALSO`).
const sampleSearchAlso = <String, String>{
  'ac_maintenance': 'aircon air conditioner conditioning cooling تكييف مكيف',
  'plumbing': 'plumber pipe leak tap toilet drain سباك سباكه تسريب',
  'electrical_maintenance': 'electrician power light socket كهربائي كهرباء',
  'pest_control':
      'pest insects cockroach termite rat mosquito حشرات صراصير فئران رش',
  'deep_cleaning': 'deep sofa carpet mattress upholstery كنب سجاد مراتب عميق',
  'residential_cleaning': 'home house maid apartment villa منزل بيت شقه فيلا',
  'office_cleaning': 'office workplace مكتب مكاتب',
  'commercial_cleaning':
      'shop restaurant building facade glass محل مطعم مبنى واجهات زجاج',
  'facility_management': 'facility fm contract maintenance مرافق عقد',
  'general_repairs':
      'repair handyman carpentry paint door tile اصلاح نجاره دهان باب بلاط',
  'other_services':
      'car wash babysitting hospitality غسيل سيارات رعايه اطفال ضيافه',
};
