/// Standardized language tags for UIGF v4.2 Genshin Impact support.
/// Uniformed Interchangeable GachaLog Format standard.
class UigfLocaleMapper {
  UigfLocaleMapper._();

  static const Set<String> supportedUigfLocales = {
    'de-de',
    'en-us',
    'es-es',
    'fr-fr',
    'id-id',
    'it-it',
    'ja-jp',
    'ko-kr',
    'pt-pt',
    'ru-ru',
    'th-th',
    'tr-tr',
    'vi-vn',
    'zh-cn',
    'zh-tw',
  };

  /// Normalizes incoming language codes (e.g. "es", "en", "zh-cn", "ja")
  /// to the canonical UIGF 4.2 tag.
  static String normalizeToUigf(String? rawLang) {
    if (rawLang == null || rawLang.trim().isEmpty) {
      return 'en-us';
    }
    final clean = rawLang.trim().toLowerCase().replaceAll('_', '-');

    if (supportedUigfLocales.contains(clean)) {
      return clean;
    }

    // Common abbreviations
    switch (clean) {
      case 'es':
        return 'es-es';
      case 'en':
        return 'en-us';
      case 'de':
        return 'de-de';
      case 'fr':
        return 'fr-fr';
      case 'id':
        return 'id-id';
      case 'it':
        return 'it-it';
      case 'ja':
      case 'jp':
        return 'ja-jp';
      case 'ko':
      case 'kr':
        return 'ko-kr';
      case 'pt':
        return 'pt-pt';
      case 'ru':
        return 'ru-ru';
      case 'th':
        return 'th-th';
      case 'tr':
        return 'tr-tr';
      case 'vi':
      case 'vn':
        return 'vi-vn';
      case 'zh':
      case 'chs':
        return 'zh-cn';
      case 'cht':
        return 'zh-tw';
      default:
        return 'en-us';
    }
  }

  /// Returns user-friendly display name for the locale.
  static String getDisplayName(String? rawLang) {
    final code = normalizeToUigf(rawLang);
    switch (code) {
      case 'es-es':
        return 'Español (es-es)';
      case 'en-us':
        return 'English (en-us)';
      case 'zh-cn':
        return '简体中文 (zh-cn)';
      case 'zh-tw':
        return '繁體中文 (zh-tw)';
      case 'ja-jp':
        return '日本語 (ja-jp)';
      case 'ko-kr':
        return '한국어 (ko-kr)';
      case 'ru-ru':
        return 'Русский (ru-ru)';
      case 'de-de':
        return 'Deutsch (de-de)';
      case 'fr-fr':
        return 'Français (fr-fr)';
      case 'pt-pt':
        return 'Português (pt-pt)';
      case 'id-id':
        return 'Bahasa Indonesia (id-id)';
      case 'it-it':
        return 'Italiano (it-it)';
      case 'th-th':
        return 'ไทย (th-th)';
      case 'tr-tr':
        return 'Türkçe (tr-tr)';
      case 'vi-vn':
        return 'Tiếng Việt (vi-vn)';
      default:
        return code;
    }
  }
}
