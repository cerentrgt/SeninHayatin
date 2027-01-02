import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/language.dart';

/// Bir sonraki hatırlatma anı. Bugün anı yazıldıysa ya da saat geçtiyse yarın.
DateTime nextReminder(DateTime now, TimeOfDay time, {required bool skipToday}) {
  final today = DateTime(now.year, now.month, now.day, time.hour, time.minute);
  return skipToday || !today.isAfter(now)
      ? DateTime(now.year, now.month, now.day + 1, time.hour, time.minute)
      : today;
}

abstract class ReminderScheduler {
  /// Kullanıcı bildirimlere izin vermezse false döner.
  Future<bool> requestPermission();

  /// [first] gününden başlayarak aynı saatte hatırlatır; öncekilerin yerine geçer.
  Future<void> scheduleFrom(DateTime first);
  Future<void> cancel();
}

class NotificationScheduler implements ReminderScheduler {
  /// Eklentinin her gün tekrar eden bildirimi ilk günü atlayamıyor, bu yüzden
  /// günler tek tek kurulur. Uygulama her açıldığında liste yenilenir.
  static const _days = 30;

  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _ready = _init();
  Future<void> _last = Future.value();

  /// Kurma ve iptal üst üste binmesin diye işleri sıraya koyar.
  Future<void> _inOrder(Future<void> Function() job) {
    final run = _last.then((_) => _ready).then((_) => job());
    _last = run.catchError((_) {});
    return run;
  }

  Future<void> _init() async {
    tz_data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // İzin uygulama açılırken değil, hatırlatma açılırken istenir.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    await _ready;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> scheduleFrom(DateTime first) => _inOrder(() async {
    // Android 11 ve öncesinde dakik olmayan bildirim saatlerce gecikebilir, orada
    // dakik kurulur. Yenilerinde dakik alarm ayrı izin ister; izinsiz sapma azdır.
    final exact =
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.canScheduleExactNotifications() ??
        false;
    for (var i = 0; i < _days; i++) {
      await _plugin.zonedSchedule(
        id: i,
        title: 'Bugün nasıldı?'.tr,
        body: 'Aklında kalan küçük bir şeyi yaz, seneye karşına çıksın.'.tr,
        scheduledDate: tz.TZDateTime(
          tz.local,
          first.year,
          first.month,
          first.day + i,
          first.hour,
          first.minute,
        ),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'evening_reminder',
            'Akşam hatırlatması'.tr,
            channelDescription: 'Günlüğünü yazman için günde bir hatırlatma'.tr,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  });

  @override
  Future<void> cancel() => _inOrder(_plugin.cancelAll);
}

/// Hatırlatma saati; kapalıyken null.
class ReminderSetting extends ValueNotifier<TimeOfDay?> {
  ReminderSetting(this._scheduler, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(null);

  static const defaultTime = TimeOfDay(hour: 21, minute: 0);
  static const _key = 'reminderMinutes';

  final ReminderScheduler _scheduler;
  final DateTime Function() _clock;
  bool _writtenToday = false;

  Future<void> load() async {
    final minutes = (await SharedPreferences.getInstance()).getInt(_key);
    value = minutes == null
        ? null
        : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  /// Hatırlatmayı [time] saatine kurar. İzin verilmezse false döner.
  Future<bool> turnOn(TimeOfDay time) async {
    if (!await _scheduler.requestPermission()) return false;
    await _schedule(time);
    await (await SharedPreferences.getInstance()).setInt(
      _key,
      time.hour * 60 + time.minute,
    );
    value = time;
    return true;
  }

  Future<void> turnOff() async {
    await _scheduler.cancel();
    await (await SharedPreferences.getInstance()).remove(_key);
    value = null;
  }

  /// Anılar değiştikçe çağrılır: bugün yazıldıysa bu akşam rahatsız edilmez.
  Future<void> refresh({required bool writtenToday}) async {
    _writtenToday = writtenToday;
    final time = value;
    if (time == null) return;
    try {
      await _schedule(time);
    } catch (e) {
      debugPrint('Hatırlatma güncellenemedi: $e');
    }
  }

  /// Çıkış yapılınca bildirimi durdurur; seçilen saat bir sonraki girişe kalır.
  Future<void> pause() async {
    try {
      await _scheduler.cancel();
    } catch (e) {
      debugPrint('Hatırlatma durdurulamadı: $e');
    }
  }

  Future<void> _schedule(TimeOfDay time) => _scheduler.scheduleFrom(
    nextReminder(_clock(), time, skipToday: _writtenToday),
  );
}
