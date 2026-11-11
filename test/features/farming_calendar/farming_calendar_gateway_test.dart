import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/farming_calendar/farming_activity.dart';
import 'package:smart_gebere/features/farming_calendar/farming_calendar_gateway.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  HarvestReminder planned() => HarvestReminder(
        id: 'stable-id',
        userId: 'a',
        harvestId: null,
        predictedDate: DateTime(2026, 11, 9, 9),
        remindAt: DateTime(2026, 11, 9, 9),
        leadTimeDays: 0,
        enabled: true,
        cropType: 'Tomato',
        plotName: 'House',
        activityTitle: 'Apply fertilizer',
        activityCategory: 'fertilizer',
        activityStatus: 'scheduled',
        subjectId: 'greenhouse:g1',
        notes: 'Check product label',
      );
  test(
      'save and reopen use existing reminders path, preserve fields, and do not duplicate retry',
      () async {
    final db = FakeFirebaseFirestore();
    String? active = 'a';
    final gateway = FirestoreFarmingCalendarGateway(
      firestore: db,
      currentUserId: () => active,
      saveReminder: (uid, reminder) => db
          .collection('farmers')
          .doc(uid)
          .collection('reminders')
          .doc(reminder.id)
          .set(reminder.toMap()),
    );
    await gateway.save('a', planned());
    await gateway.save('a', planned());
    final restored =
        await gateway.watch('a').firstWhere((data) => !data.loading);
    expect(restored.activities, hasLength(1));
    expect(restored.activities.single.title, 'Apply fertilizer');
    expect(restored.activities.single.notes, 'Check product label');
    expect(restored.activities.single.matches(FarmingFilter.reminders), isTrue);
    await gateway.setCompleted(
      'a',
      restored.activities.single,
      completed: true,
    );
    final after = await gateway.watch('a').firstWhere((data) => !data.loading);
    expect(after.activities.single.completed, isTrue);
    expect(after.activities.single.reminder!.activityCategory, 'fertilizer');
    expect(after.activities.single.reminder!.enabled, isFalse);
    active = 'b';
    expect(() => gateway.watch('a'), throwsStateError);
    await expectLater(gateway.save('a', planned()), throwsStateError);
  });
  test('crop task completion updates original schedule transactionally',
      () async {
    final db = FakeFirebaseFirestore();
    await db.collection('Farmers').doc('a').set({
      'crops': [
        {
          'id': 'c1',
          'name': 'Rice',
          'weeks': [
            {
              'date_range': ['2026-11-08', '2026-11-14'],
              'tasks': ['Water', 'Apply fertilizer'],
              'completedTasks': [0],
            }
          ],
        }
      ],
    });
    final gateway = FirestoreFarmingCalendarGateway(
      firestore: db,
      currentUserId: () => 'a',
    );
    final first = await gateway.watch('a').firstWhere((data) => !data.loading);
    final task = first.activities
        .singleWhere((item) => item.title == 'Apply fertilizer');
    await gateway.setCompleted('a', task, completed: true);
    final doc = (await db.collection('Farmers').doc('a').get()).data()!;
    expect(doc['crops'][0]['weeks'][0]['completedTasks'], [0, 1]);
    expect(doc['crops'][0]['weeks'][0]['task_completion'], [true, true]);
    await gateway.setCompleted('a', task, completed: false);
    final reopened = (await db.collection('Farmers').doc('a').get()).data()!;
    expect(reopened['crops'][0]['weeks'][0]['completedTasks'], [0]);
    expect(reopened['crops'][0]['weeks'][0]['task_completion'], [true, false]);
    expect(
      (await gateway.watch('a').firstWhere((data) => !data.loading))
          .activities
          .singleWhere((item) => item.title == 'Apply fertilizer')
          .completed,
      isFalse,
    );
  });
  test(
      'existing harvest repository round trips extended calendar activity fields',
      () async {
    final repository = HarvestRepository.instance;
    final entry = planned();
    await repository.saveReminder(entry);
    final saved = (await repository.loadReminders()).single;
    expect(saved.activityTitle, entry.activityTitle);
    expect(saved.notes, entry.notes);
    expect(saved.subjectId, entry.subjectId);
    final roundTrip = HarvestReminder.fromMap(
      saved.id,
      saved.copyWith(enabled: false).toMap(),
    );
    expect(roundTrip.activityCategory, 'fertilizer');
    expect(roundTrip.activityStatus, 'scheduled');
  });
}
