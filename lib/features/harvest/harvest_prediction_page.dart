import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'data/harvest_models.dart';
import 'data/harvest_prediction_engine.dart';
import 'data/harvest_repository.dart';
import 'harvest_reminders.dart';
import 'harvest_ui.dart';
import 'log_harvest_page.dart';

class HarvestPredictionPage extends StatefulWidget {
  const HarvestPredictionPage({super.key});

  @override
  State<HarvestPredictionPage> createState() => _HarvestPredictionPageState();
}

class _HarvestPredictionPageState extends State<HarvestPredictionPage> {
  static const _allForecastsKey = '__all_forecasts__';
  String _selectedForecastKey = _allForecastsKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HarvestUi.backgroundTop,
      body: HarvestPageBackground(
        child: SafeArea(
          bottom: false,
          child: StreamBuilder<List<Harvest>>(
            stream: HarvestRepository.instance.watchHarvests(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _message(
                  AppLocalizations.of(context).message(
                    'uiCouldNotLoadHarvestHistory',
                    {'value0': snapshot.error},
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final harvests = snapshot.data!;
              final forecasts = HarvestPredictionEngine.forecast(harvests);
              final selectionExists = forecasts.any(
                (item) => item.key == _selectedForecastKey,
              );
              final activeKey =
                  selectionExists ? _selectedForecastKey : _allForecastsKey;
              final selectedForecasts = activeKey == _allForecastsKey
                  ? forecasts
                  : forecasts.where((item) => item.key == activeKey).toList();
              final primaryForecast =
                  selectedForecasts.firstOrNull ?? forecasts.firstOrNull;
              return ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  HarvestAppHeader(
                    title: AppLocalizations.of(context)
                        .message('uiHarvestPrediction'),
                    subtitle: AppLocalizations.of(context)
                        .message('uiForecastBasedOnYourHarvestHistory'),
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        if (forecasts.length > 1) ...[
                          _forecastSelector(forecasts, activeKey),
                          const SizedBox(height: 16),
                        ],
                        if (forecasts.isEmpty)
                          _emptyState(context)
                        else ...[
                          _predictionHero(context, primaryForecast!),
                          const SizedBox(height: 20),
                          _whySection(primaryForecast),
                          const SizedBox(height: 20),
                          _timelineSection(selectedForecasts),
                          const SizedBox(height: 20),
                          _accuracySection(harvests),
                          const SizedBox(height: 20),
                          _reminderCard(context, harvests, primaryForecast),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _forecastSelector(
    List<HarvestForecast> forecasts,
    String activeKey,
  ) =>
      HarvestCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: activeKey,
            isExpanded: true,
            items: [
              DropdownMenuItem<String>(
                value: _allForecastsKey,
                child: Text(
                  AppLocalizations.of(context).message('uiAllCropsAndPlots'),
                ),
              ),
              for (final forecast in forecasts)
                DropdownMenuItem<String>(
                  value: forecast.key,
                  child: Text(
                    AppLocalizations.of(context).inlineText(
                      '${forecast.plotName} • ${forecast.cropType}',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _selectedForecastKey = value);
            },
          ),
        ),
      );

  Widget _message(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      );

  Widget _emptyState(BuildContext context) => HarvestCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HarvestSectionHeading(
              title: AppLocalizations.of(context)
                  .message('uiNotEnoughHarvestHistoryYet'),
            ),
            Text(
              AppLocalizations.of(context)
                      .message('uiRecordAtLeastTwoHarvestsOfTheSameCrop') +
                  AppLocalizations.of(context).message(
                    'uiCalculateACycleIntervalAndEstimatedYieldPredictionsWill',
                  ),
              style: const TextStyle(
                color: Color(0xFF526C54),
                fontSize: 12,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            HarvestPrimaryButton(
              label: AppLocalizations.of(context).message('uiLogAHarvest'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LogHarvestPage(),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _predictionHero(BuildContext context, HarvestForecast forecast) {
    final days = forecast.nextDate.difference(DateTime.now()).inDays;
    return HarvestHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HarvestSmallCaps(
            AppLocalizations.of(context).message('uiNEXTHARVESTPREDICTED'),
            color: Colors.white,
          ),
          const SizedBox(height: 10),
          Text(
            days <= 0
                ? AppLocalizations.of(context).message('uiDueNow')
                : AppLocalizations.of(context)
                    .message('uiDays', {'value0': days}),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 42,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            DateFormat.yMMMMd(Localizations.localeOf(context).languageCode)
                .format(forecast.nextDate),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            AppLocalizations.of(context).message('harvestForecastConfidence', {
              'confidence': forecast.confidence,
              'count': forecast.sampleCount,
            }),
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              _HeroPill(
                label:
                    '${forecast.cropEmoji ?? '🌱'} ${forecast.plotName} • ${forecast.cropType}',
              ),
              _HeroPill(
                label: AppLocalizations.of(context).message(
                  'uiEstKg',
                  {'value0': forecast.averageYieldKg.toStringAsFixed(1)},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _whySection(HarvestForecast forecast) => Column(
        children: [
          HarvestSectionHeading(
            title: AppLocalizations.of(context).message('uiWhyThisDate'),
          ),
          HarvestCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).message(
                        'uiTheEstimateUsesTheRecentCollectionIntervalsAnd',
                      ) +
                      AppLocalizations.of(context).message(
                          'uiAverageYieldForInConfidenceReflectsTheNumberAnd', {
                        'value0': forecast.cropType,
                        'value1': forecast.plotName,
                      }),
                  style: const TextStyle(
                    color: Color(0xFF526C54),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: HarvestStatTile(
                        label: AppLocalizations.of(context)
                            .message('uiAVGINTERVAL'),
                        value: '${forecast.intervalDays} d',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: HarvestStatTile(
                        label:
                            AppLocalizations.of(context).message('uiAVGYIELD'),
                        value:
                            '${forecast.averageYieldKg.toStringAsFixed(1)} kg',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: HarvestStatTile(
                        label:
                            AppLocalizations.of(context).message('uiSAMPLES'),
                        value: '${forecast.sampleCount}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );

  Widget _timelineSection(List<HarvestForecast> forecasts) {
    final entries = [
      for (final forecast in forecasts)
        for (final date in forecast.nextFourDates)
          (date: date, forecast: forecast),
    ]..sort((a, b) => a.date.compareTo(b.date));
    final shown = entries.take(8).toList();
    return Column(
      children: [
        HarvestSectionHeading(
          title: AppLocalizations.of(context).message('uiPredictionTimeline'),
          subtitle: AppLocalizations.of(context)
              .message('uiBasedOnRecordedHarvestCycles'),
        ),
        HarvestCard(
          child: Column(
            children: [
              for (var index = 0; index < shown.length; index++) ...[
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color:
                            index == 0 ? HarvestUi.green : HarvestUi.greenLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        AppLocalizations.of(context).inlineText('${index + 1}'),
                        style: TextStyle(
                          color:
                              index == 0 ? Colors.white : HarvestUi.greenDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat.MMMd(
                              Localizations.localeOf(context).languageCode,
                            ).format(shown[index].date),
                            style: const TextStyle(
                              color: HarvestUi.greenDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            AppLocalizations.of(context).inlineText(
                                  '${shown[index].forecast.cropEmoji ?? '🌱'} ',
                                ) +
                                '${shown[index].forecast.plotName} • '
                                    '${shown[index].forecast.cropType}',
                            style: const TextStyle(
                              color: HarvestUi.muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    HarvestBadge(
                      label: AppLocalizations.of(context).message('uiKg', {
                        'value0': shown[index]
                            .forecast
                            .averageYieldKg
                            .toStringAsFixed(1),
                      }),
                      color:
                          index == 0 ? Colors.white : const Color(0xFF68796A),
                      backgroundColor: index == 0
                          ? HarvestUi.green
                          : const Color(0xFFECEFEA),
                    ),
                  ],
                ),
                if (index != shown.length - 1)
                  const Padding(
                    padding: EdgeInsets.only(left: 17),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        height: 17,
                        child: VerticalDivider(
                          width: 2,
                          thickness: 2,
                          color: HarvestUi.greenLighter,
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _accuracySection(List<Harvest> harvests) {
    final accuracy = HarvestPredictionEngine.historicalAccuracy(harvests);
    return Column(
      children: [
        HarvestSectionHeading(
          title: AppLocalizations.of(context)
              .message('uiHistoricalForecastAccuracy'),
        ),
        HarvestCard(
          child: Row(
            children: [
              const Icon(Icons.insights, color: HarvestUi.green, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  accuracy == null
                      ? AppLocalizations.of(context).message(
                          'uiAccuracyWillBeCalculatedAfterAForecastCanBe',
                        )
                      : AppLocalizations.of(context).message(
                          'uiBackTestedDateAndYieldEstimatesMatchedAcrossAvailable',
                          {'value0': accuracy.toStringAsFixed(0)},
                        ),
                  style: const TextStyle(
                    color: Color(0xFF526C54),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
              if (accuracy != null)
                Text(
                  AppLocalizations.of(context)
                      .inlineText('${accuracy.toStringAsFixed(0)}%'),
                  style: const TextStyle(
                    color: HarvestUi.greenDark,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reminderCard(
    BuildContext context,
    List<Harvest> harvests,
    HarvestForecast forecast,
  ) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: HarvestUi.green,
          borderRadius: BorderRadius.circular(HarvestUi.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.notifications_active_outlined,
                  color: Colors.white,
                  size: 30,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)
                        .message('uiPrepareForTheNextHarvest'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              AppLocalizations.of(context)
                  .message('uiSetAReminderForThisPredictionAndChooseWhen'),
              style: const TextStyle(
                color: Color(0xD9FFFFFF),
                fontSize: 11,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            HarvestPrimaryButton(
              label: AppLocalizations.of(context).message('uiManageReminders'),
              backgroundColor: Colors.white,
              foregroundColor: HarvestUi.green,
              onPressed: () {
                final matching = harvests.where(
                  (item) => forecast.matches(item),
                );
                showHarvestReminders(
                  context,
                  harvest: matching.isEmpty ? null : matching.last,
                );
              },
            ),
          ],
        ),
      );
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
