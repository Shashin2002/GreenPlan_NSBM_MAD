import 'greenhouse_plan.dart';

class GreenhouseStructureSuggestion {
  const GreenhouseStructureSuggestion({
    required this.name,
    required this.reason,
    required this.disclaimer,
  });

  final String name;
  final String reason;
  final String disclaimer;
}

class GreenhouseIrrigationEstimate {
  const GreenhouseIrrigationEstimate({
    required this.method,
    required this.lateralCount,
    required this.lateralLengthMeters,
    required this.emitterCount,
    required this.assumptions,
  });

  final GreenhouseIrrigationMethod method;
  final int? lateralCount;
  final double? lateralLengthMeters;
  final int? emitterCount;
  final String assumptions;

  bool get isQuantified => lateralCount != null;
}

class GreenhouseEstimates {
  static GreenhouseStructureSuggestion structureFor(
    GreenhouseClimateZone climateZone,
  ) {
    final (name, reason) = switch (climateZone) {
      GreenhouseClimateZone.tropical => (
          'Naturally ventilated greenhouse',
          'The selected tropical climate makes passive ventilation a planning priority.',
        ),
      GreenhouseClimateZone.highland => (
          'Protected greenhouse structure',
          'The selected highland climate favors a protected growing environment.',
        ),
      GreenhouseClimateZone.dryZone => (
          'Shade-assisted greenhouse',
          'The selected dry-zone climate makes shade and water planning important.',
        ),
    };
    return GreenhouseStructureSuggestion(
      name: name,
      reason: reason,
      disclaimer:
          'Rule-based planning suggestion only; confirm structural design and local wind, drainage, and building requirements with a qualified supplier.',
    );
  }

  static GreenhouseIrrigationEstimate irrigationFor(GreenhousePlan plan) {
    if (plan.irrigationMethod == GreenhouseIrrigationMethod.drip) {
      return GreenhouseIrrigationEstimate(
        method: plan.irrigationMethod,
        lateralCount: plan.layout.rows,
        lateralLengthMeters: plan.layout.rows * plan.lengthMeters,
        emitterCount: plan.layout.plantCount,
        assumptions:
            'Planning estimate: one drip lateral per row and one emitter per configured plant position. Verify pressure, flow, filtration, and emitter spacing with a supplier.',
      );
    }
    if (plan.irrigationMethod == GreenhouseIrrigationMethod.sprinkler) {
      return GreenhouseIrrigationEstimate(
        method: plan.irrigationMethod,
        lateralCount: null,
        lateralLengthMeters: null,
        emitterCount: null,
        assumptions:
            'A reliable sprinkler count needs user-selected head spacing, flow, and pressure; no quantity is estimated.',
      );
    }
    return GreenhouseIrrigationEstimate(
      method: plan.irrigationMethod,
      lateralCount: null,
      lateralLengthMeters: null,
      emitterCount: null,
      assumptions:
          'Manual watering is selected. Equipment quantities are not estimated.',
    );
  }

  static List<GreenhousePlanMaterial> materialsFor(GreenhousePlan plan) {
    final frameCount = (plan.lengthMeters / 2).ceil() + 1;
    final framePipeMeters =
        frameCount * (plan.widthMeters + 2 * plan.heightMeters) +
            3 * plan.lengthMeters;
    final pipeLengths = (framePipeMeters / 6).ceilToDouble();
    final envelopeSquareMeters = (2 * plan.lengthMeters * plan.heightMeters) +
        (2 * plan.widthMeters * plan.heightMeters) +
        (plan.lengthMeters * plan.widthMeters);
    final polytheneSquareMeters = envelopeSquareMeters * 1.1;
    final shadeNetSquareMeters = plan.lengthMeters * plan.heightMeters * 1.1;
    return [
      GreenhousePlanMaterial(
        id: 'gi_pipe',
        name: 'Galvanized iron pipe',
        specification: '6 m lengths; frame spacing assumed at 2 m',
        quantity: pipeLengths,
        unit: 'lengths',
        selected: true,
      ),
      GreenhousePlanMaterial(
        id: 'uv_polythene',
        name: 'UV polythene',
        specification: 'Surface-area estimate with 10% overlap allowance',
        quantity: _roundToOneDecimal(polytheneSquareMeters),
        unit: 'm²',
        selected: true,
      ),
      GreenhousePlanMaterial(
        id: 'shade_net',
        name: 'Shade net',
        specification: 'One long-side estimate with 10% overlap allowance',
        quantity: _roundToOneDecimal(shadeNetSquareMeters),
        unit: 'm²',
        selected: false,
      ),
      GreenhousePlanMaterial(
        id: 'drip_emitters',
        name: 'Drip emitters',
        specification: 'One emitter per configured plant position',
        quantity: plan.layout.plantCount.toDouble(),
        unit: 'units',
        selected: plan.irrigationMethod == GreenhouseIrrigationMethod.drip,
      ),
    ];
  }

  static double? cropProgressPercent(
    GreenhouseCropCycle? crop, {
    DateTime? now,
  }) {
    if (crop == null) return null;
    final current = now ?? DateTime.now();
    final elapsedDays = current.difference(crop.plantedAt).inSeconds / 86400;
    return (elapsedDays / crop.durationDays * 100).clamp(0, 100).toDouble();
  }

  static double harvestedKilograms(Iterable<GreenhouseActivity> activities) {
    return activities
        .where(
          (activity) => activity.type == 'harvest' && activity.unit == 'kg',
        )
        .fold<double>(
          0,
          (total, activity) => total + (activity.quantity ?? 0),
        );
  }

  static double _roundToOneDecimal(double value) =>
      (value * 10).roundToDouble() / 10;
}
