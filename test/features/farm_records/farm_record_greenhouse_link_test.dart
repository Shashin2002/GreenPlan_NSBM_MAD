import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/models/farm_record.dart';

void main() {
  test(
      'round-trips an optional greenhouse plan link without changing legacy fields',
      () {
    final record = FarmRecord(
      id: 'record-1',
      userId: 'owner-1',
      greenhousePlanId: 'plan-1',
      title: 'Morning irrigation',
      type: RecordType.observation,
      cropName: 'Tomato',
      date: DateTime(2026, 1, 1),
      description: 'Checked drip lines.',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

    final decoded = FarmRecord.fromJson(record.toJson());

    expect(decoded.greenhousePlanId, 'plan-1');
    expect(decoded.title, 'Morning irrigation');
    expect(decoded.displayTitle, 'Morning irrigation');
    expect(decoded.userId, 'owner-1');
  });

  test('keeps legacy unlinked records readable', () {
    final record = FarmRecord.fromJson({
      'id': 'legacy-1',
      'userId': 'owner-1',
      'type': 'observation',
      'cropName': 'Tomato',
      'date': '2026-01-01T00:00:00.000',
      'description': 'Legacy observation',
      'createdAt': '2026-01-01T00:00:00.000',
      'updatedAt': '2026-01-01T00:00:00.000',
    });

    expect(record.greenhousePlanId, isNull);
    expect(record.displayTitle, 'Legacy observation');
  });
}
