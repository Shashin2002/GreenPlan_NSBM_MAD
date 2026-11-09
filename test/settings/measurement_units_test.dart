import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/settings/settings_page.dart';

void main() {
  test('measurement unit choices retain hectares and acres only', () {
    expect(supportedMeasurementUnits, ['hectares', 'acres']);
  });

  test('legacy and unknown measurement preferences fall back to hectares', () {
    expect(normalizeMeasurementUnit('timad'), 'hectares');
    expect(normalizeMeasurementUnit('invalid'), 'hectares');
    expect(normalizeMeasurementUnit(null), 'hectares');
    expect(normalizeMeasurementUnit('acres'), 'acres');
    expect(normalizeMeasurementUnit('hectares'), 'hectares');
  });

  test(
    'version subtitle uses GreenPlan and supplied app metadata version',
    () => expect(formatGreenPlanVersion('1.0.0'), 'GreenPlan v1.0.0'),
  );
}
