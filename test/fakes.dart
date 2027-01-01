import 'dart:async';

import 'package:memory_notebook/models/dream.dart';
import 'package:memory_notebook/models/memory.dart';
import 'package:memory_notebook/models/note.dart';
import 'package:memory_notebook/services/app_scope.dart';
import 'package:memory_notebook/services/auth_service.dart';
import 'package:memory_notebook/services/reminder_service.dart';
import 'package:memory_notebook/services/repository.dart';
import 'package:memory_notebook/services/weather_service.dart';

class FakeRepository<T> implements Repository<T> {
  FakeRepository(this.items, this.idOf, this.compare);

  List<T> items;
  final String Function(T) idOf;
  final int Function(T, T) compare;
  bool fails = false;
  final _changes = StreamController<void>.broadcast(sync: true);

  List<T> get _sorted => [...items]..sort(compare);

  @override
  Stream<List<T>> watchAll() {
    late final StreamController<List<T>> controller;
    controller = StreamController(
      onListen: () {
        controller.add(_sorted);
        _changes.stream.listen((_) => controller.add(_sorted));
      },
    );
    return controller.stream;
  }

  @override
  Future<void> save(T item) async {
    if (fails) throw StateError('kaydedilemedi');
    items = [
      ...items.where((i) => idOf(i).isEmpty || idOf(i) != idOf(item)),
      item,
    ];
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    items = items.where((i) => idOf(i) != id).toList();
    _changes.add(null);
  }
}

class FakeAuth implements AuthService {
  FakeAuth([this.currentUser]);

  @override
  AppUser? currentUser;
  final _users = StreamController<AppUser?>.broadcast();

  void _set(AppUser? user) => _users.add(currentUser = user);

  @override
  Stream<AppUser?> get userChanges => _users.stream;

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'dogru-sifre') {
      throw AuthFailure(authErrorMessage('invalid-credential'));
    }
    _set(AppUser(uid: '1', name: 'Deniz Ak', email: email));
  }

  @override
  Future<void> register(String name, String email, String password) async =>
      throw AuthFailure(authErrorMessage('email-already-in-use'));

  @override
  Future<void> sendPasswordReset(String email) async {}
  @override
  Future<void> updateName(String name) async => _set(
    AppUser(uid: currentUser!.uid, name: name, email: currentUser!.email),
  );
  @override
  Future<void> signOut() async => _set(null);
}

class FakeWeather implements WeatherService {
  FakeWeather([this.weather]);
  final Weather? weather;

  @override
  Future<Weather?> load({required bool askPermission}) async {
    if (weather == null && askPermission) {
      throw const WeatherFailure('Hava durumu için konum izni gerekiyor.');
    }
    return weather;
  }
}

AppServices fakeServices({
  AppUser? user,
  List<Memory> memories = const [],
  List<Dream> dreams = const [],
  List<Note> notes = const [],
  Weather? weather,
  FakeScheduler? scheduler,
}) => AppServices(
  auth: FakeAuth(user),
  memories: FakeRepository(memories, (m) => m.id, Memory.newestFirst),
  dreams: FakeRepository(dreams, (d) => d.id, Dream.byProgress),
  notes: FakeRepository(notes, (n) => n.id, (a, b) => 0),
  weather: FakeWeather(weather),
  theme: ThemeSetting(),
  reminder: ReminderSetting(scheduler ?? FakeScheduler()),
);

const testUser = AppUser(
  uid: '1',
  name: 'Deniz Ak',
  email: 'deniz@example.com',
);

class FakeScheduler implements ReminderScheduler {
  FakeScheduler({this.allowed = true});

  final bool allowed;

  /// Kurulu hatırlatmanın ilk anı; kurulu değilse null.
  DateTime? first;

  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<void> scheduleFrom(DateTime first) async => this.first = first;
  @override
  Future<void> cancel() async => first = null;
}
