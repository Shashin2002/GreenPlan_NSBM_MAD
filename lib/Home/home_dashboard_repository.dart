import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

abstract interface class HomeDashboardDataSource {
  Future<List<Map<String, dynamic>>> loadCreatedCrops(String userId);
  Future<List<Map<String, dynamic>>> loadExpectedEvents(String userId);
  Future<void> updateTaskCompletion({
    required String userId,
    required int cropIndex,
    required int weekIndex,
    required List<int> completedTasks,
  });
}

/// Reads and updates the authenticated farmer's existing embedded crop data.
/// No new Firestore collections or fields are introduced by the dashboard.
class HomeDashboardRepository implements HomeDashboardDataSource {
  HomeDashboardRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<Map<String, dynamic>>> loadCreatedCrops(
    String userId,
  ) async {
    final snapshot = await _firestore.collection('Farmers').doc(userId).get();
    if (!snapshot.exists) return [];
    return createdCropsFromFarmerData(snapshot.data());
  }

  static List<Map<String, dynamic>> createdCropsFromFarmerData(
    Object? value, {
    DateTime? now,
  }) {
    if (value is! Map || value['crops'] is! List) return [];
    final currentTime = now ?? DateTime.now();
    final crops = <Map<String, dynamic>>[];
    for (final rawCrop in value['crops'] as List<dynamic>) {
      if (rawCrop is! Map<dynamic, dynamic>) continue;
      final crop = Map<String, dynamic>.from(rawCrop);
      final rawWeeks = crop['weeks'];
      final weeks = rawWeeks is List
          ? rawWeeks.whereType<Map<dynamic, dynamic>>().map((week) {
              final map = Map<String, dynamic>.from(week);
              return <String, dynamic>{
                'week': map['week'],
                'dateRange': map['date_range'],
                'tasks': map['tasks'],
                'stage': map['stage'],
              };
            }).toList()
          : <Map<String, dynamic>>[];
      final firstWeek =
          rawWeeks is List && rawWeeks.isNotEmpty && rawWeeks.first is Map
              ? rawWeeks.first as Map<dynamic, dynamic>
              : null;
      final dates = firstWeek?['date_range'];
      final plantedDate = dates is List && dates.isNotEmpty
          ? DateTime.tryParse(dates.first.toString())
          : null;
      final elapsedDays = plantedDate == null
          ? 0
          : currentTime.difference(plantedDate).inDays.abs();
      final progress = weeks.isEmpty
          ? 0
          : (elapsedDays / (weeks.length * 7) * 100).clamp(0, 100).toInt();

      crops.add({
        'cropName': crop['name']?.toString() ?? 'Unknown Crop',
        'id': crop['id']?.toString() ?? '',
        'firstWeekDateRange': firstWeek?['date_range'] ?? <dynamic>[],
        'weeks': weeks,
        'daysSinceFirstPlanting': elapsedDays,
        'progressPercentage': progress,
      });
    }
    return crops.reversed.toList();
  }

  @override
  Future<List<Map<String, dynamic>>> loadExpectedEvents(
    String userId,
  ) async {
    final snapshot = await _firestore.collection('Farmers').doc(userId).get();
    if (!snapshot.exists) return [];
    return expectedEventsFromFarmerData(
      snapshot.data(),
      userId: userId,
    );
  }

  static List<Map<String, dynamic>> expectedEventsFromFarmerData(
    Object? value, {
    DateTime? now,
    String? userId,
  }) {
    if (value is! Map<dynamic, dynamic> || value['crops'] is! List) return [];
    final today = now ?? DateTime.now();
    final dateFormat = DateFormat('yyyy-MM-dd');
    final events = <Map<String, dynamic>>[];
    final crops = value['crops'] as List<dynamic>;
    for (var cropIndex = 0; cropIndex < crops.length; cropIndex++) {
      final crop = crops[cropIndex];
      if (crop is! Map<dynamic, dynamic> || crop['weeks'] is! List) continue;
      final weeks = crop['weeks'] as List<dynamic>;
      for (var weekIndex = 0; weekIndex < weeks.length; weekIndex++) {
        final week = weeks[weekIndex];
        if (week is! Map<dynamic, dynamic> || week['date_range'] is! List) {
          continue;
        }
        final range = week['date_range'] as List<dynamic>;
        if (range.length < 2) continue;
        final start = DateTime.tryParse(range[0].toString());
        final end = DateTime.tryParse(range[1].toString());
        if (start == null || end == null) continue;
        if (!today.isAfter(start.subtract(const Duration(days: 7))) ||
            !today.isBefore(end.add(const Duration(days: 7)))) {
          continue;
        }
        final tasks = week['tasks'] is List
            ? (week['tasks'] as List).map((task) => task.toString()).toList()
            : <String>[];
        final rawCompleted = week['completedTasks'];
        final completed = rawCompleted is Iterable
            ? rawCompleted.whereType<num>().map((item) => item.toInt()).toSet()
            : <int>{};
        events.add({
          'userId': userId,
          'cropId': crop['id']?.toString() ?? '',
          'cropIndex': cropIndex,
          'weekIndex': weekIndex,
          'name': crop['name']?.toString() ?? 'Unknown',
          'stage': week['stage']?.toString() ?? '',
          'tasks': tasks,
          'completedTasks': completed,
          'start_date': dateFormat.format(start),
          'end_date': dateFormat.format(end),
          'daysLeft': end.difference(today).inDays,
          'isOngoing': today.isAfter(start) && today.isBefore(end),
        });
      }
    }
    events.sort(
      (a, b) => (a['start_date'] as String).compareTo(
        b['start_date'] as String,
      ),
    );
    return events;
  }

  @override
  Future<void> updateTaskCompletion({
    required String userId,
    required int cropIndex,
    required int weekIndex,
    required List<int> completedTasks,
  }) async {
    final reference = _firestore.collection('Farmers').doc(userId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final data = snapshot.data();
      if (!snapshot.exists || data == null || data['crops'] is! List) {
        throw StateError('Crop data is no longer available.');
      }
      final crops = (data['crops'] as List<dynamic>)
          .whereType<Map<dynamic, dynamic>>()
          .map(Map<String, dynamic>.from)
          .toList();
      if (cropIndex < 0 || cropIndex >= crops.length) {
        throw StateError('This crop has changed. Refresh and try again.');
      }
      final rawWeeks = crops[cropIndex]['weeks'];
      if (rawWeeks is! List) {
        throw StateError('This crop has no task schedule.');
      }
      final weeks = rawWeeks
          .whereType<Map<dynamic, dynamic>>()
          .map(Map<String, dynamic>.from)
          .toList();
      if (weekIndex < 0 || weekIndex >= weeks.length) {
        throw StateError('This schedule has changed. Refresh and try again.');
      }
      weeks[weekIndex]['completedTasks'] = completedTasks;
      crops[cropIndex]['weeks'] = weeks;
      var totalTasks = 0;
      var completedTotal = 0;
      for (final week in weeks) {
        final tasks = week['tasks'];
        final completed = week['completedTasks'];
        totalTasks += tasks is List ? tasks.length : 0;
        completedTotal += completed is List ? completed.length : 0;
      }
      crops[cropIndex]['progressPercentage'] =
          totalTasks == 0 ? 0 : ((completedTotal / totalTasks) * 100).round();
      transaction.update(reference, {'crops': crops});
    });
  }
}
