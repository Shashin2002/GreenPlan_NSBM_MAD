import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_estimates.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';

void main() {
  group('GreenhousePlan', () {
    test('calculates area and round-trips cloud data without local photos', () {
      final plan = _plan().copyWith(landPhotoPreviewBase64: 'local-preview');

      expect(plan.areaSquareMeters, 72);
      final cloudJson = plan.toJson();
      expect(cloudJson.containsKey('landPhotoPreviewBase64'), isFalse);

      final decoded = GreenhousePlan.fromJson(cloudJson);
      expect(decoded, isNotNull);
      expect(decoded!.areaSquareMeters, 72);
      expect(decoded.landPhotoPreviewBase64, isNull);
      expect(decoded.budgetLkr, 250000);
    });

    test('keeps bounded photo previews in local JSON only', () {
      final plan = _plan().copyWith(landPhotoPreviewBase64: 'local-preview');

      expect(
        GreenhousePlan.fromJson(
          plan.toJson(includeLocalPhotoPreview: true),
        )?.landPhotoPreviewBase64,
        'local-preview',
      );
      expect(
        GreenhousePlan.fromJson(plan.toJson())?.landPhotoPreviewBase64,
        isNull,
      );
    });

    test('loads legacy plans with safe designer defaults', () {
      final legacy = _plan().toJson()
        ..remove('aisleWidthMeters')
        ..remove('growingSystem')
        ..remove('templateId')
        ..remove('lifecycle');
      final decoded = GreenhousePlan.fromJson(legacy);

      expect(decoded, isNotNull);
      expect(decoded!.aisleWidthMeters, 0);
      expect(decoded.growingSystem, 'Pots / Grow Bags');
      expect(decoded.lifecycle, GreenhousePlanLifecycle.draft);
    });

    test('rejects invalid coordinates, dimensions, and layout counts', () {
      expect(
        GreenhousePlanValidator.validateCoordinates(91, 0),
        isNotNull,
      );
      expect(
        GreenhousePlanValidator.validateCoordinates(0, double.nan),
        isNotNull,
      );
      expect(
        GreenhousePlanValidator.validateDimensions(
          lengthMeters: 12,
          widthMeters: 0,
          heightMeters: 2,
          budgetThousandsLkr: 250,
        ),
        isNotNull,
      );
      expect(
        GreenhousePlanValidator.validateLayout(
          const GreenhouseLayout(
            rows: 1000,
            columns: 1000,
            tiers: 20,
            plantSpacingMeters: 0.5,
            rowSpacingMeters: 0.75,
          ),
        ),
        isNotNull,
      );
    });
  });

  group('GreenhouseEstimates', () {
    test('derives planting positions and drip materials from configured layout',
        () {
      final plan = _plan();
      final irrigation = GreenhouseEstimates.irrigationFor(plan);
      final materials = GreenhouseEstimates.materialsFor(plan);

      expect(plan.layout.plantCount, 288);
      expect(irrigation.lateralCount, 8);
      expect(irrigation.lateralLengthMeters, 96);
      expect(irrigation.emitterCount, 288);
      expect(materials.firstWhere((item) => item.id == 'gi_pipe').quantity, 18);
      expect(
        materials.firstWhere((item) => item.id == 'uv_polythene').quantity,
        158.4,
      );
    });

    test('does not invent sprinkler quantities or supplier prices', () {
      final plan = _plan().copyWith(
        irrigationMethod: GreenhouseIrrigationMethod.sprinkler,
      );
      final estimate = GreenhouseEstimates.irrigationFor(plan);

      expect(estimate.isQuantified, isFalse);
      expect(estimate.emitterCount, isNull);
      expect(
        estimate.assumptions,
        contains('no quantity is estimated'),
      );
      expect(GreenhouseEstimates.materialsFor(plan), isNotEmpty);
    });

    test('calculates crop progress and sums actual harvest records', () {
      final plantedAt = DateTime(2026);
      final crop = GreenhouseCropCycle(
        name: 'Tomato',
        plantedAt: plantedAt,
        durationDays: 100,
      );
      final progress = GreenhouseEstimates.cropProgressPercent(
        crop,
        now: plantedAt.add(const Duration(days: 50)),
      );
      final harvest = GreenhouseActivity(
        id: 'harvest',
        type: 'harvest',
        title: 'Harvest',
        description: 'Actual weight',
        occurredAt: plantedAt,
        quantity: 12.5,
        unit: 'kg',
      );
      final watering = GreenhouseActivity(
        id: 'watering',
        type: 'watering',
        title: 'Watered',
        description: 'Grower log',
        occurredAt: plantedAt,
        quantity: 99,
        unit: 'L',
      );

      expect(progress, 50);
      expect(
        GreenhouseEstimates.harvestedKilograms([harvest, watering]),
        12.5,
      );
    });
  });
}

GreenhousePlan _plan() {
  final now = DateTime(2026);
  return GreenhousePlan(
    id: 'plan-1',
    ownerUid: 'owner-1',
    name: 'North greenhouse',
    lengthMeters: 12,
    widthMeters: 6,
    heightMeters: 2,
    budgetLkr: 250000,
    orientation: GreenhouseOrientation.northSouth,
    irrigationMethod: GreenhouseIrrigationMethod.drip,
    layout: const GreenhouseLayout(
      rows: 8,
      columns: 18,
      tiers: 2,
      plantSpacingMeters: 0.5,
      rowSpacingMeters: 0.75,
    ),
    location: const GreenhouseFarmLocation(
      latitude: 6.9271,
      longitude: 79.8612,
      climateZone: GreenhouseClimateZone.tropical,
      waterSource: GreenhouseWaterSource.well,
    ),
    createdAt: now,
    updatedAt: now,
  );
}
