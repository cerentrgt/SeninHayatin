import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dream.dart';
import '../models/memory.dart';
import '../models/note.dart';
import 'auth_service.dart';
import 'firestore_repository.dart';
import 'note_repository.dart';
import 'reminder_service.dart';
import 'repository.dart';
import 'weather_service.dart';

/// Açık, koyu ya da telefonla aynı görünüm seçimi.
class ThemeSetting extends ValueNotifier<ThemeMode> {
  ThemeSetting([super.value = ThemeMode.system]);

  static const _key = 'themeMode';

  Future<void> load() async {
    final name = (await SharedPreferences.getInstance()).getString(_key);
    value = ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  Future<void> choose(ThemeMode mode) async {
    value = mode;
    await (await SharedPreferences.getInstance()).setString(_key, mode.name);
  }
}

class AppServices {
  const AppServices({
    required this.auth,
    required this.memories,
    required this.dreams,
    required this.notes,
    required this.weather,
    required this.theme,
    required this.reminder,
  });

  factory AppServices.live() {
    final auth = FirebaseAuthService();
    return AppServices(
      auth: auth,
      memories: FirestoreRepository<Memory>(
        collection: 'Memory',
        fromMap: Memory.fromMap,
        toMap: (m) => m.toMap(),
        idOf: (m) => m.id,
        compare: Memory.newestFirst,
      ),
      dreams: FirestoreRepository<Dream>(
        collection: 'Dreams',
        fromMap: Dream.fromMap,
        toMap: (d) => d.toMap(),
        idOf: (d) => d.id,
        compare: Dream.byProgress,
      ),
      notes: NoteRepository(() => auth.currentUser!.uid),
      weather: OpenMeteoService(),
      theme: ThemeSetting(),
      reminder: ReminderSetting(NotificationScheduler()),
    );
  }

  final AuthService auth;
  final Repository<Memory> memories;
  final Repository<Dream> dreams;
  final Repository<Note> notes;
  final WeatherService weather;
  final ThemeSetting theme;
  final ReminderSetting reminder;
}

/// Servisleri bütün ekranlara ulaştırır: `AppScope.of(context).memories`
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.services;

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
