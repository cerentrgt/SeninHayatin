import 'package:flutter/material.dart' show Icons;
import 'package:flutter_test/flutter_test.dart' hide matches;
import 'package:memory_notebook/models/dream.dart';
import 'package:memory_notebook/models/memory.dart';
import 'package:memory_notebook/screens/dreams_screen.dart';
import 'package:memory_notebook/services/weather_service.dart';
import 'package:memory_notebook/utils/dates.dart';
import 'package:memory_notebook/utils/text.dart';

Memory memory(String date) => Memory(title: date, text: '', date: date);

void main() {
  test('elle yazılmış eski tarihler okunur', () {
    for (final text in ['26.08.2022', '26/8/2022', '26-08-22', ' 26 8 2022 ']) {
      expect(parseDate(text), DateTime(2022, 8, 26), reason: text);
    }
    for (final text in [null, '', 'dün', '31.02.2022', '2022']) {
      expect(parseDate(text), isNull, reason: '$text');
    }
    expect(formatDate(DateTime(2024, 3, 5)), '05.03.2024');
    expect(longDate(DateTime(2024, 3, 5)), '5 Mart 2024');
  });

  test('ilk sürümün kaydı açılır ve aynı alan adlarıyla kaydedilir', () {
    final old = Memory.fromMap('a', {
      'name': 'Deniz',
      'mostRecentText': 'Yüzdük',
      'date': '1/7/2022',
      'image': 'https://example.com/a.jpg',
    });
    expect(old.day, DateTime(2022, 7));
    expect(old.mood, isNull);
    expect(old.toMap(), {
      'name': 'Deniz',
      'mostRecentText': 'Yüzdük',
      'date': '1/7/2022',
      'mood': null,
    });
    expect(Dream.fromMap('b', {'status': 'Uçmak', 'image': ''}).isDone, false);
  });

  test('anılar yeniden eskiye sıralanır, tarihsizler sona kalır', () {
    final list = ['dün', '01.01.2020', '01.01.2024'].map(memory).toList()
      ..sort(Memory.newestFirst);
    expect(list.map((m) => m.date), ['01.01.2024', '01.01.2020', 'dün']);
  });

  test('geçmişte bugün, yalnızca önceki yılların aynı gününü verir', () {
    final found = onThisDay(
      [
        '05.03.2024',
        '05.03.2022',
        '05.03.2025',
        '06.03.2024',
      ].map(memory).toList(),
      DateTime(2025, 3, 5, 14),
    );
    expect(found.map((m) => m.date), ['05.03.2024', '05.03.2022']);
  });

  test('hayaller: yakın hedef önce, gerçekleşenler sonda', () {
    final list = [
      Dream(text: 'bitti', doneOn: DateTime(2024)),
      const Dream(text: 'tarihsiz'),
      Dream(text: 'uzak', target: DateTime(2030)),
      Dream(text: 'yakın', target: DateTime(2026)),
    ]..sort(Dream.byProgress);
    expect(list.map((d) => d.text), ['yakın', 'uzak', 'tarihsiz', 'bitti']);
    expect(
      timeLeft(DateTime(2026, 1, 11), DateTime(2026, 1, 1, 23)),
      '10 gün kaldı',
    );
  });

  test('arama Türkçe harfleri ayırt etmez', () {
    expect(matches('istanbul', ['İSTANBUL gezisi']), true);
    expect(matches('ILIK', ['ılık bir gün']), true);
    expect(matches('ankara', ['İstanbul']), false);
  });

  test('hava durumu tam sayı sıcaklıkla da çalışır ve karı tanır', () {
    Weather parse(num t, int code) => Weather.fromJson({
      'current': {'temperature_2m': t, 'weather_code': code, 'is_day': 1},
    });
    expect(parse(20, 0).temperature, 20);
    expect(parse(-0.6, 73).temperature, -1);
    expect(parse(-0.6, 73).label, 'Karlı');
    expect(parse(5, 61).label, 'Yağmurlu');
    expect(parse(5, 0).icon, Icons.wb_sunny_outlined);
  });
}
