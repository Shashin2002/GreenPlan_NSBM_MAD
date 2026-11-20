import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../core/services/offline_storage.dart';
import '../harvest/data/harvest_models.dart';
import '../harvest/data/harvest_repository.dart';
import 'farming_activity.dart';

abstract interface class FarmingCalendarGateway {
  Stream<FarmingCalendarData> watch(String uid);
  Future<void> save(String uid, HarvestReminder activity);
  Future<void> setCompleted(
    String uid,
    FarmingActivity activity, {
    required bool completed,
  });
}

/// Adapts existing crop/greenhouse documents, farm records, harvests and reminders.
/// New planned activities use the existing HarvestRepository reminder store.
class FirestoreFarmingCalendarGateway implements FarmingCalendarGateway {
  FirestoreFarmingCalendarGateway({
    FirebaseFirestore? firestore,
    String? Function()? currentUserId,
    Future<void> Function(String, HarvestReminder)? saveReminder,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _currentUserId =
            currentUserId ?? (() => FirebaseAuth.instance.currentUser?.uid),
        _saveReminder = saveReminder ??
            ((uid, reminder) => HarvestRepository.instance
                .saveReminder(reminder, expectedUserId: uid));
  final FirebaseFirestore _db;
  final String? Function() _currentUserId;
  final Future<void> Function(String, HarvestReminder) _saveReminder;
  void _check(String uid) {
    if (uid.isEmpty || uid == 'local' || _currentUserId() != uid) {
      throw StateError('Account unavailable');
    }
  }

  @override
  Stream<FarmingCalendarData> watch(String uid) {
    _check(uid);
    late StreamController<FarmingCalendarData> controller;
    final subscriptions = <StreamSubscription<dynamic>>[];
    final ready = <String>{};
    final errors = <String>{};
    Map<String, dynamic>? farm;
    final rows = <String, List<Map<String, dynamic>>>{};
    var localPlans = <Map<String, dynamic>>[];
    void emit() {
      if (controller.isClosed || _currentUserId() != uid) return;
      final projected = projectFarmingCalendar(
        uid: uid,
        farm: farm,
        harvests: rows['harvests'] ?? [],
        records: rows['records'] ?? [],
        reminders: rows['reminders'] ?? [],
        localPlans: localPlans,
      );
      controller.add(
        FarmingCalendarData(
          activities: projected.activities,
          subjects: projected.subjects,
          loading: ready.length < 4,
          errors: Set.of(errors),
        ),
      );
    }

    void failed(String source, Object error) {
      // Keep diagnostics actionable without exposing UIDs, record contents, or
      // Firestore exception messages in device logs.
      final category = error is FirebaseException
          ? error.code
          : error.runtimeType.toString();
      debugPrint('[FarmingCalendar] Source $source failed: $category');
      ready.add(source);
      errors.add(source);
      emit();
    }

    controller = StreamController<FarmingCalendarData>(
      onListen: () {
        emit();
        subscriptions.add(
          _db.collection('Farmers').doc(uid).snapshots().listen(
            (doc) {
              farm = doc.data();
              ready.add('farm');
              errors.remove('farm');
              emit();
            },
            onError: (Object e) => failed('farm', e),
          ),
        );
        for (final collection in ['harvests', 'records', 'reminders']) {
          subscriptions.add(
            _db
                .collection('farmers')
                .doc(uid)
                .collection(collection)
                .snapshots()
                .listen(
              (query) {
                rows[collection] = query.docs
                    .map((doc) => {...doc.data(), 'id': doc.id})
                    .toList();
                ready.add(collection);
                errors.remove(collection);
                emit();
              },
              onError: (Object e) => failed(collection, e),
            ),
          );
        }
        try {
          final local = OfflineStorage.get(
            OfflineStorage.farmRecordsBox,
            'greenhouse_plans_$uid',
          );
          if (local?['ownerUid'] == uid) {
            localPlans = (local?['plans'] as List? ?? [])
                .whereType<Map<dynamic, dynamic>>()
                .map(Map<String, dynamic>.from)
                .toList();
          }
        } on Object {
          /* Local storage may be unavailable; cloud data is independent. */
        }
        emit();
      },
      onCancel: () async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
        unawaited(controller.close());
      },
    );
    return controller.stream;
  }

  @override
  Future<void> save(String uid, HarvestReminder activity) async {
    _check(uid);
    if (activity.userId != uid ||
        activity.id.isEmpty ||
        (activity.activityTitle?.trim().isEmpty ?? true) ||
        (activity.subjectId?.isEmpty ?? true)) {
      throw ArgumentError('Invalid activity');
    }
    if (!FarmingCategory.values
        .any((type) => type.name == activity.activityCategory)) {
      throw ArgumentError('Invalid category');
    }
    await _saveReminder(uid, activity);
  }

  @override
  Future<void> setCompleted(
    String uid,
    FarmingActivity activity, {
    required bool completed,
  }) async {
    _check(uid);
    if (!activity.canComplete) {
      throw StateError('Open the source feature to edit this activity');
    }
    if (activity.origin == FarmingOrigin.reminder) {
      await save(
        uid,
        activity.reminder!.copyWith(
          activityStatus: completed ? 'completed' : 'scheduled',
          enabled: !completed && activity.reminder!.enabled,
        ),
      );
      return;
    }
    final reference = _db.collection('Farmers').doc(uid);
    await _db.runTransaction((transaction) async {
      _check(uid);
      final doc = await transaction.get(reference);
      final crops = List<dynamic>.from(doc.data()?['crops'] as List? ?? []);
      final index = crops.indexWhere((raw) {
        if (raw is! Map) return false;
        final position = crops.indexOf(raw);
        return '${raw['id'] ?? 'index:$position:${raw['name'] ?? ''}'}' ==
            activity.cropId;
      });
      if (index < 0) throw StateError('Crop no longer exists');
      final crop = Map<String, dynamic>.from(crops[index] as Map);
      final weeks = List<dynamic>.from(crop['weeks'] as List? ?? []);
      final w = activity.weekIndex!;
      final t = activity.taskIndex!;
      if (w < 0 || w >= weeks.length) throw StateError('Schedule changed');
      final week = Map<String, dynamic>.from(weeks[w] as Map);
      final tasks = week['tasks'] as List? ?? [];
      if (t < 0 || t >= tasks.length || tasks[t].toString() != activity.title) {
        throw StateError('Task changed');
      }
      final done =
          (week['completedTasks'] as List? ?? []).whereType<int>().toSet();
      final flags = week['task_completion'] as List? ?? [];
      for (var i = 0; i < flags.length && i < tasks.length; i++) {
        if (flags[i] == true) done.add(i);
      }
      if (completed) {
        done.add(t);
      } else {
        done.remove(t);
      }
      week['completedTasks'] = done.toList()..sort();
      week['task_completion'] = List.generate(tasks.length, done.contains);
      weeks[w] = week;
      crop['weeks'] = weeks;
      crops[index] = crop;
      transaction.update(reference, {'crops': crops});
    });
  }
}
