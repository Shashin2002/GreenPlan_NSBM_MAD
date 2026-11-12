import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'data/harvest_models.dart';
import 'data/harvest_prediction_engine.dart';
import 'data/harvest_repository.dart';
import 'harvest_reminders.dart';
import 'harvest_ui.dart';
import 'log_harvest_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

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
                  'Could not load harvest history: ${snapshot.error}',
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
                    title: 'Harvest Prediction',
                    subtitle: 'Forecast based on your harvest history',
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
                child: Text(AppLocalizations.of(context)
                    .inlineText('All crops and plots')),
              ),
              for (final forecast in forecasts)
                DropdownMenuItem<String>(
                  value: forecast.key,
                  child: Text(
                    AppLocalizations.of(context).inlineText(
                        '${forecast.plotName} • ${forecast.cropType}'),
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
            const HarvestSectionHeading(
              title: 'Not enough harvest history yet',
            ),
            Text(
              AppLocalizations.of(context).inlineText(
                      'Record at least two harvests of the same crop in a plot to ') +
                  'calculate a cycle interval and estimated yield. Predictions '
                      'will update as your records change.',
              style: TextStyle(
                color: Color(0xFF526C54),
                fontSize: 12,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            HarvestPrimaryButton(
              label: 'Log a harvest',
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
          const HarvestSmallCaps(
            'NEXT HARVEST PREDICTED',
            color: Colors.white,
          ),
          const SizedBox(height: 10),
          Text(
            days <= 0 ? 'Due now' : '$days days',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 42,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            DateFormat.yMMMMd().format(forecast.nextDate),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            AppLocalizations.of(context).inlineText(
                    'Confidence ${forecast.confidence}% • based on ') +
                '${forecast.sampleCount} harvests',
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
                label: 'Est. ${forecast.averageYieldKg.toStringAsFixed(1)} kg',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _whySection(HarvestForecast forecast) => Column(
        children: [
          const HarvestSectionHeading(title: 'Why this date?'),
          HarvestCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).inlineText(
                          'The estimate uses the recent collection intervals and ') +
                      'average yield for ${forecast.cropType} in ${forecast.plotName}. '
                          'Confidence reflects the number and consistency of saved '
                          'harvests; new records recalculate the forecast.',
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
                        label: 'AVG INTERVAL',
                        value: '${forecast.intervalDays} d',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: HarvestStatTile(
                        label: 'AVG YIELD',
                        value:
                            '${forecast.averageYieldKg.toStringAsFixed(1)} kg',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: HarvestStatTile(
                        label: 'SAMPLES',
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
        const HarvestSectionHeading(
          title: 'Prediction timeline',
          subtitle: 'Based on recorded harvest cycles',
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
                            DateFormat.MMMd().format(shown[index].date),
                            style: const TextStyle(
                              color: HarvestUi.greenDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            AppLocalizations.of(context).inlineText(
                                    '${shown[index].forecast.cropEmoji ?? '🌱'} ') +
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
                      label:
                          '${shown[index].forecast.averageYieldKg.toStringAsFixed(1)} kg',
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
        const HarvestSectionHeading(title: 'Historical forecast accuracy'),
        HarvestCard(
          child: Row(
            children: [
              const Icon(Icons.insights, color: HarvestUi.green, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  accuracy == null
                      ? 'Accuracy will be calculated after a forecast can be '
                          'compared with a later harvest.'
                      : 'Back-tested date and yield estimates matched '
                          '${accuracy.toStringAsFixed(0)}% across available cycles.',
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
                Icon(
                  Icons.notifications_active_outlined,
                  color: Colors.white,
                  size: 30,
                ),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)
                        .inlineText('Prepare for the next harvest'),
                    style: TextStyle(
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
              AppLocalizations.of(context).inlineText(
                  'Set a reminder for this prediction and choose when to be notified.'),
              style: TextStyle(
                color: Color(0xD9FFFFFF),
                fontSize: 11,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            HarvestPrimaryButton(
              label: 'Manage reminders',
              backgroundColor: Colors.white,
              foregroundColor: HarvestUi.green,
              onPressed: () {
                final matching = harvests.where(
                  (item) =>
                      item.cropType == forecast.cropType &&
                      item.plotName == forecast.plotName,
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
