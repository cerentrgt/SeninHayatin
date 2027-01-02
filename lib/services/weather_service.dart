import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';
import '../l10n/language.dart';

class Weather {
  const Weather({
    required this.temperature,
    required this.code,
    required this.isDay,
  });

  final int temperature;

  /// WMO hava durumu kodu.
  final int code;
  final bool isDay;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      // Sıcaklık tam sayı da gelebilir, ondalıklı da.
      temperature: (current['temperature_2m'] as num).round(),
      code: (current['weather_code'] as num).toInt(),
      isDay: current['is_day'] == 1,
    );
  }

  String get label => _kind.tr;

  String get _kind => switch (code) {
    0 => 'Açık hava',
    1 || 2 => 'Az bulutlu',
    3 => 'Bulutlu',
    45 || 48 => 'Sisli',
    >= 51 && <= 67 || >= 80 && <= 82 => 'Yağmurlu',
    >= 71 && <= 77 || 85 || 86 => 'Karlı',
    >= 95 => 'Fırtınalı',
    _ => 'Bulutlu',
  };

  IconData get icon => switch (_kind) {
    'Açık hava' => isDay ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
    'Yağmurlu' => Icons.water_drop_outlined,
    'Karlı' => Icons.ac_unit,
    'Fırtınalı' => Icons.thunderstorm_outlined,
    'Sisli' => Icons.foggy,
    _ => Icons.cloud_outlined,
  };
}

/// Kullanıcıya gösterilebilecek hava durumu hatası.
class WeatherFailure implements Exception {
  const WeatherFailure(this.message);
  final String message;
}

abstract class WeatherService {
  /// [askPermission] false ise ve izin yoksa sormadan null döner.
  Future<Weather?> load({required bool askPermission});
}

/// Anahtar istemeyen Open-Meteo servisini kullanır.
class OpenMeteoService implements WeatherService {
  final _location = Location();

  static bool _granted(PermissionStatus s) =>
      s == PermissionStatus.granted || s == PermissionStatus.grantedLimited;

  @override
  Future<Weather?> load({required bool askPermission}) async {
    try {
      var permission = await _location.hasPermission();
      if (!_granted(permission)) {
        if (!askPermission) return null;
        permission = await _location.requestPermission();
        if (!_granted(permission)) {
          throw WeatherFailure(
            'Hava durumu için konum izni gerekiyor. Telefonun ayarlarından açabilirsin.'
                .tr,
          );
        }
      }
      if (!await _location.serviceEnabled()) {
        if (!askPermission) return null;
        if (!await _location.requestService()) {
          throw WeatherFailure('Konum kapalı. Açıp tekrar dene.'.tr);
        }
      }
      final place = await _location.getLocation().timeout(
        const Duration(seconds: 15),
      );
      final response = await http
          .get(
            Uri.https('api.open-meteo.com', '/v1/forecast', {
              // Hava durumu için ilçe düzeyinde konum yeterli.
              'latitude': place.latitude!.toStringAsFixed(1),
              'longitude': place.longitude!.toStringAsFixed(1),
              'current': 'temperature_2m,weather_code,is_day',
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw StateError('HTTP ${response.statusCode}');
      }
      return Weather.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } on WeatherFailure {
      rethrow;
    } catch (e) {
      debugPrint('Hava durumu hatası: $e');
      throw WeatherFailure(
        'Hava durumu alınamadı. İnternetini ve konumunu kontrol et.'.tr,
      );
    }
  }
}
