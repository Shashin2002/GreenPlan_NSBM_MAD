import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/Home/home_dashboard_repository.dart';

void main() {
  group('HomeDashboardRepository projections', () {
    test('created crop projection tolerates incomplete embedded records', () {
      final crops = HomeDashboardRepository.createdCropsFromFarmerData(
        {
          'crops': [
            {
              'id': 'crop-1',
              'name': 'Tomato',
              'weeks': [
                {
                  'week': 1,
                  'date_range': ['2026-10-20', '2026-10-26'],
                  'tasks': ['Water'],
                  'stage': 'Seedling',
                },
              ],
            },
            'malformed crop',
            {'name': 'Unscheduled'},
          ],
        },
        now: DateTime(2026, 10, 26),
      );

      expect(crops, hasLength(2));
      expect(crops.first['cropName'], 'Unscheduled');
      expect(crops.last['cropName'], 'Tomato');
      expect(crops.last.containsKey('progressPercentage'), isFalse);
      expect(crops.last['daysSinceFirstPlanting'], 6);
      expect(crops.last['weeks'].single['tasks'], ['Water']);
    });

    test('event projection scopes by week window and parses completions', () {
      final events = HomeDashboardRepository.expectedEventsFromFarmerData(
        {
          'crops': [
            {
              'id': 'crop-1',
              'name': 'Tomato',
              'weeks': [
                {
                  'stage': 'Growing',
                  'date_range': ['2026-10-25', '2026-10-31'],
                  'tasks': ['Water', 'Stake'],
                  'completedTasks': [1, 'invalid'],
                },
                {
                  'date_range': ['2026-12-01', '2026-12-07'],
                  'tasks': ['Harvest'],
                },
              ],
            },
          ],
        },
        now: DateTime(2026, 10, 26),
      );

      expect(events, hasLength(1));
      expect(events.single['name'], 'Tomato');
      expect(events.single['tasks'], ['Water', 'Stake']);
      expect(events.single['completedTasks'], {1});
      expect(events.single['cropIndex'], 0);
      expect(events.single['weekIndex'], 0);
    });

    test('invalid or missing farmer data returns empty dashboard sections', () {
      expect(HomeDashboardRepository.createdCropsFromFarmerData(null), isEmpty);
      expect(
        HomeDashboardRepository.expectedEventsFromFarmerData({'crops': 'bad'}),
        isEmpty,
      );
    });
  });
}
