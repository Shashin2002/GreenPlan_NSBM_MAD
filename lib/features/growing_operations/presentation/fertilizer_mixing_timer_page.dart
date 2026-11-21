import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../domain/custom_fertilizer.dart';
import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_mixing_timer.dart';
import '../domain/fertilizer_recipe.dart';
import 'fertilizer_ui_components.dart';

class FertilizerMixingTimerPage extends StatefulWidget {
  const FertilizerMixingTimerPage({
    required this.product,
    required this.calculation,
    required this.secondsPerBatch,
    this.customFertilizer,
    super.key,
  });

  final FertilizerProduct product;
  final FertilizerMixCalculation calculation;
  final int secondsPerBatch;
  final CustomFertilizer? customFertilizer;
  String get productName => customFertilizer?.name ?? product.displayName;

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

  Widget _surfaceCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(20),
  }) =>
      Card(
        margin: EdgeInsets.zero,
        elevation: 2,
        shadowColor: const Color(0x1B1B5E20),
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFDDEBDD)),
        ),
        child: Padding(padding: padding, child: child),
      );

  Widget _sectionHeading({
    required IconData icon,
    required String title,
    required String subtitle,
  }) =>
      Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF39D21B),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF16251A),
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF52665A),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _quantityTile({
    required IconData icon,
    required String label,
    required String value,
  }) =>
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FAF0),
          border: Border.all(color: const Color(0xFFDCEFE0)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFFE1F6E0),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: FertilizerUiTheme.primary, size: 24),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF425A47),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF123C20),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _mixDetailsCard(int batchIndex) {
    final params = widget.calculation.parameters;
    final batch = widget.calculation.batches[batchIndex];
    final number = NumberFormat('#,##0.##');
    return _surfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(
            icon: Icons.science_outlined,
            title: AppLocalizations.of(context).message('uiMixDetails'),
            subtitle: AppLocalizations.of(context)
                .message('uiCurrentMixConfigurationForThisSession'),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF8E8),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8F2D4),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.eco_rounded,
                    color: FertilizerUiTheme.primary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.productName,
                    style: const TextStyle(
                      color: Color(0xFF153D20),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFB8E8AE)),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      '${NumberFormat('#,##0.##').format(params.concentrationGramsPerLitre)} g/L',
                      style: const TextStyle(
                        color: FertilizerUiTheme.darkGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth >= 420 &&
                  MediaQuery.textScalerOf(context).scale(16) <= 22;
              final tileWidth = twoColumns
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: tileWidth,
                    child: _quantityTile(
                      icon: Icons.spa_outlined,
                      label: AppLocalizations.of(context).message('uiPlants'),
                      value: NumberFormat('#,##0').format(params.plantCount),
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _quantityTile(
                      icon: Icons.water_drop_outlined,
                      label: AppLocalizations.of(context)
                          .message('uiWaterPerPlant'),
                      value: '${number.format(params.waterPerPlantMl)} ml',
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _quantityTile(
                      icon: Icons.science_outlined,
                      label: AppLocalizations.of(context)
                          .text('fertilizerTimerWaterAmount'),
                      value: '${number.format(batch.waterLitres)} L',
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _quantityTile(
                      icon: Icons.layers_outlined,
                      label: AppLocalizations.of(context)
                          .text('fertilizerTimerFertilizerAmount'),
                      value: '${number.format(batch.fertilizerGrams)} g',
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _mixingStepsCard(AppLocalizations l10n, int batchIndex) {
    final batch = widget.calculation.batches[batchIndex];
    final number = NumberFormat('#,##0.##');
    final rows = [
      AppLocalizations.of(context)
          .message('deepMeasurevaluelofwaterfor70b913', {
        'value0': number.format(batch.waterLitres),
        'value1': batchIndex + 1,
      }),
      AppLocalizations.of(context).message('deepAddvaluegofvalue68e623', {
        'value0': number.format(batch.fertilizerGrams),
        'value1': widget.productName,
      }),
      l10n.text('fertilizerTimerInstructions'),
    ];
    const icons = [
      Icons.water_drop_outlined,
      Icons.science_outlined,
      Icons.rotate_right_rounded,
    ];
    return _surfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(
            icon: Icons.checklist_rounded,
            title: AppLocalizations.of(context).message('uiMixingSteps'),
            subtitle: AppLocalizations.of(context)
                .message('uiFollowTheseStepsWhileTheTimerIsRunning'),
          ),
          const SizedBox(height: 18),
          for (var index = 0; index < rows.length; index++)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              decoration: BoxDecoration(
                color: const Color(0xFFF6FBF5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE0F0E2)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: const Color(0xFFBDF4B1),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Color(0xFF075C20),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rows[index],
                      style: const TextStyle(
                        color: Color(0xFF17251B),
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(icons[index], color: const Color(0xFF168A26), size: 24),
                ],
              ),
            ),
          if (batchIndex + 1 < _timer.stepCount) ...[
            const SizedBox(height: 4),
            Text(
              l10n.text('fertilizerTimerUpcoming'),
              style: const TextStyle(
                color: FertilizerUiTheme.secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(_textForBatch(l10n, batchIndex + 1)),
          ],
        ],
      ),
    );
  }

  Widget _countdown(
    AppLocalizations l10n,
    double remainingFraction, {
    required bool running,
    required bool complete,
    required double maxDiameter,
  }) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final diameter =
              (constraints.maxWidth * 0.9).clamp(100.0, maxDiameter).toDouble();
          final stateLabel = complete
              ? l10n.text('fertilizerTimerFinishTitle')
              : running
                  ? 'Mixing in Progress'
                  : 'Timer Ready';
          return Center(
            child: SizedBox(
              width: diameter,
              height: diameter,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 1, end: remainingFraction),
                duration: const Duration(milliseconds: 450),
                builder: (context, animatedProgress, _) => Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: animatedProgress,
                        strokeWidth: 16,
                        strokeCap: StrokeCap.round,
                        color: const Color(0xFF20B700),
                        backgroundColor: const Color(0xFFDDF2E0),
                        semanticsLabel: l10n.text('fertilizerTimerElapsed'),
                      ),
                    ),
                    Container(
                      width: diameter - 40,
                      height: diameter - 40,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFCFEFC),
                        shape: BoxShape.circle,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: diameter - 40,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.science_outlined,
                                color: FertilizerUiTheme.primary,
                                size: 34,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                l10n.catalogText(stateLabel),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF16452B),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Semantics(
                                liveRegion: true,
                                label: l10n.text('fertilizerTimerElapsed'),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    complete
                                        ? '00:00'
                                        : _formatTime(_timer.remaining),
                                    key: const Key('mixing-timer-countdown'),
                                    style: TextStyle(
                                      color: FertilizerUiTheme.darkGreen,
                                      fontSize: diameter * 0.23,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                AppLocalizations.of(context)
                                    .message('uiTimeRemaining'),
                                style: const TextStyle(
                                  color: Color(0xFF6C7780),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

  Widget _timerControls(AppLocalizations l10n, {required bool complete}) =>
      LayoutBuilder(
        builder: (context, constraints) {
          if (complete) {
            return SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('mixing-timer-finish'),
                onPressed: _confirmCompletion,
                icon: const Icon(Icons.check_rounded),
                label: Text(l10n.text('fertilizerTimerDone')),
              ),
            );
          }

          final wide = constraints.maxWidth >= 650 &&
              MediaQuery.textScalerOf(context).scale(16) <= 22;
          final compactActions = constraints.maxWidth < 420 ||
              MediaQuery.textScalerOf(context).scale(16) > 22;
          final toggle = FilledButton.icon(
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
            icon: Icon(_timer.isRunning ? Icons.pause : Icons.play_arrow),
            label: Text(
              _timer.isRunning
                  ? l10n.text('fertilizerTimerPause')
                  : _timer.remaining ==
                          Duration(seconds: widget.secondsPerBatch)
                      ? l10n.text('fertilizerTimerStart')
                      : l10n.text('fertilizerTimerResume'),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF078B08),
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 52),
              shape: const StadiumBorder(),
            ),
          );
          final next = OutlinedButton.icon(
            key: const Key('mixing-timer-next'),
            onPressed: _timer.isElapsed ? () => _advance(skip: false) : null,
            icon: const Icon(Icons.skip_next_rounded),
            label: Text(l10n.text('fertilizerTimerNext')),
            style: OutlinedButton.styleFrom(
              foregroundColor: FertilizerUiTheme.darkGreen,
              side: const BorderSide(color: Color(0xFF82C98A)),
              minimumSize: const Size(0, 52),
              shape: const StadiumBorder(),
            ),
          );
          final skip = OutlinedButton.icon(
            key: const Key('mixing-timer-skip'),
            onPressed: () => _advance(skip: true),
            icon: const Icon(Icons.fast_forward_rounded),
            label: Text(l10n.text('fertilizerTimerSkip')),
            style: OutlinedButton.styleFrom(
              foregroundColor: FertilizerUiTheme.darkGreen,
              side: const BorderSide(color: Color(0xFF82C98A)),
              minimumSize: const Size(0, 52),
              shape: const StadiumBorder(),
            ),
          );

          if (wide) {
            return Row(
              children: [
                Expanded(child: toggle),
                const SizedBox(width: 12),
                Expanded(child: next),
                const SizedBox(width: 12),
                Expanded(child: skip),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              toggle,
              const SizedBox(height: 8),
              if (compactActions) ...[
                next,
                const SizedBox(height: 8),
                skip,
              ] else
                Row(
                  children: [
                    Expanded(child: next),
                    const SizedBox(width: 10),
                    Expanded(child: skip),
                  ],
                ),
            ],
          );
        },
      );

  Widget _batchProgress(double progress) => _surfaceCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final count =
                    AppLocalizations.of(context).message('uiOfBatches', {
                  'value0': _timer.completedSteps,
                  'value1': _timer.stepCount,
                });
                if (constraints.maxWidth < 480 ||
                    MediaQuery.textScalerOf(context).scale(16) > 22) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.layers_outlined,
                            color: FertilizerUiTheme.primary,
                            size: 25,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)
                                  .message('uiBatchProgress350ba2'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          count,
                          style: const TextStyle(color: Color(0xFF526575)),
                        ),
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    const Icon(
                      Icons.layers_outlined,
                      color: FertilizerUiTheme.primary,
                      size: 25,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)
                            .message('uiBatchProgress350ba2'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      count,
                      style: const TextStyle(color: Color(0xFF526575)),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label:
                        AppLocalizations.of(context).message('uiBatchProgress'),
                    value: '${(progress * 100).round()}%',
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      borderRadius: BorderRadius.circular(12),
                      color: const Color(0xFF20B700),
                      backgroundColor: const Color(0xFFDDF2E0),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F8E5),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(
                      color: FertilizerUiTheme.darkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: FertilizerUiTheme.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            FertilizerPageBanner(
              title: l10n.text('fertilizerMixingTimer'),
              subtitle: AppLocalizations.of(context)
                  .message('uiFollowTheGuidedTimerToMixEachBatchAccurately'),
              icon: Icons.timer_outlined,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 1080 &&
                      MediaQuery.textScalerOf(context).scale(16) <= 22;
                  final medium = constraints.maxWidth >= 700;
                  return AnimatedBuilder(
                    animation: _timer,
                    builder: (context, _) {
                      final currentStep = _timer.currentStep;
                      final complete = _timer.isComplete;
                      final batchIndex =
                          currentStep.clamp(0, _timer.stepCount - 1).toInt();
                      final batchProgress =
                          (_timer.completedSteps / _timer.stepCount)
                              .clamp(0.0, 1.0)
                              .toDouble();
                      final remainingFraction = _timer.isComplete
                          ? 0.0
                          : (_timer.remaining.inMilliseconds /
                                  _timer.stepDuration.inMilliseconds)
                              .clamp(0.0, 1.0)
                              .toDouble();
                      final leftColumn = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _mixDetailsCard(batchIndex),
                          const SizedBox(height: 18),
                          _mixingStepsCard(l10n, batchIndex),
                        ],
                      );
                      final timerDashboard = _surfaceCard(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            LayoutBuilder(
                              builder: (context, headerConstraints) {
                                final compact = headerConstraints.maxWidth <
                                        560 ||
                                    MediaQuery.textScalerOf(context).scale(16) >
                                        22;
                                final title = Row(
                                  children: [
                                    Container(
                                      width: 52,
                                      height: 52,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE0F7DE),
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: const Icon(
                                        Icons.timer_outlined,
                                        color: FertilizerUiTheme.primary,
                                        size: 29,
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            complete
                                                ? l10n.text(
                                                    'fertilizerTimerFinishTitle',
                                                  )
                                                : _textForBatch(
                                                    l10n,
                                                    currentStep,
                                                  ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge
                                                ?.copyWith(
                                                  color:
                                                      const Color(0xFF14291A),
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _progressLabel(l10n),
                                            style: const TextStyle(
                                              color: Color(0xFF52665A),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                                final badge = Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 11,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0FAF0),
                                    border: Border.all(
                                      color: const Color(0xFFD2EBD4),
                                    ),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.layers_outlined,
                                        color: FertilizerUiTheme.primary,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          AppLocalizations.of(context).message(
                                            'uiTotalBatches',
                                            {'value0': _timer.stepCount},
                                          ),
                                          style: const TextStyle(
                                            color: FertilizerUiTheme.darkGreen,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                                if (compact) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      title,
                                      const SizedBox(height: 12),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: badge,
                                      ),
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    Expanded(child: title),
                                    const SizedBox(width: 12),
                                    badge,
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 18),
                            _countdown(
                              l10n,
                              remainingFraction,
                              running: _timer.isRunning,
                              complete: complete,
                              maxDiameter: wide ? 390 : 250,
                            ),
                            const SizedBox(height: 22),
                            _timerControls(l10n, complete: complete),
                            const SizedBox(height: 18),
                            _batchProgress(batchProgress),
                          ],
                        ),
                      );
                      final content = wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 34, child: leftColumn),
                                const SizedBox(width: 20),
                                Expanded(flex: 66, child: timerDashboard),
                              ],
                            )
                          : medium
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    timerDashboard,
                                    const SizedBox(height: 18),
                                    leftColumn,
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    leftColumn,
                                    const SizedBox(height: 18),
                                    timerDashboard,
                                  ],
                                );

                      return SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1520),
                            child: content,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
