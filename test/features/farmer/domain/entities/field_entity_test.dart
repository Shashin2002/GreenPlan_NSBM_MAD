import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/farmer/domain/entities/field_entity.dart';

void main() {
  test('field area converts accurately between hectares and acres', () {
    final field = FieldEntity(
      id: 'field-1',
      name: 'Test field',
      soilType: 'loam',
      areaHectares: 2,
      points: const [],
      createdAt: DateTime(2026),
    );

    expect(field.areaAcres, closeTo(4.942, 0.000001));
  });
}
