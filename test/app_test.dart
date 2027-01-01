import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_notebook/main.dart';
import 'package:memory_notebook/models/dream.dart';
import 'package:memory_notebook/models/memory.dart';
import 'package:memory_notebook/models/note.dart';
import 'package:memory_notebook/services/app_scope.dart';

import 'fakes.dart';

Future<void> start(WidgetTester tester, AppServices services) async {
  // Dar bir telefon: taşan yazılar testi düşürür.
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MemoryNotebookApp(services: services));
  await tester.pumpAndSettle();
}

Finder field(String label) => find.widgetWithText(TextField, label);

void main() {
  testWidgets('yanlış şifre mesaj gösterir, doğru şifre uygulamayı açar', (
    tester,
  ) async {
    await start(tester, fakeServices());
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pump();
    expect(find.text('E-posta adresini yaz'), findsOneWidget);

    await tester.enterText(field('E-posta'), 'deniz@example.com');
    await tester.enterText(field('Şifre'), 'yanlis');
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.text('E-posta veya şifre yanlış.'), findsOneWidget);

    await tester.enterText(field('Şifre'), 'dogru-sifre');
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Deniz'), findsOneWidget);
    expect(find.text('Bugün nasıldı?'), findsOneWidget);
  });

  testWidgets('kayıtlı e-postayla hesap açınca sebebi yazar', (tester) async {
    await start(tester, fakeServices());
    await tester.tap(find.text('Hesap oluştur'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Adın'), 'Deniz');
    await tester.enterText(field('E-posta'), 'deniz@example.com');
    await tester.enterText(field('Şifre'), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Hesap oluştur'));
    await tester.pumpAndSettle();
    expect(find.textContaining('zaten bir hesap var'), findsOneWidget);
  });

  testWidgets('ruh halinden anı yazılır ve ana sayfada görünür', (
    tester,
  ) async {
    final services = fakeServices(user: testUser);
    await start(tester, services);
    await tester.tap(find.text('😊'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Anına bir başlık ver'), findsOneWidget);

    await tester.enterText(field('Başlık'), 'Sahilde yürüyüş');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Bugünün anısı'), findsOneWidget);
    expect(find.text('Sahilde yürüyüş'), findsOneWidget);
    final saved = (services.memories as FakeRepository<Memory>).items.single;
    expect(saved.mood, Mood.good);
  });

  testWidgets('kaydedilmemiş yazı varken çıkmadan önce sorar', (tester) async {
    await start(tester, fakeServices(user: testUser));
    await tester.tap(find.text('Notlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not al'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Süt al');
    await tester.tap(find.byType(BackButtonIcon));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yazmaya devam et'));
    await tester.pumpAndSettle();
    expect(find.text('Süt al'), findsOneWidget);
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Süt al'), findsOneWidget);
    expect(find.text('Notlarında ara'), findsOneWidget);
  });

  testWidgets('kayıt başarısızsa yazılanlar kaybolmaz', (tester) async {
    final services = fakeServices(user: testUser);
    (services.dreams as FakeRepository<Dream>).fails = true;
    await start(tester, services);
    await tester.tap(find.text('Hayaller'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hayal ekle').last);
    await tester.pumpAndSettle();
    await tester.enterText(field('Hayalin ne?'), 'Kapadokya');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kaydedilemedi'), findsOneWidget);
    expect(find.text('Kapadokya'), findsOneWidget);
  });

  testWidgets('hayal yıldızla gerçekleşir, not silinir', (tester) async {
    final services = fakeServices(
      user: testUser,
      dreams: const [Dream(id: 'd', text: 'Kitap yazmak')],
      notes: const [Note(id: '5', title: 'Eski not', content: '')],
    );
    await start(tester, services);
    await tester.tap(find.text('Hayaller'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Gerçekleşti olarak işaretle').last);
    await tester.pumpAndSettle();
    expect(
      (services.dreams as FakeRepository<Dream>).items.single.isDone,
      true,
    );

    await tester.tap(find.text('Notlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eski not'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Aklında kalmasın'), findsOneWidget);
  });

  testWidgets('konum izni yoksa hava durumu açıklama gösterir, çıkış çalışır', (
    tester,
  ) async {
    await start(tester, fakeServices(user: testUser));
    await tester.tap(find.text('Hava durumunu göster'));
    await tester.pumpAndSettle();
    expect(find.textContaining('konum izni gerekiyor'), findsOneWidget);
    // Uyarı birkaç saniye sonra kaybolur; o zamana kadar ekranın altını kapatır.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('konum izni gerekiyor'), findsNothing);

    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Çıkış yap'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Senin\nHayatın'), findsOneWidget);
  });
}
