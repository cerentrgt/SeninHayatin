import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_notebook/main.dart';
import 'package:memory_notebook/models/memory.dart';
import 'package:memory_notebook/services/reminder_service.dart';
import 'package:memory_notebook/utils/dates.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  const nine = TimeOfDay(hour: 21, minute: 0);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('saat gelmediyse bu akşam, geçtiyse ya da bugün yazıldıysa yarın', () {
    final noon = DateTime(2026, 12, 31, 12);
    expect(
      nextReminder(noon, nine, skipToday: false),
      DateTime(2026, 12, 31, 21),
    );
    expect(nextReminder(noon, nine, skipToday: true), DateTime(2027, 1, 1, 21));
    expect(
      nextReminder(DateTime(2026, 12, 31, 21), nine, skipToday: false),
      DateTime(2027, 1, 1, 21),
    );
  });

  test('bugün anı yazılınca bu akşam atlanır, silinince geri gelir', () async {
    final scheduler = FakeScheduler();
    final reminder = ReminderSetting(
      scheduler,
      clock: () => DateTime(2027, 1, 1, 12),
    );
    await reminder.refresh(writtenToday: false);
    expect(scheduler.first, isNull, reason: 'kapalıyken kurulmaz');

    await reminder.turnOn(nine);
    expect(scheduler.first, DateTime(2027, 1, 1, 21));
    await reminder.refresh(writtenToday: true);
    expect(scheduler.first, DateTime(2027, 1, 2, 21));
    await reminder.refresh(writtenToday: false);
    expect(scheduler.first, DateTime(2027, 1, 1, 21));

    final reopened = ReminderSetting(scheduler);
    await reopened.load();
    expect(reopened.value, nine);
    await reopened.turnOff();
    expect(scheduler.first, isNull);
  });

  Future<void> openProfile(WidgetTester tester, FakeScheduler scheduler) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final services = fakeServices(
      user: testUser,
      scheduler: scheduler,
      memories: [
        Memory(
          id: '1',
          title: 'Bugün',
          text: '',
          date: formatDate(DateTime.now()),
        ),
      ],
    );
    await tester.pumpWidget(MemoryNotebookApp(services: services));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
  }

  testWidgets('profilden açılır, bugün yazıldığı için yarına kurulur', (
    tester,
  ) async {
    final scheduler = FakeScheduler();
    await openProfile(tester, scheduler);
    expect(find.text('Her gün 21:00'), findsOneWidget);
    final now = DateTime.now();
    expect(scheduler.first, DateTime(now.year, now.month, now.day + 1, 21));

    await tester.scrollUntilVisible(find.text('Çıkış yap'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    expect(scheduler.first, isNull, reason: 'çıkışta bildirim durur');
  });

  testWidgets('uygulamaya dönünce hatırlatma yeniden hesaplanır', (
    tester,
  ) async {
    final scheduler = FakeScheduler();
    await openProfile(tester, scheduler);
    final planned = scheduler.first;
    scheduler.first = null;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(scheduler.first, planned);
  });

  testWidgets('izin verilmezse kapalı kalır ve nedenini söyler', (
    tester,
  ) async {
    final scheduler = FakeScheduler(allowed: false);
    await openProfile(tester, scheduler);
    expect(find.textContaining('Bildirim izni kapalı'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, false);
    expect(scheduler.first, isNull);
  });
}
