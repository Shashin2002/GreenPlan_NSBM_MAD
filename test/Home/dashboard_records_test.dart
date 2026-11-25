import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/Home/created_task.dart';
import 'package:smart_gebere/Home/expected_event.dart';
import 'package:smart_gebere/Home/widgets/dashboard_crop_overview.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  test('progress counts unique valid recorded completions only', () {
    final crop = DashboardCropProgress({
      'name': 'Tomato',
      'weeks': [
        {
          'tasks': ['Water', 'Feed'],
          'completedTasks': [0, 0, -1, 5],
        },
        {
          'tasks': ['Harvest'],
          'completedTasks': [0],
        },
      ],
    });
    expect(crop.total, 3);
    expect(crop.completed, 2);
    expect(crop.fraction, closeTo(2 / 3, 0.001));
    expect(
      DashboardCropProgress({'weeks': <Map<String, dynamic>>[]}).fraction,
      isNull,
    );
  });

  test('active schedule windows expose only their real remaining days', () {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 3));
    final crop = DashboardCropProgress({
      'weeks': [
        {
          'date_range': [start.toIso8601String(), end.toIso8601String()],
          'stage': 'Growing',
          'tasks': ['Water'],
          'completedTasks': <int>[],
        },
      ],
    });

    expect(crop.stage, 'Growing');
    expect(crop.daysRemaining, 3);
  });

  testWidgets('crop cards show only the selected owner and update live',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('Farmers').doc('other').set({
      'crops': [
        {'name': 'Private crop'},
      ],
    });
    await firestore
        .collection('Farmers')
        .doc('owner')
        .set({'crops': <Map<String, dynamic>>[]});
    await tester.pumpWidget(
      _host(SlideableCreatedTasks(ownerUid: 'owner', firestore: firestore)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Create Task'), findsOneWidget);
    await firestore.collection('Farmers').doc('owner').set({
      'crops': [
        {
          'name': 'Tomato',
          'id': 'tomato',
          'weeks': [
            {
              'week': 1,
              'date_range': ['2026-01-01', '2026-01-07'],
              'tasks': ['Water', 'Feed'],
              'completedTasks': [0],
              'stage': 'Growing',
            }
          ],
        }
      ],
    });
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('Private crop'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'events show real schedule and completed counts without placeholder status',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final today = DateTime.now();
    await firestore.collection('Farmers').doc('owner').set({
      'crops': [
        {
          'name': 'Pepper',
          'id': 'pepper',
          'weeks': [
            {
              'week': 1,
              'date_range': [
                today.subtract(const Duration(days: 1)).toIso8601String(),
                today.add(const Duration(days: 2)).toIso8601String(),
              ],
              'tasks': ['Water'],
              'completedTasks': [0],
              'stage': 'Growing',
            }
          ],
        }
      ],
    });
    await tester.pumpWidget(
      _host(
        SlideableExpectedEvents(ownerUid: 'owner', firestore: firestore),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pepper'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['en', 'si', 'ta']) {
    test('dashboard labels resolve in $language without untranslated keys', () {
      final l = AppLocalizations(Locale(language));
      for (final key in [
        'activeCrops',
        'totalTasks',
        'scanDisease',
        'aiDoctor',
        'greetingAfternoon',
        'dashboardHome',
        'dashboardSubtitle',
        'dashboardDaysRemaining',
        'dashboardWelcome',
        'dashboardViewAll',
        'dashboardYield',
        'mixCalculator',
      ]) {
        final value = l.text(key);
        expect(value, isNot(key));
        expect(value, isNot(contains('??')));
      }
    });
  }
}

Widget _host(Widget child) => MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate],
      home: Scaffold(body: SizedBox(height: 200, child: child)),
    );
