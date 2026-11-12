import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_mixing_timer.dart';
import '../domain/fertilizer_recipe.dart';
import 'fertilizer_ui_components.dart';

class FertilizerMixingTimerPage extends StatefulWidget {
  const FertilizerMixingTimerPage({
    required this.product,
    required this.calculation,
    required this.secondsPerBatch,
    super.key,
  });

  final FertilizerProduct product;
  final FertilizerMixCalculation calculation;
  final int secondsPerBatch;

  @override
  State<FertilizerMixingTimerPage> createState() =>
      _FertilizerMixingTimerPageState();
}

class _FertilizerMixingTimerPageState extends State<FertilizerMixingTimerPage> {
  late final FertilizerMixingTimer _timer;

  @override
  void initState() {
    super.initState();
    _timer = FertilizerMixingTimer(
      stepCount: widget.calculation.batches.length,
      stepDuration: Duration(seconds: widget.secondsPerBatch),
    );
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  String _textForBatch(AppLocalizations l10n, int batch) =>
      l10n.text('fertilizerTimerBatch').replaceAll('{n}', '${batch + 1}');

  String _progressLabel(AppLocalizations l10n) => l10n
      .text('fertilizerTimerProgress')
      .replaceAll(
        '{step}',
        '${_timer.isComplete ? _timer.stepCount : _timer.currentStep + 1}',
      )
      .replaceAll('{total}', '${_timer.stepCount}');

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _advance({required bool skip}) async {
    if (skip) {
      _timer.skipToNext();
    } else {
      _timer.nextStep();
    }
    if (_timer.isComplete) await _confirmCompletion();
  }

  Future<void> _confirmCompletion() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.text('fertilizerTimerFinishTitle')),
        content: Text(l10n.text('fertilizerTimerFinishBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.text('fertilizerTimerDone')),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    Navigator.of(context).pop();
  }

  Widget _batchDetails(BuildContext context, int index) {
    final l10n = AppLocalizations.of(context);
    final batch = widget.calculation.batches[index];
    final number = NumberFormat('#,##0.##');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.product.displayName),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context)
                  .inlineText('${l10n.text('fertilizerTimerWaterAmount')}: ') +
              '${number.format(batch.waterLitres)} L',
        ),
        Text(
          AppLocalizations.of(context).inlineText(
                  '${l10n.text('fertilizerTimerFertilizerAmount')}: ') +
              '${number.format(batch.fertilizerGrams)} g',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.text('fertilizerMixingTimer')),
        backgroundColor: FertilizerUiTheme.primary,
        foregroundColor: Colors.white,
      ),
      backgroundColor: FertilizerUiTheme.pageBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: AnimatedBuilder(
              animation: _timer,
              builder: (context, _) {
                final currentStep = _timer.currentStep;
                final complete = _timer.isComplete;
                final progress = _timer.completedSteps / _timer.stepCount;
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    FertilizerSurfaceCard(
                      padding: const EdgeInsets.all(22),
                      borderRadius: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            complete
                                ? l10n.text('fertilizerTimerFinishTitle')
                                : _textForBatch(l10n, currentStep),
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: const Color(0xFF1B5E20),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(_progressLabel(l10n)),
                          const SizedBox(height: 8),
                          Semantics(
                            label: _progressLabel(l10n),
                            value: '${(progress * 100).round()}%',
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(8),
                              color: colors.primary,
                              backgroundColor: const Color(0xFFE8F5E9),
                            ),
                          ),
                          if (!complete) ...[
                            const SizedBox(height: 18),
                            _batchDetails(context, currentStep),
                            const SizedBox(height: 16),
                            Center(
                              child: Semantics(
                                liveRegion: true,
                                label: l10n.text('fertilizerTimerElapsed'),
                                child: Text(
                                  _formatTime(_timer.remaining),
                                  key: const Key('mixing-timer-countdown'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1B5E20),
                                        fontFamily: 'monospace',
                                      ),
                                ),
                              ),
                            ),
                            if (currentStep + 1 < _timer.stepCount) ...[
                              const SizedBox(height: 12),
                              Text(l10n.text('fertilizerTimerUpcoming')),
                              Text(_textForBatch(l10n, currentStep + 1)),
                            ],
                          ],
                          const SizedBox(height: 16),
                          Text(
                            l10n.text('fertilizerTimerInstructions'),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (complete)
                      FilledButton.icon(
                        key: const Key('mixing-timer-finish'),
                        onPressed: _confirmCompletion,
                        icon: const Icon(Icons.check),
                        label: Text(l10n.text('fertilizerTimerDone')),
                      )
                    else ...[
                      FilledButton.icon(
                        key: const Key('mixing-timer-toggle'),
                        onPressed: _timer.isElapsed
                            ? null
                            : () {
                                if (_timer.isRunning) {
                                  _timer.pause();
                                } else {
                                  _timer.start();
                                }
                              },
                        icon: Icon(
                          _timer.isRunning ? Icons.pause : Icons.play_arrow,
                        ),
                        label: Text(
                          _timer.isRunning
                              ? l10n.text('fertilizerTimerPause')
                              : _timer.remaining ==
                                      Duration(
                                        seconds: widget.secondsPerBatch,
                                      )
                                  ? l10n.text('fertilizerTimerStart')
                                  : l10n.text('fertilizerTimerResume'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        key: const Key('mixing-timer-next'),
                        onPressed: _timer.isElapsed
                            ? () => _advance(skip: false)
                            : null,
                        child: Text(l10n.text('fertilizerTimerNext')),
                      ),
                      TextButton(
                        key: const Key('mixing-timer-skip'),
                        onPressed: () => _advance(skip: true),
                        child: Text(l10n.text('fertilizerTimerSkip')),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
