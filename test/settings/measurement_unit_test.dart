import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/settings/measurement_unit.dart';

void main() {
  test('offers only hectares and acres and falls back for retired values', () {
    expect(MeasurementUnit.values, [
      MeasurementUnit.hectares,
      MeasurementUnit.acres,
    ]);
    expect(MeasurementUnit.fromStorage('timad'), MeasurementUnit.hectares);
    expect(MeasurementUnit.fromStorage(null), MeasurementUnit.hectares);
    expect(MeasurementUnit.fromStorage('acres'), MeasurementUnit.acres);
  });
}
