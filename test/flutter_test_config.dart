import 'dart:async';

import 'package:memory_notebook/l10n/language.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Testler, aksini söylemedikçe Türkçe çalışır.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await language.choose(AppLanguage.turkish);
  });
  await testMain();
}
