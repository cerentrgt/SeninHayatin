import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_notebook/models/memory.dart';
import 'package:memory_notebook/screens/calendar_screen.dart';
import 'package:memory_notebook/services/app_scope.dart';
import 'package:memory_notebook/theme.dart';

import 'fakes.dart';

void main() {
  const memories = [
    Memory(
      id: '1',
      title: 'İlk kar',
      text: '',
      date: '30.12.2026',
      mood: Mood.great,
    ),
    Memory(id: '2', title: 'Sinema', text: '', date: '12.12.2026'),
    Memory(id: '3', title: 'Yemek', text: '', date: '12.12.2026'),
    Memory(id: '4', title: 'Köy', text: '', date: 'yaz tatili'),
  ];

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppScope(
        services: fakeServices(user: testUser, memories: memories),
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: CalendarScreen(now: DateTime(2027, 1, 2)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  IconButton next(WidgetTester tester) => tester.widget<IconButton>(
    find.ancestor(
      of: find.byIcon(Icons.chevron_right),
      matching: find.byType(IconButton),
    ),
  );

  testWidgets('önceki aya gidilir, gelecek aya gidilmez', (tester) async {
    await open(tester);
    expect(find.text('Ocak 2027'), findsOneWidget);
    expect(find.textContaining('Bu ay anı yok'), findsOneWidget);
    expect(next(tester).onPressed, isNull);

    await tester.tap(find.byTooltip('Önceki ay'));
    await tester.pumpAndSettle();
    expect(find.text('Aralık 2026'), findsOneWidget);
    expect(find.text('Bu ay 3 anı'), findsOneWidget);
    expect(find.text('31'), findsOneWidget);
    expect(next(tester).onPressed, isNotNull);

    await tester.fling(find.text('Aralık 2026'), const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Ocak 2027'), findsOneWidget);
  });

  testWidgets('dokununca günün anısı açılır, birden çoksa seçtirir', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Önceki ay'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30'));
    await tester.pumpAndSettle();
    expect(find.text('İlk kar'), findsOneWidget);
    await tester.tap(find.byType(BackButtonIcon));
    await tester.pumpAndSettle();

    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yemek'));
    await tester.pumpAndSettle();
    expect(find.text('12 Aralık 2026, Cumartesi'), findsOneWidget);
  });

  testWidgets(
    'boş güne dokununca o tarihe anı yazılır, gelecek gün kapalıdır',
    (tester) async {
      await open(tester);
      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();
      expect(find.text('Yeni anı'), findsNothing);
      await tester.tap(find.text('1').first);
      await tester.pumpAndSettle();
      expect(find.text('Yeni anı'), findsOneWidget);
      expect(find.text('1 Ocak 2027, Cuma'), findsOneWidget);
    },
  );
}
