import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/core/services/weather_service.dart';

/// Checks the local seven-day forecast against a farmer's alert preferences.
class WeatherAlertService {
  WeatherAlertService._();

  static const _enabledKey = 'weather_alerts_enabled';
  static const _rainKey = 'weather_alert_heavy_rain';
  static const _stormKey = 'weather_alert_storms';
  static const _heatKey = 'weather_alert_extreme_heat';
  static const _rainThresholdKey = 'weather_alert_rain_threshold';
  static const _heatThresholdKey = 'weather_alert_heat_threshold';
  static const _lastAlertKey = 'weather_alert_last_signature';
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Map<String, dynamic> get preferences => {
        'enabled': OfflineStorage.getUserPref<bool>(_enabledKey) ?? false,
        'heavyRain': OfflineStorage.getUserPref<bool>(_rainKey) ?? true,
        'storms': OfflineStorage.getUserPref<bool>(_stormKey) ?? true,
        'extremeHeat': OfflineStorage.getUserPref<bool>(_heatKey) ?? true,
        'rainThreshold':
            OfflineStorage.getUserPref<double>(_rainThresholdKey) ?? 20.0,
        'heatThreshold':
            OfflineStorage.getUserPref<double>(_heatThresholdKey) ?? 35.0,
      };

  static Future<void> savePreferences(Map<String, dynamic> values) async {
    await OfflineStorage.setUserPref(_enabledKey, values['enabled']);
    await OfflineStorage.setUserPref(_rainKey, values['heavyRain']);
    await OfflineStorage.setUserPref(_stormKey, values['storms']);
    await OfflineStorage.setUserPref(_heatKey, values['extremeHeat']);
    await OfflineStorage.setUserPref(
      _rainThresholdKey,
      (values['rainThreshold'] as num).toDouble(),
    );
    await OfflineStorage.setUserPref(
      _heatThresholdKey,
      (values['heatThreshold'] as num).toDouble(),
    );
  }

  /// Returns forecast warnings and delivers a device notification when possible.
  static Future<List<String>> checkForecast({bool forceRefresh = true}) async {
    final settings = preferences;
    if (settings['enabled'] != true) return const [];

    final forecast = await WeatherService.instance.getWeatherForecast(
      forceRefresh: forceRefresh,
    );
    final days = (forecast['daily'] as List?)
            ?.whereType<Map>()
            .map((day) => Map<String, dynamic>.from(day))
            .toList() ??
        <Map<String, dynamic>>[];
    final warnings = <String>[];
    for (final day in days) {
      final date = day['date']?.toString() ?? 'Upcoming';
      final code = (day['weather_code'] as num?)?.toInt() ?? 0;
      final rain = (day['precipitation'] as num?)?.toDouble() ?? 0;
      final maxTemp = (day['temp_max'] as num?)?.toDouble() ?? 0;
      if (settings['heavyRain'] == true &&
          rain >= (settings['rainThreshold'] as num).toDouble()) {
        warnings.add('Heavy rain forecast on $date (${rain.toStringAsFixed(0)} mm).');
      }
      if (settings['storms'] == true && code >= 95) {
        warnings.add('Thunderstorms forecast on $date.');
      }
      if (settings['extremeHeat'] == true &&
          maxTemp >= (settings['heatThreshold'] as num).toDouble()) {
        warnings.add('Extreme heat forecast on $date (${maxTemp.toStringAsFixed(0)}°C).');
      }
    }

    if (warnings.isNotEmpty) await _notifyIfNew(warnings);
    return warnings;
  }

  static Future<void> _notifyIfNew(List<String> warnings) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final signature = '$today|${warnings.join('|')}';
    if (OfflineStorage.getUserPref<String>(_lastAlertKey) == signature) return;
    await OfflineStorage.setUserPref(_lastAlertKey, signature);
    if (kIsWeb) return;
    try {
      if (!_initialized) {
        await _notifications.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: DarwinInitializationSettings(),
            macOS: DarwinInitializationSettings(),
          ),
        );
        if (defaultTargetPlatform == TargetPlatform.android) {
          await _notifications
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission();
        }
        _initialized = true;
      }
      await _notifications.show(
        id: 8012,
        title: 'Weather alert',
        body: warnings.take(2).join(' '),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'weather_alerts',
            'Weather alerts',
            channelDescription: 'Severe weather forecast alerts',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
          macOS: DarwinNotificationDetails(),
        ),
      );
    } catch (error) {
      debugPrint('[WeatherAlertService] Could not show notification: $error');
    }
  }
}
