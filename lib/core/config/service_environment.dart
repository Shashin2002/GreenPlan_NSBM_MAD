/// Share nonempty service settings across the legacy and current AI features.
Map<String, String> serviceEnvironment(Map<String, String> values) {
  String firstValue(List<String> names) {
    for (final name in names) {
      final value = values[name]?.trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  final aiKey = firstValue(['GEMINI_API_KEY', 'API_KEY', 'GOOGLE_API_KEY']);
  final weatherKey = firstValue(['OPENWEATHER_API_KEY', 'apiKeyW']);
  final model = firstValue(['GEMINI_MODEL']);
  return {
    'GEMINI_API_KEY': aiKey,
    'API_KEY': aiKey,
    'GOOGLE_API_KEY': aiKey,
    'OPENWEATHER_API_KEY': weatherKey,
    'apiKeyW': weatherKey,
    // Verified against the Gemini generateContent documentation. A local
    // GEMINI_MODEL still takes precedence for controlled deployments.
    'GEMINI_MODEL': model.isEmpty ? 'gemini-2.5-flash' : model,
  };
}
