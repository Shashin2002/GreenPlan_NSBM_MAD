import '../../core/models/farm_record.dart';

enum AnalyticsPeriod {
  week('This week', 7),
  month('This month', 30),
  season('Season', 90),
  year('Year', 365);

  const AnalyticsPeriod(this.label, this.days);
  final String label;
  final int days;
}

class YieldBucket {
  YieldBucket(this.date, this.label);
  final DateTime date;
  final String label;
  double kg = 0;
}

/// Rolling calendar-day windows, including today; financial totals never mix currencies.
class AnalyticsSummary {
  AnalyticsSummary(
    List<FarmRecord> source,
    this.period,
    this.currency,
    DateTime now,
  ) {
    end = DateTime(now.year, now.month, now.day + 1);
    start = end.subtract(Duration(days: period.days));
    records = source
        .where((r) => !r.date.isBefore(start) && r.date.isBefore(end))
        .toList();
    final previousStart = start.subtract(Duration(days: period.days));
    final previous = source.where(
      (r) => !r.date.isBefore(previousStart) && r.date.isBefore(start),
    );
    previousYield = previous
        .where((r) => r.type == RecordType.harvest)
        .fold(0.0, (sum, r) => sum + kilograms(r));
    previousLoss = previous
        .where((r) => r.type == RecordType.loss)
        .fold(0.0, (sum, r) => sum + kilograms(r));
    previousRevenue = previous
        .where((r) => r.type == RecordType.income && r.currency == currency)
        .fold(0.0, (sum, r) => sum + (r.amount ?? 0));
    final count = period == AnalyticsPeriod.week
        ? 7
        : period == AnalyticsPeriod.month
            ? 6
            : 12;
    for (var i = 0; i < count; i++) {
      final date = start.add(Duration(days: (period.days * i / count).floor()));
      buckets.add(
        YieldBucket(
          date,
          period == AnalyticsPeriod.week
              ? [
                  'Mon',
                  'Tue',
                  'Wed',
                  'Thu',
                  'Fri',
                  'Sat',
                  'Sun',
                ][date.weekday - 1]
              : '${date.day}/${date.month}',
        ),
      );
    }
    for (final r in records) {
      if (r.type == RecordType.loss) lossKg += kilograms(r);
      final kg = r.type == RecordType.harvest ? kilograms(r) : 0.0;
      yieldKg += kg;
      if (r.type == RecordType.harvest &&
          kg == 0 &&
          (r.harvestQuantity ?? 0) > 0) {
        excludedUnits++;
      }
      if (kg > 0) {
        final name =
            r.cropName.trim().isEmpty ? 'Unspecified crop' : r.cropName.trim();
        cropYield[name] = (cropYield[name] ?? 0) + kg;
        final index = buckets.lastIndexWhere((b) => !r.date.isBefore(b.date));
        if (index >= 0) buckets[index].kg += kg;
      }
      if (r.currency == currency) {
        if (r.type == RecordType.income) revenue += r.amount ?? 0;
        if (r.type == RecordType.expense ||
            r.type == RecordType.input ||
            r.type == RecordType.labor) costs += r.amount ?? 0;
      }
      final quality = r.qualityRating;
      if (r.type == RecordType.harvest &&
          quality != null &&
          quality >= 1 &&
          quality <= 5) {
        ratings.add(quality);
      }
    }
  }
  final AnalyticsPeriod period;
  final String currency;
  late final DateTime start, end;
  late final List<FarmRecord> records;
  double yieldKg = 0,
      revenue = 0,
      costs = 0,
      previousYield = 0,
      previousRevenue = 0,
      lossKg = 0,
      previousLoss = 0;
  int excludedUnits = 0;
  final buckets = <YieldBucket>[];
  final cropYield = <String, double>{};
  final ratings = <double>[];
  double get profit => revenue - costs;
  double? get roi => costs > 0 ? profit / costs * 100 : null;
  double? get qualityScore => ratings.isEmpty
      ? null
      : ratings.reduce((a, b) => a + b) / ratings.length * 2;
  static double kilograms(FarmRecord r) {
    if (r.type != RecordType.harvest && r.type != RecordType.loss) return 0;
    final q = r.harvestQuantity ?? 0;
    if (!q.isFinite || q <= 0) return 0;
    return switch (r.harvestUnit?.trim().toLowerCase()) {
      'kg' || 'kilogram' || 'kilograms' => q,
      'g' || 'gram' || 'grams' => q / 1000,
      't' || 'ton' || 'tons' || 'tonne' || 'tonnes' => q * 1000,
      _ => 0,
    };
  }

  String get insight {
    if (yieldKg == 0) {
      return 'Add harvest records to discover your strongest harvest periods.';
    }
    final best = buckets.reduce((a, b) => a.kg >= b.kg ? a : b);
    return '${best.label} had the highest recorded harvest: ${best.kg.toStringAsFixed(1)} kg. '
        'Compare more periods before changing your harvest schedule.';
  }

  String toCsv() {
    String cell(Object? value) =>
        '"${(value ?? '').toString().replaceAll('"', '""')}"';
    // Prefix formula-like text so opening the CSV cannot execute spreadsheet formulas.
    String safe(Object? value) {
      final text = (value ?? '').toString();
      return cell(RegExp(r'^\s*[=+@\-]').hasMatch(text) ? "'$text" : text);
    }

    return [
      'Date,Type,Crop,Amount,Currency,Harvest quantity,Harvest unit',
      ...records.map(
        (r) => [
          r.date.toIso8601String(),
          r.type.name,
          r.cropName,
          r.amount,
          r.currency,
          r.harvestQuantity,
          r.harvestUnit,
        ].map(safe).join(','),
      ),
    ].join('\r\n');
  }
}
