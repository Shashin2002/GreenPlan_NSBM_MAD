enum FertilizerGrowthStage { seedling, vegetative, flowering, fruiting }

class FertilizerGrowthStageWindow {
  const FertilizerGrowthStageWindow({
    required this.stage,
    required this.startDay,
    required this.endDay,
  });

  final FertilizerGrowthStage stage;
  final int startDay;
  final int endDay;
}

class FertilizerGrowthStageProgress {
  FertilizerGrowthStageProgress._({
    required this.durationDays,
    required this.dayNumber,
    required this.progress,
    required this.stage,
    required this.isPrePlanting,
    required this.isComplete,
    required this.windows,
  });

  factory FertilizerGrowthStageProgress.calculate({
    required DateTime plantedAt,
    required int durationDays,
    DateTime? now,
  }) {
    if (durationDays <= 0) {
      throw ArgumentError.value(durationDays, 'durationDays');
    }

    final today = now ?? DateTime.now();
    final plantedDay = DateTime(plantedAt.year, plantedAt.month, plantedAt.day);
    final currentDay = DateTime(today.year, today.month, today.day);
    final elapsedDays = currentDay.difference(plantedDay).inDays;
    final isPrePlanting = elapsedDays < 0;
    final dayNumber = isPrePlanting ? 0 : elapsedDays + 1;
    final isComplete = dayNumber >= durationDays;
    final completedDays = dayNumber.clamp(0, durationDays);
    final stageIndex = isPrePlanting
        ? null
        : (((completedDays - 1) * FertilizerGrowthStage.values.length) ~/
                durationDays)
            .clamp(0, FertilizerGrowthStage.values.length - 1);
    final windows = List<FertilizerGrowthStageWindow>.generate(
      FertilizerGrowthStage.values.length,
      (index) {
        final startDay =
            (durationDays * index ~/ FertilizerGrowthStage.values.length) + 1;
        final endDay =
            durationDays * (index + 1) ~/ FertilizerGrowthStage.values.length;
        return FertilizerGrowthStageWindow(
          stage: FertilizerGrowthStage.values[index],
          startDay: startDay,
          endDay: endDay < startDay ? startDay : endDay,
        );
      },
      growable: false,
    );

    return FertilizerGrowthStageProgress._(
      durationDays: durationDays,
      dayNumber: dayNumber,
      progress: completedDays / durationDays,
      stage:
          stageIndex == null ? null : FertilizerGrowthStage.values[stageIndex],
      isPrePlanting: isPrePlanting,
      isComplete: isComplete,
      windows: windows,
    );
  }

  final int durationDays;
  final int dayNumber;
  final double progress;
  final FertilizerGrowthStage? stage;
  final bool isPrePlanting;
  final bool isComplete;
  final List<FertilizerGrowthStageWindow> windows;
}
