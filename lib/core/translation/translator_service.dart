import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslatorService {
  static final Map<String, OnDeviceTranslator> _cache = {};
  static final _manager = OnDeviceTranslatorModelManager();

  // ── public API ──────────────────────────────────────────────────────────

  static Future<String> translate(
      String text, String fromCode, String toCode) async {
    if (fromCode == toCode) return text;

    final src = _lang(fromCode);
    final tgt = _lang(toCode);
    if (src == null || tgt == null) throw UnsupportedLanguageException(fromCode);

    final key = '$fromCode→$toCode';
    _cache[key] ??= OnDeviceTranslator(
        sourceLanguage: src, targetLanguage: tgt);

    return await _cache[key]!.translateText(text);
  }

  static Future<bool> isDownloaded(String code) async {
    final lang = _lang(code);
    if (lang == null) return false;
    return _manager.isModelDownloaded(lang.bcpCode);
  }

  static Future<void> downloadModel(String code,
      {bool wifiOnly = false}) async {
    final lang = _lang(code);
    if (lang == null) return;
    await _manager.downloadModel(lang.bcpCode, isWifiRequired: wifiOnly);
  }

  static Future<void> deleteModel(String code) async {
    final lang = _lang(code);
    if (lang == null) return;
    // Evict cached translators that use this language
    _cache.removeWhere((k, v) {
      if (k.contains(code)) { v.close(); return true; }
      return false;
    });
    await _manager.deleteModel(lang.bcpCode);
  }

  static Future<void> disposeAll() async {
    for (final t in _cache.values) {
      await t.close();
    }
    _cache.clear();
  }

  // ── language code → TranslateLanguage ──────────────────────────────────

  static TranslateLanguage? _lang(String code) => _map[code];

  static const _map = <String, TranslateLanguage>{
    'af': TranslateLanguage.afrikaans,
    'sq': TranslateLanguage.albanian,
    'ar': TranslateLanguage.arabic,
    'bn': TranslateLanguage.bengali,
    'zh': TranslateLanguage.chinese,
    'cs': TranslateLanguage.czech,
    'da': TranslateLanguage.danish,
    'nl': TranslateLanguage.dutch,
    'en': TranslateLanguage.english,
    'fi': TranslateLanguage.finnish,
    'fr': TranslateLanguage.french,
    'de': TranslateLanguage.german,
    'hi': TranslateLanguage.hindi,
    'hu': TranslateLanguage.hungarian,
    'id': TranslateLanguage.indonesian,
    'it': TranslateLanguage.italian,
    'ja': TranslateLanguage.japanese,
    'ko': TranslateLanguage.korean,
    'ms': TranslateLanguage.malay,
    'nb': TranslateLanguage.norwegian,
    'pl': TranslateLanguage.polish,
    'pt': TranslateLanguage.portuguese,
    'ro': TranslateLanguage.romanian,
    'ru': TranslateLanguage.russian,
    'es': TranslateLanguage.spanish,
    'sv': TranslateLanguage.swedish,
    'th': TranslateLanguage.thai,
    'tr': TranslateLanguage.turkish,
    'uk': TranslateLanguage.ukrainian,
    'vi': TranslateLanguage.vietnamese,
  };
}

class UnsupportedLanguageException implements Exception {
  final String code;
  const UnsupportedLanguageException(this.code);
  @override
  String toString() => 'Language not supported: $code';
}
