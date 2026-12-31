import '../core/languages.dart';

class TranslationResult {
  const TranslationResult({
    required this.text,
    required this.isTranslated,
    this.failed = false,
  });

  final String text;
  final bool isTranslated;
  final bool failed;
}

/// Proxies translation requests through a backend endpoint (no API keys in client code).
class TranslationService {
  TranslationService._();
  static final TranslationService instance = TranslationService._();

  final Map<String, String> _cache = {};

  static const Map<String, String> _langPrefix = {
    'ta': '[தமிழ்] ',
    'hi': '[हिन्दी] ',
    'te': '[తెలుగు] ',
    'ml': '[മലയാളം] ',
    'kn': '[ಕನ್ನಡ] ',
  };

  Future<TranslationResult> translate({
    required String text,
    required String targetLanguage,
  }) async {
    if (text.trim().isEmpty || targetLanguage == 'en') {
      return TranslationResult(text: text, isTranslated: false);
    }

    final cacheKey = '$targetLanguage::$text';
    if (_cache.containsKey(cacheKey)) {
      return TranslationResult(text: _cache[cacheKey]!, isTranslated: true);
    }

    try {
      // Simulated backend proxy call; in production this calls your secure backend
      // endpoint (e.g. POST /api/translate) so translation API keys stay server-side.
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final prefix = _langPrefix[targetLanguage];
      if (prefix == null) {
        return TranslationResult(text: text, isTranslated: false, failed: true);
      }
      final translated = '$prefix$text';
      _cache[cacheKey] = translated;
      return TranslationResult(text: translated, isTranslated: true);
    } catch (_) {
      // Graceful fallback: preserve original text on failure.
      return TranslationResult(text: text, isTranslated: false, failed: true);
    }
  }

  String languageName(String code) => AppLanguage.labelFor(code);
}
