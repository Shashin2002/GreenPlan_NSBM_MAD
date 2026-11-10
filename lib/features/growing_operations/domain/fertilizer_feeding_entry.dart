import 'fertilizer_mix_calculation.dart';
import 'fertilizer_recipe.dart';

enum FeedingStatus { scheduled, completed, cancelled }

/// A user-planned feeding, independent of mix preparation and crop task progress.
class FertilizerFeedingEntry {
  FertilizerFeedingEntry({
    required this.id,
    required this.cropId,
    required this.product,
    required this.parameters,
    required this.scheduledAt,
    required this.utcOffsetMinutes,
    this.cropSource = 'crops',
    this.status = FeedingStatus.scheduled,
    this.notes = '',
  }) {
    if (!['crops', 'greenhousePlans'].contains(cropSource)) {
      throw ArgumentError('Invalid crop source.');
    }
    if (id.trim().isEmpty || cropId.trim().isEmpty) {
      throw ArgumentError(
        'An entry and existing crop identifier are required.',
      );
    }
    if (notes.length > 2000) {
      throw ArgumentError('Notes must contain at most 2000 characters.');
    }
    if (utcOffsetMinutes < -840 || utcOffsetMinutes > 840) {
      throw ArgumentError('Invalid UTC offset.');
    }
    // Reuse the calculator validation and calculations, including batch semantics.
    calculation = FertilizerMixCalculation.calculate(parameters);
  }

  final String id;
  final String cropId;
  final String cropSource;
  final FertilizerProduct product;
  final FertilizerMixParameters parameters;
  final DateTime scheduledAt;
  final int utcOffsetMinutes;
  final FeedingStatus status;
  final String notes;
  late final FertilizerMixCalculation calculation;

  bool isOverdue(DateTime now) =>
      status == FeedingStatus.scheduled && scheduledAt.isBefore(now);

  String labelAt(DateTime now) => switch (status) {
        FeedingStatus.completed => 'Completed',
        FeedingStatus.cancelled => 'Cancelled',
        FeedingStatus.scheduled => isOverdue(now) ? 'Overdue' : 'Upcoming',
      };

  /// Calendar week in the device's local timezone: Monday 00:00 inclusive
  /// through next Monday 00:00 exclusive. Calendar construction respects DST.
  bool isInLocalWeek(DateTime now) {
    final local = now.toLocal();
    final start = DateTime(
      local.year,
      local.month,
      local.day - (local.weekday - DateTime.monday),
    );
    final end = DateTime(start.year, start.month, start.day + 7);
    final date = scheduledAt.toLocal();
    return !date.isBefore(start) && date.isBefore(end);
  }

  FertilizerFeedingEntry transitionTo(FeedingStatus next) {
    if (status != FeedingStatus.scheduled || next == FeedingStatus.scheduled) {
      throw StateError('Only scheduled entries can be completed or cancelled.');
    }
    return FertilizerFeedingEntry(
      id: id,
      cropId: cropId,
      cropSource: cropSource,
      product: product,
      parameters: parameters,
      scheduledAt: scheduledAt,
      utcOffsetMinutes: utcOffsetMinutes,
      status: next,
      notes: notes,
    );
  }
}
