import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/farming_calendar/farming_activity.dart';

void main() {
  test('Sunday-first calendars calculate leap years and full week grids', () {
    final november = calendarMonthDays(DateTime(2026, 11));
    expect(november.first, DateTime(2026, 11));
    expect(november.length, 35);
    expect(november.last.weekday, DateTime.saturday);
    expect(
      calendarMonthDays(DateTime(2024, 2))
          .where((date) => date.month == 2)
          .length,
      29,
    );
    expect(
      calendarMonthDays(DateTime(2025, 2))
          .where((date) => date.month == 2)
          .length,
      28,
    );
    expect(calendarMonthDays(DateTime(2026, 8)).length, 42);
    for (var year = 2020; year <= 2030; year++) {
      for (var month = 1; month <= 12; month++) {
        final days = calendarMonthDays(DateTime(year, month));
        expect(days.first.weekday, DateTime.sunday);
        expect(days.length % 7, 0);
        expect(
          days.where((date) => date.month == month).length,
          DateTime(year, month + 1, 0).day,
        );
      }
    }
  });
  test(
      'real sources are categorized, owner scoped and harvest mirrors deduplicated',
      () {
    final data = projectFarmingCalendar(
      uid: 'a',
      farm: {
        'crops': [
          {
            'id': 'crop1',
            'name': 'Tomato',
            'weeks': [
              {
                'date_range': ['2026-11-06', '2026-11-12'],
                'tasks': [
                  'Apply fertilizer',
                  'Water seedlings',
                  'Check growth',
                ],
                'completedTasks': [0],
              }
            ],
          }
        ],
        'greenhousePlans': [
          {
            'id': 'g1',
            'ownerUid': 'a',
            'name': 'Tomato House',
            'activeCrop': {
              'name': 'Tomato',
              'plantedAt': '2026-09-01',
              'durationDays': 78,
            },
          },
          {'id': 'g2', 'ownerUid': 'b', 'name': 'Private greenhouse'},
        ],
      },
      harvests: [
        {
          'id': 'h1',
          'userId': 'a',
          'dateTime': '2026-11-06T09:00:00',
          'cropName': 'Tomato',
        }
      ],
      records: [
        {
          'id': 'h1',
          'userId': 'a',
          'type': 'harvest',
          'date': '2026-11-06',
          'cropName': 'Tomato',
        },
        {
          'id': 'fert1',
          'userId': 'a',
          'type': 'input',
          'inputType': 'fertilizer',
          'date': '2026-11-05',
          'cropName': 'Tomato',
          'description': 'Fertilizer applied',
        },
        {
          'id': 'private',
          'userId': 'b',
          'type': 'input',
          'inputType': 'fertilizer',
          'date': '2026-11-05',
        },
      ],
    );
    expect(
      data.activities.where((item) => item.origin == FarmingOrigin.harvest),
      hasLength(1),
    );
    expect(
      data.subjects.map((item) => item.name),
      isNot(contains('Private greenhouse')),
    );
    expect(
      data.activities.where((item) => item.id.contains('private')),
      isEmpty,
    );
    expect(
      data.activities.where((item) => item.matches(FarmingFilter.fertilizer)),
      hasLength(2),
    );
    expect(
      data.activities.where((item) => item.matches(FarmingFilter.growth)),
      hasLength(2),
    );
    final expected = data.activities
        .singleWhere((item) => item.notes == 'calendarExpectedHarvest');
    expect(expected.date, DateTime(2026, 11, 18));
    final weekly =
        data.activities.singleWhere((item) => item.title == 'Water seedlings');
    expect(weekly.occursOn(DateTime(2026, 11, 9)), isTrue);
    expect(weekly.occursOn(DateTime(2026, 11, 13)), isFalse);
    expect(weekly.status(DateTime(2026, 11, 18)), 'calendarOverdue');
    expect(weekly.completed, isFalse);
    expect(weekly.status(DateTime(2026, 11, 8)), 'calendarInProgress');
  });
  test('missing or invalid dates do not become fabricated current dates', () {
    final data = projectFarmingCalendar(
      uid: 'a',
      farm: {
        'crops': [
          {
            'name': 'Crop',
            'weeks': [
              {
                'date_range': ['bad', 'date'],
                'tasks': ['Water'],
              }
            ],
          }
        ],
      },
      records: [
        {'id': 'bad', 'type': 'input', 'inputType': 'fertilizer'},
      ],
      reminders: [
        {'id': 'bad'},
      ],
    );
    expect(data.activities, isEmpty);
  });
  test(
      'saved activities without alerts remain visible but do not become reminders',
      () {
    final data = projectFarmingCalendar(
      uid: 'a',
      reminders: [
        {
          'id': 'activity',
          'userId': 'a',
          'predictedDate': '2026-11-09T09:00:00',
          'remindAt': '2026-11-09T09:00:00',
          'activityTitle': 'Apply fertilizer',
          'activityCategory': 'fertilizer',
          'activityStatus': 'scheduled',
          'subjectId': 'crop:c',
          'enabled': false,
        },
        {
          'id': 'disabled-legacy',
          'userId': 'a',
          'predictedDate': '2026-11-09',
          'enabled': false,
        },
      ],
    );
    expect(data.activities, hasLength(1));
    expect(data.activities.single.matches(FarmingFilter.reminders), isFalse);
    expect(
      data.activities.single.status(DateTime(2026, 11, 10)),
      'calendarOverdue',
    );
  });
}
