/// Türkçe büyük/küçük harf farkını yok sayarak arama yapar.
bool matches(String query, Iterable<String> fields) {
  final q = _fold(query.trim());
  return q.isEmpty || fields.any((f) => _fold(f).contains(q));
}

String _fold(String s) => s
    .replaceAll('İ', 'i')
    .replaceAll('I', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i');
