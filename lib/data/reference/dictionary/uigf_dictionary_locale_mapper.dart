/// Explicit locale mapper for UIGF API dictionary resources.
///
/// UIGF API documents 13 item dictionary languages:
/// chs, cht, de, en, es, fr, id, jp, kr, pt, ru, th, vi
///
/// IMPORTANT: Locales such as it-it (Italian) and tr-tr (Turkish) are valid
/// in Genshin Impact but currently have NO documented UIGF dictionary endpoint.
/// They must return null (mapped to unsupportedLocale/unknown), NEVER falling
/// back to English.
class UigfDictionaryLocaleMapper {
  UigfDictionaryLocaleMapper._();

  /// The 13 canonical UIGF dictionary language codes.
  static const Set<String> supportedDictionaryLanguages = {
    'chs',
    'cht',
    'de',
    'en',
    'es',
    'fr',
    'id',
    'jp',
    'kr',
    'pt',
    'ru',
    'th',
    'vi',
  };

  /// Explicit mapping from arbitrary locale codes to the 13 UIGF dictionary language codes.
  static const Map<String, String> _localeToDictionaryLang = {
    // Simplified Chinese
    'zh-cn': 'chs',
    'zh-sg': 'chs',
    'zh_cn': 'chs',
    'zh_sg': 'chs',
    'chs': 'chs',
    'zh': 'chs',

    // Traditional Chinese
    'zh-tw': 'cht',
    'zh-hk': 'cht',
    'zh-mo': 'cht',
    'zh_tw': 'cht',
    'zh_hk': 'cht',
    'zh_mo': 'cht',
    'cht': 'cht',

    // English
    'en-us': 'en',
    'en-gb': 'en',
    'en-au': 'en',
    'en-ca': 'en',
    'en_us': 'en',
    'en_gb': 'en',
    'en': 'en',

    // Spanish
    'es-es': 'es',
    'es-419': 'es',
    'es-mx': 'es',
    'es_es': 'es',
    'es_419': 'es',
    'es': 'es',

    // Japanese
    'ja-jp': 'jp',
    'ja_jp': 'jp',
    'ja': 'jp',
    'jp': 'jp',

    // Korean
    'ko-kr': 'kr',
    'ko_kr': 'kr',
    'ko': 'kr',
    'kr': 'kr',

    // German
    'de-de': 'de',
    'de-at': 'de',
    'de-ch': 'de',
    'de_de': 'de',
    'de': 'de',

    // French
    'fr-fr': 'fr',
    'fr-ca': 'fr',
    'fr_fr': 'fr',
    'fr': 'fr',

    // Indonesian
    'id-id': 'id',
    'id_id': 'id',
    'id': 'id',

    // Portuguese
    'pt-pt': 'pt',
    'pt-br': 'pt',
    'pt_pt': 'pt',
    'pt_br': 'pt',
    'pt': 'pt',

    // Russian
    'ru-ru': 'ru',
    'ru_ru': 'ru',
    'ru': 'ru',

    // Thai
    'th-th': 'th',
    'th_th': 'th',
    'th': 'th',

    // Vietnamese
    'vi-vn': 'vi',
    'vi_vn': 'vi',
    'vi': 'vi',
  };

  /// Maps an incoming locale string (e.g. 'es-es', 'en-us', 'es', 'zh-cn')
  /// to its corresponding UIGF API dictionary language code.
  ///
  /// Returns `null` for unsupported locales (including 'it-it', 'it', 'tr-tr', 'tr')
  /// or unparseable input.
  static String? toDictionaryLang(String? rawLocale) {
    if (rawLocale == null) return null;
    final clean = rawLocale.trim().toLowerCase();
    if (clean.isEmpty) return null;

    if (supportedDictionaryLanguages.contains(clean)) {
      return clean;
    }

    return _localeToDictionaryLang[clean];
  }

  /// Returns whether a given locale has a supported UIGF dictionary endpoint.
  static bool isSupported(String? rawLocale) {
    return toDictionaryLang(rawLocale) != null;
  }
}
