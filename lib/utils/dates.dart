import '../l10n/language.dart';

const _months = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];
const _weekdays = [
  'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar', //
];

const _shortWeekdays = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];

List<String> get shortWeekdays => [for (final d in _shortWeekdays) d.tr];

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Kayıt biçimi: 05.03.2024
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

/// Ekranda gösterilen biçim: 5 Mart 2024
String longDate(DateTime d) => '${d.day} ${_months[d.month - 1].tr} ${d.year}';

/// Aralık 2026
String monthAndYear(DateTime d) => '${_months[d.month - 1].tr} ${d.year}';

String weekday(DateTime d) => _weekdays[d.weekday - 1].tr;

/// Eski sürümde tarih elle yazılıyordu; 5.3.2022, 5/3/2022 ve 5-3-22 de okunur.
/// Anlaşılmayan ya da takvimde olmayan tarihler için null döner.
DateTime? parseDate(String? text) {
  final match = RegExp(
    r'^\s*(\d{1,2})[./\- ](\d{1,2})[./\- ](\d{4}|\d{2})\s*$',
  ).firstMatch(text ?? '');
  if (match == null) return null;
  final day = int.parse(match[1]!), month = int.parse(match[2]!);
  var year = int.parse(match[3]!);
  if (year < 100) year += 2000;
  final date = DateTime(year, month, day);
  return date.month == month && date.day == day ? date : null;
}
