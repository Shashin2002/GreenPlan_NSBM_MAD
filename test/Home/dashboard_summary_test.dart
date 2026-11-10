import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/Home/dashboard_summary.dart';

void main() {
  group('DashboardSummary.fromFarmerData', () {
    test('counts verified embedded crops and tasks', () {
      final summary = DashboardSummary.fromFarmerData({
        'crops': [
          {
            'weeks': [
              {
                'tasks': ['Water', 'Weed'],
              },
              {
                'tasks': ['Harvest'],
              },
            ],
          },
          {
            'weeks': [
              {'tasks': <dynamic>[]},
            ],
          },
        ],
      });

      expect(summary.cropCount, 2);
      expect(summary.taskCount, 3);
    });

    test('returns an empty summary for missing or malformed data', () {
      expect(DashboardSummary.fromFarmerData(null).cropCount, 0);
      expect(
        DashboardSummary.fromFarmerData({'crops': 'invalid'}).taskCount,
        0,
      );
      expect(
        DashboardSummary.fromFarmerData({
          'crops': [
            'not-a-crop',
            {'weeks': 'not-a-list'},
            {
              'weeks': [
                'not-a-week',
                {'tasks': 'not-a-list'},
              ],
            },
          ],
        }).cropCount,
        2,
      );
    });
  });
}
