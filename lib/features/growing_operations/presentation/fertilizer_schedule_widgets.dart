import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../domain/fertilizer_feeding_entry.dart';
import '../domain/fertilizer_mix_calculation.dart';
import 'fertilizer_ui_components.dart';

enum FeedingFilter {
  all('All'),
  upcoming('Upcoming'),
  overdue('Overdue'),
  completed('Completed'),
  cancelled('Cancelled');

  const FeedingFilter(this.label);
  final String label;

  bool matches(FertilizerFeedingEntry entry, DateTime now) => switch (this) {
        FeedingFilter.all => true,
        FeedingFilter.upcoming =>
          entry.status == FeedingStatus.scheduled && !entry.isOverdue(now),
        FeedingFilter.overdue => entry.isOverdue(now),
        FeedingFilter.completed => entry.status == FeedingStatus.completed,
        FeedingFilter.cancelled => entry.status == FeedingStatus.cancelled,
      };
}

String feedingNumber(num value) => value != 0 && value.abs() < 0.000000001
    ? value.toStringAsPrecision(8)
    : NumberFormat('#,##0.#########').format(value);

class SchedulePanel extends StatelessWidget {
  const SchedulePanel({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => FertilizerSurfaceCard(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(20),
        borderRadius: 20,
        borderColor: const Color(0xFFE1E9DE),
        child: child,
      );
}

/// Presentation of the existing calculated batches; never recalculates a dose.
class FeedingBatchSummary extends StatelessWidget {
  const FeedingBatchSummary({required this.calculation, super.key});
  final FertilizerMixCalculation calculation;
  @override
  Widget build(BuildContext context) {
    final c = calculation;
    final capacity = c.parameters.tankCapacityLitres;
    final full = c.batches.where((b) => b.waterLitres == capacity).length;
    final partial =
        c.batches.last.waterLitres < capacity ? c.batches.last : null;
    String amounts(FertilizerMixBatch b) => AppLocalizations.of(context)
            .message('deepValuelwatervaluegfertilizerecda85', {
          'value0': feedingNumber(b.waterLitres),
          'value1': feedingNumber(b.fertilizerGrams),
        });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 24,
          runSpacing: 12,
          children: [
            _metric(
              context,
              Icons.water_drop_outlined,
              AppLocalizations.of(context).message('uiTotalWater'),
              '${feedingNumber(c.waterLitres)} L',
            ),
            _metric(
              context,
              Icons.science_outlined,
              AppLocalizations.of(context).message('uiTotalFertilizer'),
              '${feedingNumber(c.fertilizerGrams)} g',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          AppLocalizations.of(context).message('uiAdditionalRefills', {
            'value0': c.totalBatches,
            'value1': AppLocalizations.of(context)
                .catalogText(c.totalBatches == 1 ? 'batch' : 'batches'),
            'value2': c.additionalRefills,
          }),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (c.totalBatches == 1)
          Text(
            AppLocalizations.of(context)
                .message('uiOneTankFillNoAdditionalRefillsNeeded'),
          )
        else ...[
          if (full > 0)
            Text(
              AppLocalizations.of(context).message(
                'uiFullBatchesEach',
                {'value0': full, 'value1': amounts(c.batches.first)},
              ),
            ),
          if (partial != null)
            Text(
              AppLocalizations.of(context)
                  .message('uiFinalPartialBatch', {'value0': amounts(partial)}),
            ),
        ],
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 8),
          title:
              Text(AppLocalizations.of(context).message('uiViewBatchDetails')),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: c.totalBatches == 1 ? 110 : 240,
              child: ListView.builder(
                primary: false,
                itemCount: c.batches.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    AppLocalizations.of(context).message(
                      'uiBatch',
                      {'value0': i + 1, 'value1': amounts(c.batches[i])},
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metric(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) =>
      Semantics(
        label: '$label: $value',
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF2E7D32)),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(
                    value,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class FeedingTimeDetails extends StatelessWidget {
  const FeedingTimeDetails({
    required this.date,
    required this.offset,
    super.key,
  });
  final DateTime date;
  final int offset;
  @override
  Widget build(BuildContext context) => ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(AppLocalizations.of(context).message('uiTimeDetails')),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)
                .message('uiCapturedUTCOffsetMinutes', {'value0': offset}),
          ),
          Text(
            AppLocalizations.of(context).message(
              'uiUTCInstant',
              {'value0': date.toUtc().toIso8601String()},
            ),
          ),
          const SizedBox(height: 8),
        ],
      );
}

class FeedingStatusLabel extends StatelessWidget {
  const FeedingStatusLabel({required this.label, super.key});
  final String label;
  @override
  Widget build(BuildContext context) {
    final color = switch (label) {
      'Overdue' => const Color(0xFF9B4515),
      'Cancelled' => const Color(0xFF59636A),
      'Completed' => const Color(0xFF236735),
      _ => const Color(0xFF286277),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
