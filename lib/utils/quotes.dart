import '../l10n/language.dart';

const _quotes = [
  'Gelecek, hayallerinin peşini bırakmayanlarındır.',
  'Hayallerinin son kullanma tarihi yok. Derin bir nefes al ve yeniden dene.',
  'Hayalinin peşinden gitmeye başladığın an, her şey anlam kazanır.',
  'Hayatın senin için önemli. Onu doyasıya yaşa.',
  'Bugünün küçük anı, yarının en güzel hatırası olabilir.',
  'Yavaş gitmek de yol almaktır.',
  'Bugün kendine de bir iyilik yap.',
  'Her gün güzel olmayabilir, ama her günde güzel bir şey vardır.',
  'Yazdığın her satır, ileride kendine bıraktığın bir mektup.',
  'Başlamak için mükemmel günü bekleme.',
];

/// Aynı gün içinde hep aynı sözü verir.
String quoteOf(DateTime day) =>
    _quotes[DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay %
            _quotes.length]
        .tr;
