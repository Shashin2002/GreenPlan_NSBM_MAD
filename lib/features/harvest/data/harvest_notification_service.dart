import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../../../l10n/app_localizations.dart';
import '../../../settings/app_settings.dart';
import 'harvest_models.dart';

class HarvestNotificationService {
  HarvestNotificationService._();

  static final HarvestNotificationService instance =
      HarvestNotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;

  Future<void> _initialize() => _initialization ??= _initializeOnce();

  Future<void> _initializeOnce() async {
    timezone_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
      ),
    );
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  int _notificationId(String id) => id.hashCode & 0x7fffffff;

  Future<void> schedule(HarvestReminder reminder) async {
    if (kIsWeb) return;
    await _initialize();
    if (!reminder.enabled || !reminder.remindAt.isAfter(DateTime.now())) {
      await cancel(reminder.id);
      return;
    }
    final settings = await AppSettings.load();
    final l10n = AppLocalizations(settings.locale);
    await _plugin.zonedSchedule(
      id: _notificationId(reminder.id),
      title: reminder.activityTitle ?? l10n.inlineText('Harvest reminder'),
      body: '${reminder.cropType} • ${reminder.plotName}',
      scheduledDate:
          timezone.TZDateTime.from(reminder.remindAt, timezone.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'harvest_reminders',
          l10n.inlineText('Harvest reminders'),
          channelDescription:
              l10n.inlineText('Reminders for predicted collection dates'),
        ),
        iOS: const DarwinNotificationDetails(),
        macOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancel(String id) async {
    if (kIsWeb) return;
    await _initialize();
    await _plugin.cancel(id: _notificationId(id));
  }
}
