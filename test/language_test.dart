import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_notebook/l10n/en.dart';
import 'package:memory_notebook/l10n/language.dart';
import 'package:memory_notebook/main.dart';
import 'package:memory_notebook/models/dream.dart';
import 'package:memory_notebook/models/memory.dart';
import 'package:memory_notebook/services/reminder_service.dart';
import 'package:memory_notebook/utils/dates.dart';

import 'fakes.dart';

final _turkish = RegExp('[çğıöşüÇĞİÖŞÜ]');

void main() {
  test('koddaki her Türkçe metnin çevirisi var', () {
    final missing = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.contains('l10n'));
    for (final file in files) {
      for (final line in file.readAsLinesSync()) {
        final code = line.trim();
        if (code.startsWith('//') || code.contains('debugPrint(')) continue;
        for (final m in RegExp(r"'((?:[^'\\]|\\.)*)'").allMatches(line)) {
          final text = m[1]!;
          final translated = line.substring(m.end).startsWith('.tr');
          if ((translated || _turkish.hasMatch(text)) &&
              text.length > 1 &&
              !english.containsKey(text)) {
            missing.add('${file.path}: $text');
          }
        }
      }
    }
    // Uygulamanın adı çevrilmez.
    missing.removeWhere((m) => RegExp(r'Senin(\\n| )Hayatın$').hasMatch(m));
    expect(missing, isEmpty);
  });

  test('çevirilerde Türkçe kalmamış, yer tutucular eksiksiz', () {
    final names = RegExp(r'\{(\w+)');
    english.forEach((tr, en) {
      expect(
        _turkish.hasMatch(en.replaceAll('Senin Hayatın', '')),
        false,
        reason: en,
      );
      expect(
        names.allMatches(en).map((m) => m[1]).toSet(),
        names.allMatches(tr).map((m) => m[1]).toSet(),
        reason: tr,
      );
    });
  });

  test('seçim saklanır, seçilmezse telefonun dili izlenir', () async {
    final dispatcher =
        TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
    addTearDown(dispatcher.clearLocaleTestValue);
    await language.choose(AppLanguage.english);
    final reopened = LanguageSetting();
    await reopened.load();
    expect(reopened.current, AppLanguage.english);

    await language.choose(null);
    dispatcher.localeTestValue = const Locale('tr', 'TR');
    expect(language.current, AppLanguage.turkish);
    dispatcher.localeTestValue = const Locale('de', 'DE');
    expect(language.current, AppLanguage.english);
    expect('Bu ay {n} anı'.trWith({'n': 1}), '1 memory this month');
    expect('Bu ay {n} anı'.trWith({'n': 3}), '3 memories this month');
  });

  testWidgets('profilden değişince açık ve arkadaki sayfalar yenilenir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final services = fakeServices(
      user: testUser,
      scheduler: FakeScheduler(),
      memories: [
        Memory(
          id: '1',
          title: 'Walk',
          text: '',
          date: formatDate(DateTime.now()),
          mood: Mood.good,
        ),
      ],
      dreams: [Dream(id: 'd', text: 'Book', target: DateTime(2000))],
    );
    await services.reminder.turnOn(ReminderSetting.defaultTime);
    await tester.pumpWidget(MemoryNotebookApp(services: services));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Evening reminder'), findsOneWidget);

    // Ekranda Türkçe harf kalan yazı olmamalı.
    void expectEnglish(String where) {
      final left = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .where((t) => _turkish.hasMatch(t) && t != 'Türkçe');
      expect(left, isEmpty, reason: where);
    }

    expectEnglish('profil');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Last seven days'), findsOneWidget);
    expectEnglish('bugün');
    await tester.ensureVisible(find.text('Calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('1 memory this month'), findsOneWidget);
    expectEnglish('takvim');
    await tester.pageBack();
    await tester.pumpAndSettle();
    for (final tab in ['Memories', 'Dreams', 'Notes']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expectEnglish(tab);
      await tester.tap(find.byType(FloatingActionButton).hitTestable());
      await tester.pumpAndSettle();
      expectEnglish('$tab düzenleme');
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
