import '../utils/dates.dart';

class Dream {
  const Dream({this.id = '', required this.text, this.target, this.doneOn});

  final String id;
  final String text;
  final DateTime? target;

  /// Hayalin gerçekleştiği gün; henüz gerçekleşmediyse null.
  final DateTime? doneOn;

  bool get isDone => doneOn != null;

  factory Dream.fromMap(String id, Map<String, dynamic> map) => Dream(
    id: id,
    text: '${map['status'] ?? ''}',
    target: parseDate(map['target'] as String?),
    doneOn: parseDate(map['doneOn'] as String?),
  );

  Map<String, dynamic> toMap() => {
    'status': text,
    'target': target == null ? null : formatDate(target!),
    'doneOn': doneOn == null ? null : formatDate(doneOn!),
  };

  Dream withDone(DateTime? day) =>
      Dream(id: id, text: text, target: target, doneOn: day);

  /// Önce bekleyenler (hedef tarihi yakın olan üstte), sonra gerçekleşenler.
  static int byProgress(Dream a, Dream b) {
    if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
    if (a.isDone) return b.doneOn!.compareTo(a.doneOn!);
    if (a.target == null || b.target == null) {
      return a.target == b.target ? 0 : (a.target == null ? 1 : -1);
    }
    return a.target!.compareTo(b.target!);
  }
}
