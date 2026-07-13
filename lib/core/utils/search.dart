class Search {
  const Search._();

  static bool matches(String query, Iterable<String?> values) {
    final q = _normalize(query);
    if (q.isEmpty) return true;
    return values.any((value) {
      final normalized = _normalize(value ?? '');
      return normalized.contains(q) || _looseContains(normalized, q);
    });
  }

  static String _normalize(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]+'), '');

  static bool _looseContains(String source, String query) {
    if (query.length < 3 || source.length < query.length) return false;
    var hit = 0;
    for (final codeUnit in query.codeUnits) {
      final index = source.indexOf(String.fromCharCode(codeUnit));
      if (index >= 0) hit++;
    }
    return hit / query.length >= 0.75;
  }
}
