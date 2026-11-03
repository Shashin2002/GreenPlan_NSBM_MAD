import 'harvest_models.dart';

class HarvestForecast {
  const HarvestForecast({
    required this.cropType,
    this.cropId,
    this.cropEmoji,
    required this.plotName,
    required this.nextDate,
    required this.intervalDays,
    required this.averageYieldKg,
    required this.confidence,
    required this.sampleCount,
  });

  final String cropType;
  final String? cropId;
  final String? cropEmoji;
  final String plotName;
  final DateTime nextDate;
  final int intervalDays;
  final double averageYieldKg;
  final int confidence;
  final int sampleCount;

  String get key =>
      '${cropId?.isNotEmpty == true ? 'id:$cropId' : cropType.toLowerCase()}\u0000$plotName';

  List<DateTime> get nextFourDates => [
        for (var index = 0; index < 4; index++)
          nextDate.add(Duration(days: intervalDays * index)),
      ];
}

class HarvestPredictionEngine {
  static List<HarvestForecast> forecast(List<Harvest> harvests) {
    final grouped = <String, List<Harvest>>{};
    for (final harvest in harvests) {
      final key = '${harvest.cropKey}\u0000${harvest.plotName}';
      grouped.putIfAbsent(key, () => []).add(harvest);
    }

    final forecasts = <HarvestForecast>[];
    for (final group in grouped.values) {
      group.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      if (group.length < 2) continue;
      final recent = group.length > 6 ? group.sublist(group.length - 6) : group;
      final intervals = <int>[
        for (var index = 1; index < recent.length; index++)
          recent[index].dateTime.difference(recent[index - 1].dateTime).inDays,
      ].where((days) => days > 0).toList();
      if (intervals.isEmpty) continue;
      final averageInterval =
          intervals.reduce((sum, days) => sum + days) / intervals.length;
      final meanYield = recent.fold<double>(
            0,
            (total, harvest) => total + harvest.weightKg,
          ) /
          recent.length;
      final deviation = intervals.fold<double>(
            0,
            (total, days) => total + (days - averageInterval).abs(),
          ) /
          intervals.length;
      final consistency =
          (1 - deviation / averageInterval).clamp(0.5, 1.0).toDouble();
      final sampleConfidence = (55 + (recent.length - 1) * 7).clamp(55, 90);
      final confidence = (sampleConfidence * consistency).round().clamp(50, 90);
      final last = recent.last;
      final intervalDays = averageInterval.round().clamp(1, 365);
      forecasts.add(
        HarvestForecast(
          cropType: last.cropType,
          cropId: last.cropId,
          cropEmoji: last.displayCropEmoji,
          plotName: last.plotName,
          nextDate: last.dateTime.add(Duration(days: intervalDays)),
          intervalDays: intervalDays,
          averageYieldKg: meanYield,
          confidence: confidence,
          sampleCount: recent.length,
        ),
      );
    }
    forecasts.sort((a, b) => a.nextDate.compareTo(b.nextDate));
    return forecasts;
  }

  static double? historicalAccuracy(List<Harvest> harvests) {
    final grouped = <String, List<Harvest>>{};
    for (final harvest in harvests) {
      final key = '${harvest.cropKey}\u0000${harvest.plotName}';
      grouped.putIfAbsent(key, () => []).add(harvest);
    }
    final scores = <double>[];
    for (final group in grouped.values) {
      group.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      for (var index = 2; index < group.length; index++) {
        final history = group.sublist(index > 6 ? index - 6 : 0, index);
        final intervals = <int>[
          for (var sample = 1; sample < history.length; sample++)
            history[sample]
                .dateTime
                .difference(history[sample - 1].dateTime)
                .inDays,
        ].where((days) => days > 0).toList();
        if (intervals.isEmpty) continue;
        final interval =
            intervals.reduce((sum, days) => sum + days) / intervals.length;
        final averageYield = history.fold<double>(
              0,
              (sum, harvest) => sum + harvest.weightKg,
            ) /
            history.length;
        final actual = group[index];
        final predictedDate = history.last.dateTime.add(
          Duration(days: interval.round()),
        );
        final dateError =
            predictedDate.difference(actual.dateTime).inDays.abs() / interval;
        final yieldError = averageYield <= 0
            ? 0
            : (averageYield - actual.weightKg).abs() / averageYield;
        scores.add(
          (100 * (1 - (dateError * 0.6 + yieldError * 0.4)))
              .clamp(0, 100)
              .toDouble(),
        );
      }
    }
    if (scores.isEmpty) return null;
    return scores.reduce((sum, score) => sum + score) / scores.length;
  }
}
