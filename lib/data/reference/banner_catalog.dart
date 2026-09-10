import '../../domain/models/banner_type.dart';
import '../../domain/models/pity_status.dart';
import '../../domain/models/wish.dart';
import 'banner_entry.dart';

export 'banner_entry.dart';

/// Historical Genshin Impact Banner Reference Data and outcome resolution engine.
///
/// Implements Phase 3.2.2 specifications:
/// - Explicit [version] = 4 tracking for cache invalidation.
/// - Canonical Item ID registry with name/alias bidirectional fallback.
/// - Time-aware standard pool membership (Tighnari, Dehya, Yumemizuki Mizuki, Keqing).
/// - Exact effective-time instant transitions (1-second boundary guarantees).
/// - Active banner schedule matching with slot distinction (301 vs 400).
/// - Server/region-aware start and end time resolution.
/// - Rule 9 Special Assertion: Mismatched event-exclusive characters return
///   [FeaturedStatus.unknown] with a diagnostic anomaly instead of fabricating featured status.
class BannerCatalog {
  BannerCatalog._();

  /// Explicit catalog version.
  /// Any change to banner data or transitions MUST increment this version,
  /// causing dependent caches to invalidate and recompute.
  static const int version = 7;

  /// Resolves the authentic wish identity and provenance according to Phase 3.2.3 rules.
  /// - If [rawItemId] is non-empty, marks provenance as [IdentityResolutionSource.api].
  /// - Otherwise, performs best-effort fallback using character/weapon name or alias.
  /// - If unresolvable, returns [IdentityResolutionSource.unknown] and canonicalItemId = null.
  static ResolvedWishIdentity resolveIdentity({
    String? rawItemId,
    required String itemName,
  }) {
    final cleanRaw = rawItemId?.trim();
    if (cleanRaw != null && cleanRaw.isNotEmpty) {
      final canonicalName = getCanonicalName(cleanRaw) ?? itemName;
      return ResolvedWishIdentity(
        rawItemId: cleanRaw,
        canonicalItemId: cleanRaw,
        canonicalName: canonicalName,
        resolutionSource: IdentityResolutionSource.api,
        catalogVersion: version,
      );
    }

    final catalogId = findItemId(itemName);
    if (catalogId != null) {
      final canonicalName = getCanonicalName(catalogId) ?? itemName;
      return ResolvedWishIdentity(
        rawItemId: null,
        canonicalItemId: catalogId,
        canonicalName: canonicalName,
        resolutionSource: IdentityResolutionSource.catalogNameFallback,
        catalogVersion: version,
      );
    }

    return ResolvedWishIdentity(
      rawItemId: null,
      canonicalItemId: null,
      canonicalName: itemName,
      resolutionSource: IdentityResolutionSource.unknown,
      catalogVersion: version,
    );
  }

  /// Transition dates when release characters entered the standard pool:
  ///
  /// 1. Tighnari: Featured in 3.0 (2022-08-24 to 2022-09-09).
  ///    Entered Wanderlust Invocation (Standard Wish) in 3.1 on 2022-09-28 03:00:00 UTC.
  static final DateTime tighnariStandardDate = DateTime.utc(
    2022,
    9,
    28,
    3,
    0,
    0,
  );

  /// 2. Dehya: Featured in 3.5 (2023-03-01 to 2023-03-21).
  ///    Entered Wanderlust Invocation in 3.6 on 2023-04-12 03:00:00 UTC.
  static final DateTime dehyaStandardDate = DateTime.utc(2023, 4, 12, 3, 0, 0);

  /// 3. Yumemizuki Mizuki: Featured in 5.4 (2025-02-12 to 2025-03-04).
  ///    Enters Wanderlust Invocation in 5.5 on 2025-03-26 03:00:00 UTC.
  static final DateTime mizukiStandardDate = DateTime.utc(2025, 3, 26, 3, 0, 0);

  /// Keqing featured banner window in Version 1.3 ("Dance of Lanterns")
  static final DateTime keqingFeaturedStart = DateTime.utc(
    2021,
    2,
    17,
    18,
    0,
    0,
  );
  static final DateTime keqingFeaturedEnd = DateTime.utc(
    2021,
    3,
    2,
    15,
    59,
    59,
  );

  /// Capturing Radiance mechanic launch date (Version 5.0 launch)
  static final DateTime capturingRadianceLaunchDate = DateTime.utc(
    2024,
    8,
    28,
    3,
    0,
    0,
  );

  /// Canonical Item ID mapping by normalized name or alias.
  static const Map<String, String> _nameToItemId = {
    // Standard 5★ Characters
    'diluc': '10000016',
    'jean': '10000003',
    'qiqi': '10000035',
    'mona': '10000041',
    'keqing': '10000042',
    'keching': '10000042', // Spanish localization
    'tighnari': '10000069',
    'tignari': '10000069', // Spanish localization
    'dehya': '10000079',
    'yumemizuki mizuki': '10000109',
    'mizuki': '10000109',

    // Promotional 5★ Characters
    'kamisato ayaka': '10000002',
    'ayaka': '10000002',
    'venti': '10000022',
    'xiao': '10000026',
    'klee': '10000029',
    'zhongli': '10000030',
    'tartaglia': '10000033',
    'childe': '10000033',
    'ganyu': '10000037',
    'albedo': '10000038',
    'hu tao': '10000046',
    'kaedehara kazuha': '10000047',
    'kazuha': '10000047',
    'yoimiya': '10000049',
    'eula': '10000051',
    'raiden shogun': '10000052',
    'raiden': '10000052',
    'shogun raiden': '10000052', // Spanish localization
    'sangonomiya kokomi': '10000054',
    'kokomi': '10000054',
    'arataki itto': '10000057',
    'itto': '10000057',
    'yae miko': '10000058',
    'miko': '10000058',
    'yelan': '10000060',
    'shenhe': '10000063',
    'kamisato ayato': '10000066',
    'ayato': '10000066',
    'nilou': '10000070',
    'cyno': '10000071',
    'nahida': '10000073',
    'wanderer': '10000075',
    'scaramouche': '10000075',
    'trotamundos': '10000075', // Spanish localization
    'alhaitham': '10000078',
    'alhacen': '10000078', // Spanish localization
    'alhacén': '10000078',
    'baizhu': '10000082',
    'lyney': '10000084',
    'wriothesley': '10000086',
    'neuvillette': '10000087',
    'furina': '10000089',
    'navia': '10000091',
    'xianyun': '10000093',
    'chiori': '10000094',
    'sigewinne': '10000095',
    'arlecchino': '10000096',
    'clorinde': '10000098',
    'emilie': '10000099',
    'kinich': '10000101',
    'mualani': '10000102',
    'xilonen': '10000103',
    'chasca': '10000104',
    'olorun': '10000105',
    'mavuika': '10000106',
    'citlali': '10000107',
    'lan yan': '10000108',
    'lanyan': '10000108',
    'iansan': '10000110',
    'varesa': '10000111',
    'escoffier': '10000112',
    'ifa': '10000113',
    'skirk': '10000114',
    'dahlia': '10000115',
    'ineffa': '10000116',
    'flins': '10000120',
    'colombina': '10000125',
    'columbina': '10000125',
    'zibai': '10000126',
    'linnéa': '10000130',
    'linnea': '10000130',
    'odette': '10000150',
    'capitano': '10000117',
    'dainsleif': '10000118',
    // Current promotional 5★ weapons
    'bloodsoaked ruins': '13516',
    'fractured halo': '13515',
  };

  /// Canonical English names by Item ID.
  static const Map<String, String> _itemIdToCanonicalName = {
    '10000002': 'Kamisato Ayaka',
    '10000003': 'Jean',
    '10000016': 'Diluc',
    '10000022': 'Venti',
    '10000026': 'Xiao',
    '10000029': 'Klee',
    '10000030': 'Zhongli',
    '10000033': 'Tartaglia',
    '10000035': 'Qiqi',
    '10000037': 'Ganyu',
    '10000038': 'Albedo',
    '10000041': 'Mona',
    '10000042': 'Keqing',
    '10000046': 'Hu Tao',
    '10000047': 'Kaedehara Kazuha',
    '10000049': 'Yoimiya',
    '10000051': 'Eula',
    '10000052': 'Raiden Shogun',
    '10000054': 'Sangonomiya Kokomi',
    '10000057': 'Arataki Itto',
    '10000058': 'Yae Miko',
    '10000060': 'Yelan',
    '10000063': 'Shenhe',
    '10000066': 'Kamisato Ayato',
    '10000069': 'Tighnari',
    '10000070': 'Nilou',
    '10000071': 'Cyno',
    '10000073': 'Nahida',
    '10000075': 'Wanderer',
    '10000078': 'Alhaitham',
    '10000079': 'Dehya',
    '10000082': 'Baizhu',
    '10000084': 'Lyney',
    '10000086': 'Wriothesley',
    '10000087': 'Neuvillette',
    '10000089': 'Furina',
    '10000091': 'Navia',
    '10000093': 'Xianyun',
    '10000094': 'Chiori',
    '10000095': 'Sigewinne',
    '10000096': 'Arlecchino',
    '10000098': 'Clorinde',
    '10000099': 'Emilie',
    '10000101': 'Kinich',
    '10000102': 'Mualani',
    '10000103': 'Xilonen',
    '10000104': 'Chasca',
    '10000105': 'Olorun',
    '10000106': 'Mavuika',
    '10000107': 'Citlali',
    '10000108': 'Lan Yan',
    '10000109': 'Yumemizuki Mizuki',
    '10000110': 'Iansan',
    '10000111': 'Varesa',
    '10000112': 'Escoffier',
    '10000113': 'Ifa',
    '10000114': 'Skirk',
    '10000115': 'Dahlia',
    '10000116': 'Ineffa',
    '10000117': 'Capitano',
    '10000118': 'Dainsleif',
    '10000120': 'Flins',
    '10000125': 'Colombina',
    '10000126': 'Zibai',
    '10000130': 'Linnéa',
    '10000150': 'Odette',
    '13516': 'Bloodsoaked Ruins',
    '13515': 'Fractured Halo',
  };

  /// Always-standard 5★ characters since Version 1.0
  static const Set<String> _originalStandardCharacters = {
    'jean',
    'diluc',
    'qiqi',
    'mona',
    'keqing',
    'keching', // Spanish localization for Keqing
  };

  /// Time-transitioning standard 5★ characters
  static const Set<String> _transitionStandardCharacters = {
    'tighnari',
    'tignari', // Spanish localization
    'dehya',
    'yumemizuki mizuki',
    'mizuki',
  };

  /// Canonical Standard 5★ Weapons (English and Spanish names).
  static const Set<String> _standardFiveStarWeapons = {
    'skyward harp',
    'arpa celestial',
    'skyward atlas',
    'atlas celestial',
    'skyward pride',
    'orgullo celestial',
    'skyward blade',
    'hoja celestial',
    'skyward spine',
    'púa celestial',
    'aquila favonia',
    'primordial jade winged-spear',
    'halcón de jade',
    'halcon de jade',
    'wolf\'s gravestone',
    'lápida del lobo',
    'lapida del lobo',
    'lost prayer to the sacred winds',
    'oración perdida a los vientos sagrados',
    'oracion perdida a los vientos sagrados',
    'amos\' bow',
    'arco de amos',
  };

  /// Canonical Promotional (Event-Exclusive) 5★ Characters.
  static const Set<String> _promotionalFiveStarCharacters = {
    // 1.x
    'venti',
    'klee',
    'tartaglia',
    'childe',
    'zhongli',
    'albedo',
    'ganyu',
    'xiao',
    'hu tao',
    'eula',
    'kaedehara kazuha',
    'kazuha',
    // 2.x
    'kamisato ayaka',
    'ayaka',
    'yoimiya',
    'raiden shogun',
    'raiden',
    'shogun raiden', // Spanish localization
    'sangonomiya kokomi',
    'kokomi',
    'arataki itto',
    'itto',
    'shenhe',
    'yae miko',
    'miko',
    'kamisato ayato',
    'ayato',
    'yelan',
    // 3.x
    'cyno',
    'nilou',
    'nahida',
    'wanderer',
    'scaramouche',
    'alhaitham',
    'alhacen', // Spanish localization
    'alhacén',
    'baizhu',
    'tighnari',
    'tignari',
    'dehya',
    // 4.x
    'lyney',
    'neuvillette',
    'wriothesley',
    'furina',
    'navia',
    'xianyun',
    'chiori',
    'arlecchino',
    'clorinde',
    'sigewinne',
    'emilie',
    // 5.x & Future Roadmap / Real dataset characters
    'mualani',
    'kinich',
    'xilonen',
    'chasca',
    'mavuika',
    'citlali',
    'varesa',
    'zibai',
    'skirk',
    'linnéa',
    'linnea',
    'trotamundos',
    'yumemizuki mizuki',
    'mizuki',
    'columbina',
    'colombina',
    'odette',
    'capitano',
    'dainsleif',
  };

  /// Canonical Promotional (Event-Exclusive) 5★ Weapons (English and Spanish names).
  static const Set<String> _promotionalFiveStarWeapons = {
    'mistsplitter reforged',
    'reflejo de las tinieblas',
    'thundering pulse',
    'agitador del relampago',
    'engulfing lightning',
    'luz del segador',
    'staff of homa',
    'baculo de homa',
    'aqua simulacra',
    'aquasul',
    'kagura\'s verity',
    'axioma de la kagura',
    'hararan geppaku futsu',
    'luna ondulante de futsu',
    'hunter\'s path',
    'senda del cazador',
    'key of khaj-nisut',
    'llave de la coronacion',
    'a thousand floating dreams',
    'suenos de las mil noches',
    'light of foliar incision',
    'clorofilo refulgente',
    'the first great magic',
    'el primer gran truco',
    'cashflow supervision',
    'supervision de flujo',
    'tome of the eternal flow',
    'escrituras del fluir sempiterno',
    'splendor of tranquil waters',
    'fulgor de las aguas calmas',
    'verdict',
    'sentenciadora',
    'uraku misugiri',
    'crimson moon\'s semblance',
    'semblante de la luna carmesi',
    'absolution',
    'absolucion',
    'silvershower heartstrings',
    'corazon de la lluvia plateada',
    'lumidouce elegy',
    'elegia de lumidouce',
    'surf\'s up',
    'tiempo del surf',
    'fang of the mountain king',
    'colmillo del rey de la montana',
    'peak patrol song',
    'cantico del pico silvestre',
    'nocturno tras el velo',
    'redhorn stonethresher',
    'espadon cornicerrado',
    'memory of dust',
    'candado terrenal',
    'summit shaper',
    'rompemontanas',
    'the unforged',
    'inforjable',
    'vortex vanquisher',
    'perforanubes',
    'elegy for the end',
    'elegia del fin',
    'freedom-sworn',
    'juramento por la libertad',
    'song of broken pines',
    'oda a los pinos',
    'polar star',
    'estrella polar',
    'calamity queller',
    'pacificadora del desastre',
    'beacon of the reed sea',
    'faro del mar de los juncos',
    'jadefall\'s splendor',
    'esplendor de jade',
    'bloodsoaked ruins',
    'fractured halo',
  };

  /// Audited immutable historical banners baseline.
  static final List<BannerEntry> _historicalBanners = [
    // Version 1.3
    BannerEntry.serverRelative(
      id: 'banner_1_3_keqing',
      version: '1.3',
      phase: 2,
      gachaType: '301',
      featuredItemId: '10000042',
      featuredName: 'Keqing',
      serverRelativeStart: DateTime.utc(2021, 2, 17, 18, 0, 0),
      serverRelativeEnd: DateTime.utc(2021, 3, 2, 15, 59, 59),
    ),

    // Version 3.0 Phase 1
    BannerEntry.universalStartServerEnd(
      id: 'banner_3_0_tighnari',
      version: '3.0',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000069',
      featuredName: 'Tighnari',
      universalStartUtc: DateTime.utc(2022, 8, 24, 3, 0, 0),
      serverRelativeEnd: DateTime.utc(2022, 9, 9, 17, 59, 59),
    ),
    BannerEntry.universalStartServerEnd(
      id: 'banner_3_0_zhongli',
      version: '3.0',
      phase: 1,
      gachaType: '400',
      featuredItemId: '10000030',
      featuredName: 'Zhongli',
      universalStartUtc: DateTime.utc(2022, 8, 24, 3, 0, 0),
      serverRelativeEnd: DateTime.utc(2022, 9, 9, 17, 59, 59),
    ),

    // Version 3.5 Phase 1
    BannerEntry.universalStartServerEnd(
      id: 'banner_3_5_dehya',
      version: '3.5',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000079',
      featuredName: 'Dehya',
      universalStartUtc: DateTime.utc(2023, 3, 1, 3, 0, 0),
      serverRelativeEnd: DateTime.utc(2023, 3, 21, 17, 59, 59),
    ),
    BannerEntry.universalStartServerEnd(
      id: 'banner_3_5_cyno',
      version: '3.5',
      phase: 1,
      gachaType: '400',
      featuredItemId: '10000071',
      featuredName: 'Cyno',
      universalStartUtc: DateTime.utc(2023, 3, 1, 3, 0, 0),
      serverRelativeEnd: DateTime.utc(2023, 3, 21, 17, 59, 59),
    ),

    // Version 5.4 Phase 1
    BannerEntry.universalStartServerEnd(
      id: 'banner_5_4_mizuki',
      version: '5.4',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000109',
      featuredName: 'Yumemizuki Mizuki',
      universalStartUtc: DateTime.utc(2025, 2, 12, 3, 0, 0),
      serverRelativeEnd: DateTime.utc(2025, 3, 4, 17, 59, 59),
    ),

    // Version 5.5 Phase 1
    BannerEntry.universalStartServerEnd(
      id: 'banner_5_5_varesa',
      version: '5.5',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000111',
      featuredName: 'Varesa',
      universalStartUtc: DateTime.utc(2025, 3, 26, 3, 0, 0),
      serverRelativeEnd: DateTime.utc(2025, 4, 15, 17, 59, 59),
    ),

    // Version 5.6 Phase 2 (Kinich & Raiden Shogun, May 27 - June 17, 2025)
    BannerEntry.serverRelative(
      id: 'banner_5_6_kinich',
      version: '5.6',
      phase: 2,
      gachaType: '301',
      featuredItemId: '10000101',
      featuredName: 'Kinich',
      serverRelativeStart: DateTime.utc(2025, 5, 27, 18, 0, 0),
      serverRelativeEnd: DateTime.utc(2025, 6, 17, 14, 59, 59),
    ),
    BannerEntry.serverRelative(
      id: 'banner_5_6_raiden',
      version: '5.6',
      phase: 2,
      gachaType: '400',
      featuredItemId: '10000052',
      featuredName: 'Raiden Shogun',
      serverRelativeStart: DateTime.utc(2025, 5, 27, 18, 0, 0),
      serverRelativeEnd: DateTime.utc(2025, 6, 17, 14, 59, 59),
    ),

    // Version 5.7 Phase 1 (Skirk & Shenhe, June 18 - July 8, 2025)
    BannerEntry.universalStartServerEnd(
      id: 'banner_5_7_skirk',
      version: '5.7',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000114',
      featuredName: 'Skirk',
      universalStartUtc: DateTime.utc(2025, 6, 18, 3, 0, 0),
      serverRelativeEnd: DateTime.utc(2025, 7, 8, 17, 59, 59),
    ),
    BannerEntry.universalStartServerEnd(
      id: 'banner_5_7_shenhe',
      version: '5.7',
      phase: 1,
      gachaType: '400',
      featuredItemId: '10000063',
      featuredName: 'Shenhe',
      universalStartUtc: DateTime.utc(2025, 6, 18, 3, 0, 0),
      serverRelativeEnd: DateTime.utc(2025, 7, 8, 17, 59, 59),
    ),

    // 2026 Production Banners matching real SQLite records:
    // January 2026: Varesa rerun on 301
    BannerEntry.universal(
      id: 'banner_2026_01_varesa',
      version: '6.3',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000111',
      featuredName: 'Varesa',
      universalStartUtc: DateTime.utc(2026, 1, 8, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 1, 28, 23, 59, 59),
    ),

    // February 2026: Zibai (301) and Neuvillette (400)
    BannerEntry.universal(
      id: 'banner_2026_02_zibai',
      version: '6.4',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000126',
      featuredName: 'Zibai',
      universalStartUtc: DateTime.utc(2026, 1, 29, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 2, 25, 23, 59, 59),
    ),
    BannerEntry.universal(
      id: 'banner_2026_02_neuvillette',
      version: '6.4',
      phase: 1,
      gachaType: '400',
      featuredItemId: '10000087',
      featuredName: 'Neuvillette',
      universalStartUtc: DateTime.utc(2026, 1, 29, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 2, 25, 23, 59, 59),
    ),

    // March 2026: Skirk rerun on 301
    BannerEntry.universal(
      id: 'banner_2026_03_skirk',
      version: '6.5',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000114',
      featuredName: 'Skirk',
      universalStartUtc: DateTime.utc(2026, 3, 1, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 3, 28, 23, 59, 59),
    ),

    // April 2026: Linnéa on 301
    BannerEntry.universal(
      id: 'banner_2026_04_linnea',
      version: '6.5',
      phase: 2,
      gachaType: '301',
      featuredItemId: '10000130',
      featuredName: 'Linnéa',
      universalStartUtc: DateTime.utc(2026, 4, 1, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 4, 28, 23, 59, 59),
    ),

    // May 2026: Clorinde (301) and Sigewinne (400)
    BannerEntry.universal(
      id: 'banner_2026_05_clorinde',
      version: '6.6',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000098',
      featuredName: 'Clorinde',
      universalStartUtc: DateTime.utc(2026, 5, 1, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 6, 5, 23, 59, 59),
    ),
    BannerEntry.universal(
      id: 'banner_2026_05_sigewinne',
      version: '6.6',
      phase: 1,
      gachaType: '400',
      featuredItemId: '10000095',
      featuredName: 'Sigewinne',
      universalStartUtc: DateTime.utc(2026, 5, 1, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 6, 5, 23, 59, 59),
    ),

    // July 2026: Colombina on 301
    BannerEntry.universal(
      id: 'banner_2026_07_colombina',
      version: '6.7',
      phase: 2,
      gachaType: '301',
      featuredItemId: '10000125',
      featuredName: 'Colombina',
      universalStartUtc: DateTime.utc(2026, 7, 10, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 8, 4, 23, 59, 59),
    ),

    // August 2026: Odette on 301
    BannerEntry.universal(
      id: 'banner_2026_08_odette',
      version: '6.8',
      phase: 1,
      gachaType: '301',
      featuredItemId: '10000150',
      featuredName: 'Odette',
      universalStartUtc: DateTime.utc(2026, 8, 5, 0, 0, 0),
      universalEndUtc: DateTime.utc(2026, 8, 28, 23, 59, 59),
    ),

    // Version 7.0 Phase 2: audited server-relative reruns. The upstream
    // CurrentBannerWatcher snapshot still ends at Phase 1, so these entries
    // keep the current Overview and exact slot resolution correct.
    BannerEntry.serverRelative(
      id: 'banner_2026_09_flins',
      version: '7.0',
      phase: 2,
      gachaType: '301',
      featuredItemId: '10000120',
      featuredName: 'Flins',
      serverRelativeStart: DateTime.utc(2026, 9, 1, 18, 0),
      serverRelativeEnd: DateTime.utc(2026, 9, 22, 14, 59, 59),
    ),
    BannerEntry.serverRelative(
      id: 'banner_2026_09_ineffa',
      version: '7.0',
      phase: 2,
      gachaType: '400',
      featuredItemId: '10000116',
      featuredName: 'Ineffa',
      serverRelativeStart: DateTime.utc(2026, 9, 1, 18, 0),
      serverRelativeEnd: DateTime.utc(2026, 9, 22, 14, 59, 59),
    ),
    BannerEntry.serverRelative(
      id: 'banner_2026_09_weapon_event',
      version: '7.0',
      phase: 2,
      gachaType: '302',
      featuredItemId: '13516',
      featuredName: 'Bloodsoaked Ruins',
      secondaryFeaturedItemId: '13515',
      secondaryFeaturedName: 'Fractured Halo',
      serverRelativeStart: DateTime.utc(2026, 9, 1, 18, 0),
      serverRelativeEnd: DateTime.utc(2026, 9, 22, 14, 59, 59),
    ),
  ];

  static final List<BannerEntry> _dynamicBanners = [];

  /// Explicit registry of historical and dynamic banners for timeline verification.
  static List<BannerEntry> get registeredBanners =>
      List.unmodifiable([..._historicalBanners, ..._dynamicBanners]);

  /// Returns the immutable audited historical banners list.
  static List<BannerEntry> get historicalBanners => _historicalBanners;

  /// Registers dynamically reconciled banners without mutating historical baseline.
  static void registerDynamicBanners(List<BannerEntry> dynamicBanners) {
    final historicalIds = _historicalBanners.map((banner) => banner.id).toSet();
    _dynamicBanners.clear();
    _dynamicBanners.addAll(
      dynamicBanners.where((banner) => !historicalIds.contains(banner.id)),
    );
  }

  /// Clears dynamic banners and resets to audited historical baseline.
  static void resetToHistorical() {
    _dynamicBanners.clear();
  }

  /// Finds an active banner matching the exact slot and timestamp.
  static BannerEntry? findActiveBanner({
    required DateTime wishTimeUtc,
    required String gachaType,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    for (final b in registeredBanners) {
      if (b.isActiveAt(
        wishTimeUtc: wishTimeUtc,
        gachaType: gachaType,
        region: region,
        server: server,
        uid: uid,
      )) {
        return b;
      }
    }
    return null;
  }

  /// Finds all active banners at the given timestamp across any slot.
  static List<BannerEntry> findActiveBannersAt({
    required DateTime wishTimeUtc,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    return registeredBanners
        .where(
          (b) => b.isIntervalActiveAt(
            wishTimeUtc: wishTimeUtc,
            region: region,
            server: server,
            uid: uid,
          ),
        )
        .toList();
  }

  /// Finds the distinct promotional character banners active across the two
  /// concurrent slots, ordered as Character Event (301) then Event-2 (400).
  static List<BannerEntry> findActiveCharacterBannersAt({
    required DateTime wishTimeUtc,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    final byItemId = <String, BannerEntry>{};
    final active =
        findActiveBannersAt(
              wishTimeUtc: wishTimeUtc,
              region: region,
              server: server,
              uid: uid,
            )
            .where(
              (banner) =>
                  banner.gachaType == '301' || banner.gachaType == '400',
            )
            .toList()
          ..sort((a, b) => a.gachaType.compareTo(b.gachaType));

    for (final banner in active) {
      byItemId.putIfAbsent(banner.featuredItemId, () => banner);
    }
    return byItemId.values.take(2).toList(growable: false);
  }

  /// Finds the latest registered official banner for an item (character or weapon) by name or ID.
  static BannerEntry? findLatestBannerForItem(String nameOrId) {
    final clean = normalizeName(nameOrId);
    final itemId = findItemId(nameOrId);
    for (final b in registeredBanners.reversed) {
      if (normalizeName(b.featuredName) == clean ||
          (itemId != null && b.featuredItemId == itemId)) {
        return b;
      }
    }
    return null;
  }

  /// Resolves the canonical Item ID for a character or weapon name.
  static String? findItemId(String name) {
    return _nameToItemId[normalizeName(name)];
  }

  /// Alias for [findItemId] for readability in asset providers.
  static String? getItemIdByName(String name) => findItemId(name);

  /// Resolves the canonical display name for an Item ID.
  static String? getCanonicalName(String itemId) {
    return _itemIdToCanonicalName[itemId];
  }

  /// Normalizes a character or item name by trimming, lowercasing, and normalizing diacritics.
  static String normalizeName(String name) {
    return name
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('’', '\'')
        .replaceAll('`', '\'');
  }

  /// Evaluates whether a character belonged to the Standard Pool at the exact moment [date] of the wish.
  ///
  /// Supports exact 1-second boundary transitions:
  /// - Keqing: Standard except during 1.3 Dance of Lanterns [2021-02-17 18:00:00, 2021-03-02 15:59:59].
  /// - Tighnari: Standard starting at 2022-09-28 03:00:00 UTC.
  /// - Dehya: Standard starting at 2023-04-12 03:00:00 UTC.
  /// - Yumemizuki Mizuki: Standard starting at 2025-03-26 03:00:00 UTC.
  static bool isStandardAt(String nameOrId, DateTime date) {
    final canonicalId = _itemIdToCanonicalName.containsKey(nameOrId)
        ? nameOrId
        : findItemId(nameOrId);
    final n = normalizeName(nameOrId);

    if (n == 'keqing' || n == 'keching' || canonicalId == '10000042') {
      if (!date.isBefore(keqingFeaturedStart) &&
          !date.isAfter(keqingFeaturedEnd)) {
        return false;
      }
      return true;
    }

    if (canonicalId == '10000016' ||
        canonicalId == '10000003' ||
        canonicalId == '10000035' ||
        canonicalId == '10000041' ||
        _originalStandardCharacters.contains(n)) {
      return true;
    }

    if (canonicalId == '10000069' || n == 'tighnari' || n == 'tignari') {
      return !date.isBefore(tighnariStandardDate);
    }

    if (canonicalId == '10000079' || n == 'dehya') {
      return !date.isBefore(dehyaStandardDate);
    }

    if (canonicalId == '10000109' ||
        n == 'yumemizuki mizuki' ||
        n == 'mizuki') {
      return !date.isBefore(mizukiStandardDate);
    }

    return false;
  }

  /// Evaluates whether a character was promotional/event-exclusive at the exact moment [date] of the wish.
  static bool isPromotionalAt(String nameOrId, DateTime date) {
    final canonicalId = _itemIdToCanonicalName.containsKey(nameOrId)
        ? nameOrId
        : findItemId(nameOrId);
    final n = normalizeName(nameOrId);

    if (n == 'keqing' || n == 'keching' || canonicalId == '10000042') {
      return !date.isBefore(keqingFeaturedStart) &&
          !date.isAfter(keqingFeaturedEnd);
    }

    if (canonicalId == '10000069' || n == 'tighnari' || n == 'tignari') {
      return date.isBefore(tighnariStandardDate);
    }

    if (canonicalId == '10000079' || n == 'dehya') {
      return date.isBefore(dehyaStandardDate);
    }

    if (canonicalId == '10000109' ||
        n == 'yumemizuki mizuki' ||
        n == 'mizuki') {
      return date.isBefore(mizukiStandardDate);
    }

    return _promotionalFiveStarCharacters.contains(n) ||
        (canonicalId != null &&
            _itemIdToCanonicalName.containsKey(canonicalId));
  }

  /// Checks if a character name matches any standard 5★ character regardless of date
  /// (utility check for standard banner display).
  static bool isStandardCharacter(String name) {
    final n = normalizeName(name);
    return _originalStandardCharacters.contains(n) ||
        _transitionStandardCharacters.contains(n);
  }

  /// Checks if a weapon name matches a standard 5★ weapon.
  static bool isStandardWeapon(String name) {
    final n = normalizeName(name);
    return _standardFiveStarWeapons.contains(n) ||
        _standardFiveStarWeapons.any((s) => normalizeName(s) == n);
  }

  /// Checks if a character name matches a promotional 5★ character regardless of date.
  static bool isPromotionalCharacter(String name) {
    final n = normalizeName(name);
    return _promotionalFiveStarCharacters.contains(n) ||
        _promotionalFiveStarCharacters.any((p) => normalizeName(p) == n);
  }

  /// Checks if a weapon name matches a promotional 5★ weapon.
  static bool isPromotionalWeapon(String name) {
    final n = normalizeName(name);
    return _promotionalFiveStarWeapons.contains(n) ||
        _promotionalFiveStarWeapons.any((p) => normalizeName(p) == n);
  }

  /// Time-aware outcome resolution separating [FeaturedStatus], [AcquisitionContext],
  /// and [RadianceResolution] per Phase 3.2.2 and 3.2.3 specifications.
  static WishOutcome resolveOutcome({
    required Wish wish,
    GuaranteeState priorGuarantee = GuaranteeState.unknown,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    if (wish.rarity != 5) return WishOutcome.notApplicable;

    // 1. Prefer the cross-locale identity already resolved by the reference
    // service. Falling back to the compact catalog here must never discard a
    // stronger UIGF dictionary resolution.
    final identity = wish.resolvedIdentity?.isResolved == true
        ? wish.resolvedIdentity!
        : resolveIdentity(rawItemId: wish.rawItemId, itemName: wish.itemName);

    // Standard Wish (200) or Beginner Wish (100)
    if (wish.bannerType == BannerType.standard ||
        wish.bannerType == BannerType.beginner ||
        wish.gachaType == '200' ||
        wish.gachaType == '100') {
      return WishOutcome(
        featuredStatus: FeaturedStatus.notApplicable,
        acquisitionContext: AcquisitionContext.notApplicable,
        radianceResolution: RadianceResolution.notApplicable,
        catalogVersion: version,
        resolvedIdentity: identity,
      );
    }

    // Weapon Event banner (302)
    if (wish.bannerType == BannerType.weaponEvent || wish.gachaType == '302') {
      if (isStandardWeapon(wish.itemName)) {
        return WishOutcome(
          featuredStatus: FeaturedStatus.offBanner,
          acquisitionContext: AcquisitionContext.offBannerLoss,
          radianceResolution: RadianceResolution.notApplicable,
          catalogVersion: version,
          resolvedIdentity: identity,
        );
      }
      if (isPromotionalWeapon(wish.itemName)) {
        final acq = priorGuarantee == GuaranteeState.guaranteed
            ? AcquisitionContext.guaranteed
            : (priorGuarantee == GuaranteeState.notGuaranteed
                  ? AcquisitionContext.nonGuaranteedFeatured
                  : AcquisitionContext.unknown);
        return WishOutcome(
          featuredStatus: FeaturedStatus.featured,
          acquisitionContext: acq,
          radianceResolution: RadianceResolution.notApplicable,
          catalogVersion: version,
          resolvedIdentity: identity,
        );
      }
      return WishOutcome(
        featuredStatus: FeaturedStatus.unknown,
        acquisitionContext: AcquisitionContext.unknown,
        radianceResolution: RadianceResolution.unknown,
        catalogVersion: version,
        resolvedIdentity: identity,
        diagnostic: 'Unrecognized weapon item',
      );
    }

    // Character Event banner (301, 400)
    if (wish.bannerType == BannerType.characterEvent ||
        wish.gachaType == '301' ||
        wish.gachaType == '400') {
      final canonicalId = identity.canonicalItemId;
      final canonicalName = identity.canonicalName;

      // 2. Time-aware standard pool membership check
      if (isStandardAt(canonicalId ?? canonicalName, wish.time)) {
        return WishOutcome(
          featuredStatus: FeaturedStatus.offBanner,
          acquisitionContext: AcquisitionContext.offBannerLoss,
          radianceResolution: RadianceResolution.notApplicable,
          catalogVersion: version,
          resolvedIdentity: identity,
        );
      }

      // A character-event 5-star can only be either a standard-pool loss or
      // the featured promotional character. HoYoverse/UIGF/Paimon/backup
      // records are the primary evidence; the banner schedule is optional
      // reference metadata and must not break the guarantee chain when it is
      // missing or stale. Manual rows still require a recognized identity.
      final hasTrustedRecordProvenance =
          wish.source != WishSource.manual &&
          wish.externalWishId?.trim().isNotEmpty == true;
      final hasRecognizedIdentity =
          identity.isResolved ||
          isPromotionalAt(canonicalId ?? canonicalName, wish.time);
      if (wish.itemType != WishItemType.character ||
          (!hasTrustedRecordProvenance && !hasRecognizedIdentity)) {
        return WishOutcome(
          featuredStatus: FeaturedStatus.unknown,
          acquisitionContext: AcquisitionContext.unknown,
          radianceResolution: RadianceResolution.unknown,
          catalogVersion: version,
          resolvedIdentity: identity,
          diagnostic: 'Unrecognized character item: ${wish.itemName}',
        );
      }

      // 4. Optional schedule audit. A mismatch is useful diagnostic evidence,
      // but it is not gameplay evidence: CurrentBannerWatcher is a current
      // snapshot and the bundled history is intentionally incomplete.
      final activeSlotBanner = findActiveBanner(
        wishTimeUtc: wish.time,
        gachaType: wish.gachaType,
        region: region,
        server: server,
        uid: uid,
      );
      final anyActiveBanners = findActiveBannersAt(
        wishTimeUtc: wish.time,
        region: region,
        server: server,
        uid: uid,
      );

      String? scheduleDiagnostic;
      if (activeSlotBanner != null) {
        final matchesSlot =
            (canonicalId != null &&
                activeSlotBanner.featuredItemId == canonicalId) ||
            normalizeName(activeSlotBanner.featuredName) ==
                normalizeName(canonicalName);
        if (!matchesSlot) {
          scheduleDiagnostic =
              'Event-exclusive character \'$canonicalName\' does not match optional banner reference data (${activeSlotBanner.featuredName}) at ${wish.time.toIso8601String()} on slot ${wish.gachaType}';
        }
      } else if (anyActiveBanners.isNotEmpty) {
        scheduleDiagnostic =
            'No optional banner reference entry matches \'$canonicalName\' at ${wish.time.toIso8601String()} on slot ${wish.gachaType}';
      }

      // Character is confirmed featured on the active banner
      final AcquisitionContext acq;
      if (priorGuarantee == GuaranteeState.guaranteed) {
        acq = AcquisitionContext.guaranteed;
      } else if (priorGuarantee == GuaranteeState.notGuaranteed) {
        acq = AcquisitionContext.nonGuaranteedFeatured;
      } else {
        acq = AcquisitionContext.unknown;
      }

      // Capturing Radiance resolution:
      final RadianceResolution rad;
      if (acq == AcquisitionContext.nonGuaranteedFeatured) {
        if (wish.time.isAfter(capturingRadianceLaunchDate)) {
          rad = RadianceResolution.possible;
        } else {
          rad = RadianceResolution.notApplicable;
        }
      } else if (acq == AcquisitionContext.unknown) {
        rad = RadianceResolution.unknown;
      } else {
        rad = RadianceResolution.notApplicable;
      }

      return WishOutcome(
        featuredStatus: FeaturedStatus.featured,
        acquisitionContext: acq,
        radianceResolution: rad,
        catalogVersion: version,
        resolvedIdentity: identity,
        diagnostic: scheduleDiagnostic,
      );
    }

    return WishOutcome.unknown;
  }

  /// Backward-compatible resolution method mapping to [WishResult].
  static WishResult resolveFiveStarOutcome({
    required Wish wish,
    required GuaranteeState priorState,
    ServerRegion? region,
    String? server,
    String? uid,
  }) {
    final outcome = resolveOutcome(
      wish: wish,
      priorGuarantee: priorState,
      region: region,
      server: server,
      uid: uid,
    );
    switch (outcome.acquisitionContext) {
      case AcquisitionContext.offBannerLoss:
        return WishResult.offBanner;
      case AcquisitionContext.guaranteed:
        return WishResult.guaranteed;
      case AcquisitionContext.nonGuaranteedFeatured:
        return WishResult.featured;
      case AcquisitionContext.notApplicable:
        return WishResult.notApplicable;
      case AcquisitionContext.unknown:
        if (outcome.featuredStatus == FeaturedStatus.featured) {
          return WishResult.featured;
        } else if (outcome.featuredStatus == FeaturedStatus.offBanner) {
          return WishResult.offBanner;
        }
        return WishResult.unknown;
    }
  }
}
