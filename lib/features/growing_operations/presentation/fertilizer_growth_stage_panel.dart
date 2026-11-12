import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../domain/fertilizer_growth_stage.dart';
import '../domain/fertilizer_schedule_repository.dart';
import 'fertilizer_ui_components.dart';

class FertilizerGrowthStagePanel extends StatelessWidget {
  const FertilizerGrowthStagePanel({
    required this.crop,
    this.now,
    super.key,
  });

  final FeedingCrop crop;
  final DateTime? now;

  String _stageLabel(AppLocalizations l10n, FertilizerGrowthStage stage) =>
      l10n.text('fertilizerStage${stage.name[0].toUpperCase()}'
          '${stage.name.substring(1)}');

  String _dayCount(AppLocalizations l10n, int day, int total) => l10n
      .text('fertilizerStageDayCount')
      .replaceAll('{day}', '$day')
      .replaceAll('{total}', '$total');

  String _dayRange(AppLocalizations l10n, int start, int end) => l10n
      .text('fertilizerStageDaysRange')
      .replaceAll('{start}', '$start')
      .replaceAll('{end}', '$end');

  @override
  Widget build(BuildContext context) {
    if (!crop.hasGrowthCycle) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final today = now ?? DateTime.now();
    final progress = FertilizerGrowthStageProgress.calculate(
      plantedAt: crop.plantedAt!,
      durationDays: crop.durationDays!,
      now: today,
    );
    final stage = progress.stage;
    final progressPercent = (progress.progress * 100).round();
    final dayOffset = (progress.dayNumber - 1).clamp(0, progress.durationDays);
    final week = dayOffset ~/ 7 + 1;
    final reviewDate = today.add(
      Duration(days: 7 - (progress.dayNumber - 1).clamp(0, 6)),
    );
    final green = Theme.of(context).colorScheme.primary;

    return FertilizerSurfaceCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        key: const Key('fertilizer-growth-stage-expansion'),
        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.text('fertilizerStageTimeline'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: FertilizerUiTheme.darkGreen,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    progress.isPrePlanting
                        ? l10n.text('fertilizerStagePrePlanting')
                        : _stageLabel(l10n, stage!),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: FertilizerUiTheme.darkGreen,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Text(
                  progress.isComplete
                      ? l10n.text('complete')
                      : _dayCount(
                          l10n,
                          progress.dayNumber.clamp(1, progress.durationDays),
                          progress.durationDays,
                        ),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: FertilizerUiTheme.secondaryText,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Semantics(
              label: l10n.text('progressLabel'),
              value: '$progressPercent%',
              child: LinearProgressIndicator(
                value: progress.progress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(8),
                color: green,
                backgroundColor: const Color(0xFFE8F5E9),
              ),
            ),
          ],
        ),
        children: [
          Text(
            l10n.text('fertilizerStageEstimateNote'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: FertilizerUiTheme.secondaryText,
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 12),
          for (final window in progress.windows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    window.stage == stage
                        ? Icons.radio_button_checked
                        : Icons.circle_outlined,
                    size: 18,
                    color:
                        window.stage == stage ? green : const Color(0xFF91A193),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _stageLabel(l10n, window.stage),
                      style: TextStyle(
                        fontWeight: window.stage == stage
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    _dayRange(l10n, window.startDay, window.endDay),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          if (stage != null &&
              !progress.isPrePlanting &&
              !progress.isComplete) ...[
            const Divider(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.text('fertilizerWeeklyPlan'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: FertilizerUiTheme.darkGreen,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Chip(
                  label: Text(l10n.text('fertilizerSampleRecommendation')),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                      .inlineText('${_stageLabel(l10n, stage)} · ') +
                  '${l10n.text('weekNumber').replaceAll('{n}', '$week')}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            _SampleFact(
              label: l10n.text('fertilizerSampleProductLabel'),
              value: 'NPK 20-20-20',
            ),
            _SampleFact(
              label: l10n.text('fertilizerSampleRateLabel'),
              value: '1 g/L',
            ),
            _SampleFact(
              label: l10n.text('fertilizerSampleVolumeLabel'),
              value: '250 ml',
            ),
            _SampleFact(
              label: l10n.text('fertilizerSampleDateLabel'),
              value: MaterialLocalizations.of(context)
                  .formatMediumDate(reviewDate),
            ),
            const SizedBox(height: 8),
            Text(l10n.text('fertilizerSampleReason')),
            const SizedBox(height: 8),
            Text(
              l10n.text('fertilizerSampleDisclaimer'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF72551C),
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SampleFact extends StatelessWidget {
  const _SampleFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(label)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
}
