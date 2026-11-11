import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../harvest/data/harvest_models.dart';

enum NoticeCategory { harvest, alerts, tips }

enum NoticeDestination { harvest, schedule, weather, knowledge, calendar }

class FarmNotice {
  const FarmNotice({
    required this.id,
    required this.titleKey,
    required this.detail,
    required this.date,
    required this.category,
    required this.destination,
  });
  final String id, titleKey, detail;
  final DateTime date;
  final NoticeCategory category;
  final NoticeDestination destination;
}

/// Read state is private to this account and device. Farm events remain in their
/// existing repositories; opening the inbox never changes a crop or reminder.
class NotificationInbox extends ChangeNotifier {
  List<FarmNotice> _schedule = [], _harvest = [];
  Set<String> _read = {};
  String? _uid;
  bool loading = false;
  bool hasError = false;
  int _generation = 0;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _cropSubscription;
  StreamSubscription<List<HarvestReminder>>? _harvestSubscription;
  Timer? _refresh;
  Map<String, dynamic>? _lastCrops;
  List<HarvestReminder> _lastReminders = [];
  Future<void> _writes = Future.value();

  List<FarmNotice> get items =>
      [..._schedule, ..._harvest]..sort((a, b) => b.date.compareTo(a.date));
  bool isRead(FarmNotice notice) => _read.contains(notice.id);
  int get unreadCount => items.where((item) => !isRead(item)).length;

  Future<void> connect(
    String? uid, {
    FirebaseFirestore? firestore,
    Stream<List<HarvestReminder>>? reminders,
  }) async {
    final generation = ++_generation;
    unawaited(_cropSubscription?.cancel());
    unawaited(_harvestSubscription?.cancel());
    _refresh?.cancel();
    _uid = uid;
    _read = {};
    _schedule = [];
    _harvest = [];
    _lastCrops = null;
    _lastReminders = [];
    loading = uid != null;
    hasError = false;
    notifyListeners();
    if (uid == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (generation != _generation) return;
      _read = (prefs.getStringList('greenplan.notifications.read.$uid') ?? [])
          .toSet();
    } on Object {
      if (generation != _generation) return;
      hasError = true;
    }
    if (generation != _generation) return;
    _cropSubscription = (firestore ?? FirebaseFirestore.instance)
        .collection('Farmers')
        .doc(uid)
        .snapshots()
        .listen(
      (snapshot) {
        if (generation != _generation) return;
        _lastCrops = snapshot.data();
        _rebuild();
      },
      onError: (Object error) {
        if (generation != _generation) return;
        hasError = true;
        loading = false;
        notifyListeners();
      },
    );
    _harvestSubscription = reminders?.listen(
      (rows) {
        if (generation != _generation) return;
        _lastReminders = rows;
        _rebuild();
      },
      onError: (Object error) {
        if (generation != _generation) return;
        hasError = true;
        notifyListeners();
      },
    );
    _refresh = Timer.periodic(const Duration(minutes: 1), (_) => _rebuild());
  }

  void _rebuild() {
    final now = DateTime.now();
    _schedule = noticesFromCrops(_lastCrops, now);
    _harvest = [
      for (final reminder in _lastReminders)
        if (reminder.enabled && !reminder.remindAt.isAfter(now))
          FarmNotice(
            id: 'harvest:${reminder.id}:${reminder.remindAt.toIso8601String()}',
            titleKey: reminder.activityTitle == null
                ? 'noticeHarvestDue'
                : 'fcReminders',
            detail:
                '${reminder.activityTitle ?? reminder.cropType} • ${reminder.plotName}',
            date: reminder.remindAt,
            category: NoticeCategory.harvest,
            destination: reminder.activityTitle == null
                ? NoticeDestination.harvest
                : NoticeDestination.calendar,
          ),
    ];
    loading = false;
    notifyListeners();
  }

  Future<void> markRead(Iterable<FarmNotice> notices) {
    final uid = _uid;
    if (uid == null) return Future.value();
    final ids = notices.map((notice) => notice.id).toSet();
    final generation = _generation;
    final next = _writes.catchError((Object _) {}).then((_) async {
      if (generation != _generation) return;
      final updated = {..._read, ...ids};
      final prefs = await SharedPreferences.getInstance();
      if (generation != _generation) return;
      if (!await prefs.setStringList(
        'greenplan.notifications.read.$uid',
        updated.toList(),
      )) {
        throw StateError('Could not save notification read state.');
      }
      if (generation != _generation) return;
      _read = updated;
      notifyListeners();
    });
    _writes = next;
    return next;
  }

  @override
  void dispose() {
    _generation++;
    _refresh?.cancel();
    unawaited(_cropSubscription?.cancel());
    unawaited(_harvestSubscription?.cancel());
    super.dispose();
  }
}

List<FarmNotice> noticesFromCrops(Map<String, dynamic>? data, DateTime now) {
  final crops = data?['crops'];
  if (crops is! List) return [];
  final result = <FarmNotice>[];
  for (var cropIndex = 0; cropIndex < crops.length; cropIndex++) {
    final crop = crops[cropIndex];
    if (crop is! Map || crop['weeks'] is! List) continue;
    final weeks = crop['weeks'] as List;
    for (var weekIndex = 0; weekIndex < weeks.length; weekIndex++) {
      final week = weeks[weekIndex];
      if (week is! Map) continue;
      final dates = week['date_range'];
      if (dates is! List || dates.isEmpty) continue;
      final start = DateTime.tryParse('${dates.first}');
      final end = DateTime.tryParse('${dates.last}');
      if (start == null ||
          end == null ||
          start.isAfter(now) ||
          now.isAfter(end.add(const Duration(days: 1)))) {
        continue;
      }
      final tasks = week['tasks'];
      if (tasks is! List) continue;
      final completed = week['completedTasks'];
      for (var taskIndex = 0; taskIndex < tasks.length; taskIndex++) {
        if (completed is List && completed.contains(taskIndex)) continue;
        final task = tasks[taskIndex].toString();
        result.add(
          FarmNotice(
            id: 'task:${crop['id'] ?? cropIndex}:$weekIndex:$taskIndex:${start.toIso8601String()}:$task',
            titleKey: 'noticeTaskDue',
            detail: '${crop['name'] ?? ''} • $task',
            date: start,
            category: NoticeCategory.alerts,
            destination: NoticeDestination.schedule,
          ),
        );
      }
    }
  }
  return result;
}
