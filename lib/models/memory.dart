import '../l10n/language.dart';
import '../utils/dates.dart';

enum Mood {
  great('🤩', 'Harika'),
  good('😊', 'İyi'),
  calm('😌', 'Sakin'),
  tired('😴', 'Yorgun'),
  sad('😢', 'Üzgün');

  const Mood(this.emoji, this._label);
  final String emoji;
  final String _label;

  String get label => _label.tr;

  static Mood? byName(Object? name) =>
      values.where((m) => m.name == name).firstOrNull;
}

class Memory {
  const Memory({
    this.id = '',
    required this.title,
    required this.text,
    required this.date,
    this.mood,
  });

  /// Henüz kaydedilmemiş anılarda boştur.
  final String id;
  final String title;
  final String text;

  /// Kullanıcının gördüğü tarih metni. Eski kayıtlarda serbest yazılmış olabilir.
  final String date;
  final Mood? mood;

  DateTime? get day => parseDate(date);

  // Alan adları ilk sürümle aynı, böylece eski anılar da açılır.
  factory Memory.fromMap(String id, Map<String, dynamic> map) => Memory(
    id: id,
    title: '${map['name'] ?? ''}',
    text: '${map['mostRecentText'] ?? ''}',
    date: '${map['date'] ?? ''}',
    mood: Mood.byName(map['mood']),
  );

  Map<String, dynamic> toMap() => {
    'name': title,
    'mostRecentText': text,
    'date': date,
    'mood': mood?.name,
  };

  /// Yeniden eskiye; tarihi okunamayanlar sonda.
  static int newestFirst(Memory a, Memory b) {
    final x = a.day, y = b.day;
    if (x == null || y == null) {
      return x == y ? 0 : (x == null ? 1 : -1);
    }
    return y.compareTo(x);
  }
}

/// Önceki yıllarda bugünle aynı gün yaşanan anılar.
List<Memory> onThisDay(List<Memory> memories, DateTime today) =>
    memories.where((m) {
      final d = m.day;
      return d != null &&
          d.year < today.year &&
          d.month == today.month &&
          d.day == today.day;
    }).toList()..sort(Memory.newestFirst);
