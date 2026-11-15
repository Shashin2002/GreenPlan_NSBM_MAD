import 'package:cloud_firestore/cloud_firestore.dart';
import '../harvest/data/harvest_models.dart';

enum FarmingCategory { growth, watering, fertilizer, harvest, reminder }

enum FarmingFilter { all, growth, fertilizer, harvest, reminders }

enum FarmingOrigin { cropTask, greenhouse, harvest, record, reminder }

DateTime calendarDay(DateTime date) =>
    DateTime(date.year, date.month, date.day);
DateTime? farmingDate(Object? value) => switch (value) {
      final Timestamp stamp => stamp.toDate().toLocal(),
      final DateTime date => date.toLocal(),
      final String text => DateTime.tryParse(text)?.toLocal(),
      _ => null,
    };
List<DateTime> calendarMonthDays(DateTime month) {
  final first = DateTime(month.year, month.month);
  final start = DateTime(first.year, first.month, 1 - first.weekday % 7);
  final last = DateTime(month.year, month.month + 1, 0);
  final count = ((last.day + first.weekday % 7 + 6) ~/ 7) * 7;
  return List.generate(
    count,
    (i) => DateTime(start.year, start.month, start.day + i),
  );
}

class FarmingActivity {
  const FarmingActivity({
    required this.id,
    required this.title,
    required this.subject,
    required this.category,
    required this.origin,
    required this.date,
    this.endDate,
    this.completed = false,
    this.cancelled = false,
    this.hasReminder = false,
    this.allDay = false,
    this.notes = '',
    this.cropId,
    this.weekIndex,
    this.taskIndex,
    this.sourceId,
    this.reminder,
  });
  final String id, title, subject, notes;
  final FarmingCategory category;
  final FarmingOrigin origin;
  final DateTime date;
  final DateTime? endDate;
  final bool completed, cancelled, hasReminder, allDay;
  final String? cropId, sourceId;
  final int? weekIndex, taskIndex;
  final HarvestReminder? reminder;
  bool occursOn(DateTime day) =>
      !calendarDay(day).isBefore(calendarDay(date)) &&
      !calendarDay(day).isAfter(calendarDay(endDate ?? date));
  bool matches(FarmingFilter filter) => switch (filter) {
        FarmingFilter.all => true,
        FarmingFilter.growth => category == FarmingCategory.growth ||
            category == FarmingCategory.watering,
        FarmingFilter.fertilizer => category == FarmingCategory.fertilizer,
        FarmingFilter.harvest => category == FarmingCategory.harvest,
        FarmingFilter.reminders =>
          hasReminder || category == FarmingCategory.reminder,
      };
  String status(DateTime now) {
    if (cancelled) return 'calendarCancelled';
    if (completed) return 'calendarCompleted';
    final deadline = endDate == null
        ? date
        : DateTime(endDate!.year, endDate!.month, endDate!.day + 1);
    if (now.isAfter(deadline)) return 'calendarOverdue';
    if (endDate != null && !calendarDay(now).isBefore(calendarDay(date))) {
      return 'calendarInProgress';
    }
    return 'calendarUpcoming';
  }

  bool get canComplete =>
      origin == FarmingOrigin.cropTask ||
      (origin == FarmingOrigin.reminder && reminder?.activityTitle != null);
}

class FarmingSubject {
  const FarmingSubject(this.id, this.name, {this.cropName = ''});
  final String id, name, cropName;
}

class FarmingCalendarData {
  const FarmingCalendarData({
    this.activities = const [],
    this.subjects = const [],
    this.loading = false,
    this.errors = const {},
  });
  final List<FarmingActivity> activities;
  final List<FarmingSubject> subjects;
  final bool loading;
  final Set<String> errors;
}

FarmingCategory classifyFarmingActivity(String text) {
  final value = text.toLowerCase();
  if (RegExp('fertili|nutrient|compost|පොහොර|உரம்').hasMatch(value)) {
    return FarmingCategory.fertilizer;
  }
  if (RegExp('harvest|අස්වනු|அறுவடை').hasMatch(value)) {
    return FarmingCategory.harvest;
  }
  if (RegExp('water|irrigat|වතුර|ජල|நீர்|நீர்ப்பாசன').hasMatch(value)) {
    return FarmingCategory.watering;
  }
  return FarmingCategory.growth;
}

FarmingCalendarData projectFarmingCalendar({
  required String uid,
  Map<String, dynamic>? farm,
  List<Map<String, dynamic>> harvests = const [],
  List<Map<String, dynamic>> records = const [],
  List<Map<String, dynamic>> reminders = const [],
  List<Map<String, dynamic>> localPlans = const [],
}) {
  final items = <String, FarmingActivity>{};
  final subjects = <String, FarmingSubject>{};
  final crops = (farm?['crops'] as List? ?? [])
      .whereType<Map<dynamic, dynamic>>()
      .toList();
  for (var c = 0; c < crops.length; c++) {
    final crop = crops[c];
    final name = '${crop['name'] ?? ''}';
    final cropId = '${crop['id'] ?? 'index:$c:$name'}';
    subjects['crop:$cropId'] =
        FarmingSubject('crop:$cropId', name, cropName: name);
    final planted = farmingDate(crop['plantingDate'] ?? crop['startDate']);
    if (planted != null) {
      items['planting:$cropId'] = FarmingActivity(
        id: 'planting:$cropId',
        title: name,
        subject: name,
        category: FarmingCategory.growth,
        origin: FarmingOrigin.greenhouse,
        date: planted,
        allDay: true,
        notes: 'calendarPlanting',
      );
    }
    final weeks = crop['weeks'] as List? ?? [];
    for (var w = 0; w < weeks.length; w++) {
      if (weeks[w] is! Map) continue;
      final week = weeks[w] as Map<dynamic, dynamic>;
      final dates = week['date_range'] as List? ?? [];
      final start = dates.isEmpty ? null : farmingDate(dates.first);
      final end = dates.isEmpty ? null : farmingDate(dates.last);
      if (start == null || end == null || end.isBefore(start)) continue;
      final tasks = week['tasks'] as List? ?? [];
      final done = week['completedTasks'] as List? ?? [];
      final completion = week['task_completion'] as List? ?? [];
      for (var t = 0; t < tasks.length; t++) {
        final title = tasks[t].toString().trim();
        if (title.isEmpty) continue;
        final id = 'crop:$cropId:$w:$t';
        items[id] = FarmingActivity(
          id: id,
          title: title,
          subject: name,
          category: classifyFarmingActivity(title),
          origin: FarmingOrigin.cropTask,
          date: start,
          endDate: end,
          allDay: true,
          completed: done.contains(t) ||
              (t < completion.length && completion[t] == true),
          cropId: cropId,
          weekIndex: w,
          taskIndex: t,
          notes: '${week['stage'] ?? ''}',
        );
      }
    }
  }
  final plans = <String, Map<dynamic, dynamic>>{};
  for (final plan in [
    ...(farm?['greenhousePlans'] as List? ?? [])
        .whereType<Map<dynamic, dynamic>>(),
    ...localPlans,
  ]) {
    if (plan['ownerUid'] != uid || plan['id'] is! String) continue;
    final previous = plans[plan['id']];
    if (previous == null ||
        (farmingDate(plan['updatedAt']) ?? DateTime(1970))
            .isAfter(farmingDate(previous['updatedAt']) ?? DateTime(1970))) {
      plans[plan['id'] as String] = plan;
    }
  }
  for (final entry in plans.entries) {
    final plan = entry.value;
    final name = '${plan['name'] ?? ''}';
    final cycle = plan['activeCrop'];
    final cropName = cycle is Map ? '${cycle['name'] ?? ''}' : '';
    subjects['greenhouse:${entry.key}'] =
        FarmingSubject('greenhouse:${entry.key}', name, cropName: cropName);
    if (cycle is Map) {
      final planted = farmingDate(cycle['plantedAt']);
      final duration = cycle['durationDays'];
      if (planted != null &&
          duration is int &&
          duration > 0 &&
          cycle['endedAt'] == null) {
        final id = 'expected:${entry.key}:${planted.toIso8601String()}';
        items[id] = FarmingActivity(
          id: id,
          title: cropName,
          subject: name,
          category: FarmingCategory.harvest,
          origin: FarmingOrigin.greenhouse,
          date: DateTime(planted.year, planted.month, planted.day + duration),
          allDay: true,
          sourceId: entry.key,
          notes: 'calendarExpectedHarvest',
        );
      }
    }
    for (final event in (plan['activities'] as List? ?? [])
        .whereType<Map<dynamic, dynamic>>()) {
      final date = farmingDate(event['occurredAt']);
      if (date == null || event['id'] is! String) continue;
      final id = 'greenhouse:${entry.key}:${event['id']}';
      items[id] = FarmingActivity(
        id: id,
        title: '${event['title'] ?? ''}',
        subject: name,
        category: classifyFarmingActivity('${event['type']} ${event['title']}'),
        origin: FarmingOrigin.greenhouse,
        date: date,
        completed: true,
        sourceId: entry.key,
        notes: '${event['description'] ?? ''}',
      );
    }
  }
  bool owned(Map<dynamic, dynamic> row) =>
      row['userId'] == null || row['userId'] == uid;
  final harvestIds = harvests.where(owned).map((row) => row['id']).toSet();
  for (final row in [
    ...harvests,
    ...records
        .where((r) => r['type'] == 'harvest' && !harvestIds.contains(r['id'])),
  ]) {
    if (!owned(row)) continue;
    final date = farmingDate(row['dateTime'] ?? row['date']);
    if (date == null || row['id'] is! String) continue;
    final id = 'harvest:${row['id']}';
    final state = '${row['status'] ?? 'Collected'}'.toLowerCase();
    items[id] = FarmingActivity(
      id: id,
      title: '${row['cropType'] ?? row['cropName'] ?? ''}',
      subject: '${row['plotName'] ?? row['cropName'] ?? ''}',
      category: FarmingCategory.harvest,
      origin: FarmingOrigin.harvest,
      date: date,
      completed: ['collected', 'sold', 'completed'].contains(state),
      cancelled: state == 'cancelled',
      sourceId: row['id'] as String,
      cropId: row['cropId'] as String?,
      notes: '${row['notes'] ?? ''}',
    );
  }
  for (final row in records) {
    if (!owned(row) || row['type'] == 'harvest' || row['id'] is! String) {
      continue;
    }
    final date = farmingDate(row['date']);
    if (date == null) continue;
    final category =
        classifyFarmingActivity('${row['inputType']} ${row['description']}');
    if (category != FarmingCategory.fertilizer &&
        category != FarmingCategory.watering &&
        row['type'] != 'observation') {
      continue;
    }
    final id = 'record:${row['id']}';
    items[id] = FarmingActivity(
      id: id,
      title: '${row['description'] ?? ''}',
      subject: '${row['cropName'] ?? ''}',
      category: category,
      origin: FarmingOrigin.record,
      date: date,
      completed: true,
      sourceId: row['id'] as String,
      cropId: row['cropId'] as String?,
      notes: '${row['notes'] ?? ''}',
    );
  }
  final reminderLinks = <String>{};
  for (final row in reminders) {
    if (!owned(row) ||
        row['id'] is! String ||
        farmingDate(row['predictedDate']) == null) {
      continue;
    }
    final reminder = HarvestReminder.fromMap(row['id'] as String, row);
    if (reminder.activityTitle == null && !reminder.enabled) continue;
    if (reminder.activityTitle == null && reminder.harvestId != null) {
      final fingerprint =
          '${reminder.harvestId}:${reminder.predictedDate.toIso8601String()}';
      if (!reminderLinks.add(fingerprint)) continue;
    }
    final category = FarmingCategory.values
            .where((type) => type.name == reminder.activityCategory)
            .firstOrNull ??
        FarmingCategory.reminder;
    final id = 'reminder:${reminder.id}';
    items[id] = FarmingActivity(
      id: id,
      title: reminder.activityTitle ?? reminder.cropType,
      subject:
          reminder.plotName.isNotEmpty ? reminder.plotName : reminder.cropType,
      category: category,
      origin: FarmingOrigin.reminder,
      date: reminder.predictedDate,
      completed: reminder.activityStatus == 'completed',
      cancelled: reminder.activityStatus == 'cancelled',
      hasReminder: reminder.enabled,
      notes: reminder.notes ?? '',
      reminder: reminder,
      sourceId: reminder.id,
    );
  }
  final sorted = items.values.toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  return FarmingCalendarData(
    activities: sorted,
    subjects: subjects.values.toList(),
  );
}
