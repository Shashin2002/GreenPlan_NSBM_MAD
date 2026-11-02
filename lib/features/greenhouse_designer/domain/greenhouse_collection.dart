import 'greenhouse_estimates.dart';
import 'greenhouse_plan.dart';

enum GreenhouseListFilter { all, growing, planned }

enum GreenhouseDisplayStatus { growing, planned }

class GreenhouseCollection {
  const GreenhouseCollection._();

  // The persisted model has crop cycles, but no greenhouse lifecycle status.
  static GreenhouseDisplayStatus statusOf(GreenhousePlan plan) =>
      plan.activeCrop == null || plan.activeCrop!.endedAt != null
          ? GreenhouseDisplayStatus.planned
          : GreenhouseDisplayStatus.growing;

  static List<GreenhousePlan> search(
    Iterable<GreenhousePlan> plans,
    String query,
  ) {
    final normalizedQuery = query.trim().toLowerCase();
    final results = plans.where((plan) {
      if (normalizedQuery.isEmpty) return true;
      final structure =
          GreenhouseEstimates.structureFor(plan.location.climateZone);
      final searchableText = [
        plan.name,
        if (plan.activeCrop != null) plan.activeCrop!.name,
        ...plan.cropHistory.map((crop) => crop.name),
        structure.name,
        plan.irrigationMethod.label,
        plan.location.climateZone.label,
        plan.location.latitude.toString(),
        plan.location.longitude.toString(),
      ].join(' ').toLowerCase();
      return searchableText.contains(normalizedQuery);
    }).toList()
      ..sort((first, second) {
        final byName =
            first.name.toLowerCase().compareTo(second.name.toLowerCase());
        if (byName != 0) return byName;
        return second.createdAt.compareTo(first.createdAt);
      });
    return results;
  }

  static List<GreenhousePlan> filter(
    Iterable<GreenhousePlan> plans,
    GreenhouseListFilter filter,
  ) {
    if (filter == GreenhouseListFilter.all) return List.of(plans);
    return plans
        .where(
          (plan) =>
              (filter == GreenhouseListFilter.growing) ==
              (statusOf(plan) == GreenhouseDisplayStatus.growing),
        )
        .toList();
  }

  static Map<GreenhouseListFilter, int> counts(Iterable<GreenhousePlan> plans) {
    final allPlans = plans.toList();
    return {
      GreenhouseListFilter.all: allPlans.length,
      GreenhouseListFilter.growing: allPlans
          .where(
            (plan) => statusOf(plan) == GreenhouseDisplayStatus.growing,
          )
          .length,
      GreenhouseListFilter.planned: allPlans
          .where(
            (plan) => statusOf(plan) == GreenhouseDisplayStatus.planned,
          )
          .length,
    };
  }

  static int pendingTaskCount(GreenhousePlan plan, {DateTime? now}) {
    final current = now ?? DateTime.now();
    return plan.activities
        .where(
          (activity) =>
              activity.type == 'task' && activity.occurredAt.isAfter(current),
        )
        .length;
  }
}
