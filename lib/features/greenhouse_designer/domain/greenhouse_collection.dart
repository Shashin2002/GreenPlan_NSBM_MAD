import 'greenhouse_estimates.dart';
import 'greenhouse_plan.dart';

enum GreenhouseListFilter { all, drafts, completed }

class GreenhouseCollection {
  const GreenhouseCollection._();

  static GreenhousePlanLifecycle lifecycleOf(GreenhousePlan plan) =>
      plan.lifecycle;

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
    final lifecycle = filter == GreenhouseListFilter.drafts
        ? GreenhousePlanLifecycle.draft
        : GreenhousePlanLifecycle.completed;
    return plans.where((plan) => lifecycleOf(plan) == lifecycle).toList();
  }

  static Map<GreenhouseListFilter, int> counts(Iterable<GreenhousePlan> plans) {
    final allPlans = plans.toList();
    return {
      GreenhouseListFilter.all: allPlans.length,
      GreenhouseListFilter.drafts: allPlans
          .where((plan) => lifecycleOf(plan) == GreenhousePlanLifecycle.draft)
          .length,
      GreenhouseListFilter.completed: allPlans
          .where(
            (plan) => lifecycleOf(plan) == GreenhousePlanLifecycle.completed,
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
