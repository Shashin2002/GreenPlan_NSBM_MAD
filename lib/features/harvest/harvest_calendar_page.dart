import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'data/harvest_models.dart';
import 'data/harvest_prediction_engine.dart';
import 'data/harvest_report_service.dart';
import 'data/harvest_repository.dart';
import 'harvest_detail_page.dart';
import 'harvest_prediction_page.dart';
import 'harvest_reminders.dart';
import 'harvest_ui.dart';
import 'log_harvest_page.dart';

class HarvestCalendarPage extends StatefulWidget {
  const HarvestCalendarPage({super.key});

  @override
  State<HarvestCalendarPage> createState() => _HarvestCalendarPageState();
}

class _HarvestCalendarPageState extends State<HarvestCalendarPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();
  static const _weekdayNames = [
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
    'SUN',
  ];
  static const _checklistLabels = [
    'Check harvest equipment',
    'Prepare clean crates',
    'Confirm collection location',
    'Notify the buyer',
  ];

  HarvestRepository get _repository => HarvestRepository.instance;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: HarvestUi.backgroundTop,
        body: HarvestPageBackground(
          child: SafeArea(
            bottom: false,
            child: StreamBuilder<List<Harvest>>(
              stream: _repository.watchHarvests(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _state(
                    AppLocalizations.of(context).message(
                      'uiCouldNotLoadHarvests',
                      {'value0': snapshot.error},
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final harvests = snapshot.data!
                  ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
                final forecasts = HarvestPredictionEngine.forecast(harvests);
                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    HarvestAppHeader(
                      title: AppLocalizations.of(context)
                          .message('harvestCalendar'),
                      subtitle: AppLocalizations.of(context)
                          .message('uiPlanYourCollectionWindows'),
                      onBack: () => Navigator.of(context).maybePop(),
                      trailing: HarvestCircleButton(
                        icon: Icons.notifications_none_rounded,
                        onPressed: () => showHarvestReminders(context),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          _calendarCard(harvests, forecasts),
                          const SizedBox(height: 20),
                          _selectedDateCard(harvests, forecasts),
                          const SizedBox(height: 20),
                          _upcomingSection(forecasts, harvests),
                          const SizedBox(height: 20),
                          _forecastSection(harvests, forecasts),
                          const SizedBox(height: 20),
                          _checklistCard(),
                          const SizedBox(height: 20),
                          _recentSection(harvests),
                          const SizedBox(height: 20),
                          _reminderCard(harvests, forecasts),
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

  Widget _state(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      );

  Widget _calendarCard(
    List<Harvest> harvests,
    List<HarvestForecast> forecasts,
  ) {
    final firstOfMonth = DateTime(_month.year, _month.month);
    final mondayBefore = firstOfMonth.subtract(
      Duration(days: (firstOfMonth.weekday + 6) % 7),
    );
    final dateRange = DateTime(_month.year, _month.month + 1);
    final dayCount = ((dateRange.difference(mondayBefore).inDays + 6) ~/ 7) * 7;
    final markedDates = <String>{
      for (final item in harvests) _dateKey(item.dateTime),
      for (final forecast in forecasts) _dateKey(forecast.nextDate),
    };
    return HarvestCard(
      child: Column(
        children: [
          Row(
            children: [
              _calendarArrow(
                Icons.chevron_left_rounded,
                () => _changeMonth(-1),
              ),
              Expanded(
                child: Column(
                  children: [
                    HarvestSmallCaps(
                      AppLocalizations.of(context).message('uiHARVESTWINDOW'),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat.yMMMM(
                        Localizations.localeOf(context).languageCode,
                      ).format(_month),
                      style: const TextStyle(
                        color: HarvestUi.greenDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              _calendarArrow(
                Icons.chevron_right_rounded,
                () => _changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final day in _weekdayNames)
                Expanded(
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context).catalogText(day),
                      style: const TextStyle(
                        color: HarvestUi.muted,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.22,
            children: List.generate(dayCount, (index) {
              final date = mondayBefore.add(Duration(days: index));
              final selected = _sameDay(date, _selectedDate);
              final isInMonth =
                  date.isBefore(dateRange) && !date.isBefore(firstOfMonth);
              final marked = markedDates.contains(_dateKey(date));
              return Padding(
                padding: const EdgeInsets.all(2),
                child: GestureDetector(
                  onTap: () => setState(() {
                    _selectedDate = date;
                    _month = DateTime(date.year, date.month);
                  }),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected ? HarvestUi.green : HarvestUi.greenLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: marked ? HarvestUi.green : Colors.transparent,
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppLocalizations.of(context)
                              .inlineText('${date.day}'),
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : isInMonth
                                    ? HarvestUi.greenDark
                                    : const Color(0xFFB7C7B5),
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: marked
                                ? (selected ? Colors.white : HarvestUi.green)
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              _CalendarLegend(
                color: HarvestUi.green,
                label: AppLocalizations.of(context).message('fcSourceHarvest'),
              ),
              _CalendarLegend(
                color: HarvestUi.greenLighter,
                label: AppLocalizations.of(context).message('uiForecastDate'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _selectedDateCard(
    List<Harvest> harvests,
    List<HarvestForecast> forecasts,
  ) {
    final entries = harvests
        .where((item) => _sameDay(item.dateTime, _selectedDate))
        .toList();
    final predicted = forecasts
        .where((item) => _sameDay(item.nextDate, _selectedDate))
        .toList();
    final dateLabel =
        DateFormat.yMMMMd(Localizations.localeOf(context).languageCode)
            .format(_selectedDate);
    return HarvestHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HarvestSmallCaps(
            '${AppLocalizations.of(context).message(_sameDay(_selectedDate, DateTime.now()) ? 'harvestCalendarToday' : 'harvestCalendarSelectedDate')} • '
            '${DateFormat.EEEE(Localizations.localeOf(context).languageCode).format(_selectedDate).toUpperCase()}',
            color: Colors.white,
          ),
          const SizedBox(height: 14),
          Text(
            entries.isNotEmpty
                ? AppLocalizations.of(context)
                    .message('harvestCalendarRecordedTitle', {
                    'emoji': entries.first.displayCropEmoji,
                    'crop': entries.first.cropType,
                    'plot': entries.first.plotName,
                  })
                : predicted.isNotEmpty
                    ? AppLocalizations.of(context)
                        .message('harvestCalendarExpectedTitle', {
                        'emoji': predicted.first.cropEmoji ?? '🌱',
                        'crop': predicted.first.cropType,
                        'plot': predicted.first.plotName,
                      })
                    : AppLocalizations.of(context)
                        .message('uiNoHarvestPlanned', {'value0': dateLabel}),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            entries.isNotEmpty
                ? AppLocalizations.of(context)
                    .message('uiKgRecordedCollectionS', {
                    'value0': entries
                        .fold<double>(0, (sum, item) => sum + item.weightKg)
                        .toStringAsFixed(1),
                    'value1': entries.length,
                  })
                : predicted.isNotEmpty
                    ? AppLocalizations.of(context)
                        .message('uiEstimatedKgConfidence', {
                        'value0':
                            predicted.first.averageYieldKg.toStringAsFixed(1),
                        'value1': predicted.first.confidence,
                      })
                    : AppLocalizations.of(context)
                        .message('uiAddAHarvestRecordOrChooseAPredictedDate'),
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: HarvestPrimaryButton(
                  label: entries.isEmpty
                      ? AppLocalizations.of(context).message('uiLogHarvest')
                      : AppLocalizations.of(context)
                          .message('noticeViewHarvest'),
                  backgroundColor: Colors.white,
                  foregroundColor: HarvestUi.green,
                  onPressed: () => entries.isEmpty
                      ? Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                LogHarvestPage(initialDate: _selectedDate),
                          ),
                        )
                      : _openDetail(entries.first),
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _shareReport(
                    entries.isEmpty ? harvests : entries,
                    AppLocalizations.of(context).message(
                      'deepHarvestreportvalueae293f',
                      {'value0': dateLabel},
                    ),
                  ),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(Icons.download_rounded, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _upcomingSection(
    List<HarvestForecast> forecasts,
    List<Harvest> harvests,
  ) {
    final now = DateTime.now();
    final upcoming = forecasts
        .where(
          (item) =>
              !item.nextDate.isBefore(DateTime(now.year, now.month, now.day)),
        )
        .take(3)
        .toList();
    return Column(
      children: [
        HarvestSectionHeading(
          title: AppLocalizations.of(context).message('uiUpcomingHarvests'),
          subtitle: AppLocalizations.of(context)
              .message('uiCalculatedFromYourRecentCycles'),
          action: 'View all',
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const HarvestPredictionPage(),
            ),
          ),
        ),
        if (upcoming.isEmpty)
          HarvestCard(
            child: Text(
              AppLocalizations.of(context).message(
                    'uiNoUpcomingPredictionsRecordAtLeastTwoHarvestsOf',
                  ) +
                  AppLocalizations.of(context)
                      .message('uiSameCropInOnePlotToCalculateACycle'),
              style: const TextStyle(
                color: HarvestUi.muted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          )
        else
          for (final forecast in upcoming) _upcomingCard(forecast, harvests),
      ],
    );
  }

  Widget _upcomingCard(
    HarvestForecast forecast,
    List<Harvest> harvests,
  ) {
    final previousHarvest = _harvestForForecast(forecast, harvests);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap:
            previousHarvest == null ? null : () => _openDetail(previousHarvest),
        child: HarvestCard(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              previousHarvest == null
                  ? _emojiTile(forecast.cropEmoji ?? '🌱', size: 44)
                  : _harvestThumbnail(previousHarvest, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).inlineText(
                        '${forecast.plotName} • ${forecast.cropType}',
                      ),
                      style: const TextStyle(
                        color: HarvestUi.greenDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppLocalizations.of(context).message('uiKgd39e93', {
                            'value0':
                                forecast.averageYieldKg.toStringAsFixed(1),
                          }) +
                          AppLocalizations.of(context).message(
                            'uiConfidence',
                            {'value0': forecast.confidence},
                          ),
                      style: const TextStyle(
                        color: HarvestUi.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              HarvestBadge(
                label: DateFormat.MMMd(
                  Localizations.localeOf(context).languageCode,
                ).format(forecast.nextDate),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _forecastSection(
    List<Harvest> harvests,
    List<HarvestForecast> forecasts,
  ) {
    final monthStart = DateTime(_month.year, _month.month);
    final monthEnd = DateTime(_month.year, _month.month + 1);
    final monthForecasts = forecasts
        .where(
          (item) =>
              !item.nextDate.isBefore(monthStart) &&
              item.nextDate.isBefore(monthEnd),
        )
        .toList();
    final monthHarvests = harvests
        .where(
          (item) =>
              !item.dateTime.isBefore(monthStart) &&
              item.dateTime.isBefore(monthEnd),
        )
        .toList();
    final totalYield = monthForecasts.fold<double>(
      0,
      (sum, item) => sum + item.averageYieldKg,
    );
    final weighted = <double>[0, 0, 0, 0];
    for (final harvest in monthHarvests) {
      final week = ((harvest.dateTime.day - 1) ~/ 7).clamp(0, 3);
      weighted[week] += harvest.weightKg;
    }
    for (final forecast in monthForecasts) {
      final week = ((forecast.nextDate.day - 1) ~/ 7).clamp(0, 3);
      weighted[week] += forecast.averageYieldKg;
    }
    return Column(
      children: [
        HarvestSectionHeading(
          title: AppLocalizations.of(context).message('uiMonthlyYieldForecast'),
        ),
        HarvestCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: HarvestStatTile(
                      label: AppLocalizations.of(context).message('uiEXPECTED'),
                      value: '${totalYield.toStringAsFixed(1)} kg',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HarvestStatTile(
                      label: AppLocalizations.of(context).message('uiCROPS'),
                      value: '${monthForecasts.length}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HarvestStatTile(
                      label: AppLocalizations.of(context).message('uiVALUE'),
                      value: AppLocalizations.of(context)
                          .message('deepNotset93039e'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (weighted.any((value) => value > 0))
                HarvestBarChart(
                  values: weighted,
                  labels: const ['W1', 'W2', 'W3', 'W4'],
                  colors: const [
                    HarvestUi.greenMedium,
                    HarvestUi.greenMedium,
                    HarvestUi.green,
                    Color(0xFFF9D13A),
                  ],
                )
              else
                Text(
                  AppLocalizations.of(context)
                      .message('uiNoHarvestsOrPredictionsForThisMonth'),
                  style: const TextStyle(color: HarvestUi.muted, fontSize: 11),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _checklistCard() {
    final dateKey = _dateKey(_selectedDate);
    return StreamBuilder<List<HarvestChecklistItem>>(
      stream: _repository.watchChecklist(dateKey),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return HarvestCard(
            child: Text(
              AppLocalizations.of(context).message(
                'uiCouldNotLoadChecklist',
                {'value0': snapshot.error},
              ),
            ),
          );
        }
        final saved = <String, HarvestChecklistItem>{
          for (final item in snapshot.data ?? const <HarvestChecklistItem>[])
            item.label: item,
        };
        final completed = saved.values.where((item) => item.isDone).length;
        return HarvestCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HarvestSmallCaps(
                          AppLocalizations.of(context)
                              .message('uiTODAYSCHECKLIST'),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)
                              .message('uiBeforeYouStart'),
                          style: const TextStyle(
                            color: HarvestUi.greenDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  HarvestBadge(
                    label: AppLocalizations.of(context).message('uiDone', {
                      'value0': completed,
                      'value1': _checklistLabels.length,
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (final label in _checklistLabels)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      value: saved[label]?.isDone ?? false,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        AppLocalizations.of(context).catalogText(label),
                        style: const TextStyle(
                          color: HarvestUi.greenDark,
                          fontSize: 12,
                        ),
                      ),
                      activeColor: HarvestUi.green,
                      onChanged: (done) => _saveChecklist(
                        label,
                        saved[label]?.id ??
                            '${dateKey}_${_checklistLabels.indexOf(label)}',
                        done ?? false,
                        saved[label]?.harvestId,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveChecklist(
    String label,
    String id,
    bool isDone,
    String? harvestId,
  ) async {
    try {
      await _repository.saveChecklistItem(
        HarvestChecklistItem(
          id: id,
          userId: _repository.userId,
          dateKey: _dateKey(_selectedDate),
          harvestId: harvestId,
          label: label,
          isDone: isDone,
        ),
      );
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiCouldNotUpdateChecklist', {'value0': error}),
            ),
          ),
        );
      }
    }
  }

  Widget _recentSection(List<Harvest> harvests) {
    final history = harvests
        .where((item) => item.dateTime.isBefore(DateTime.now()))
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    final recent = history.take(3).toList();
    return Column(
      children: [
        HarvestSectionHeading(
          title: AppLocalizations.of(context).message('uiRecentCollections'),
          action: 'History',
          onAction: () => _showHistory(history),
        ),
        HarvestCard(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: recent.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    AppLocalizations.of(context)
                        .message('uiYourCompletedHarvestsWillAppearHere'),
                    style:
                        const TextStyle(color: HarvestUi.muted, fontSize: 12),
                  ),
                )
              : Column(
                  children: [
                    for (var index = 0; index < recent.length; index++) ...[
                      InkWell(
                        onTap: () => _openDetail(recent[index]),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            children: [
                              _harvestThumbnail(recent[index], size: 38),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context).inlineText(
                                        '${recent[index].cropType} • ${recent[index].plotName}',
                                      ),
                                      style: const TextStyle(
                                        color: HarvestUi.greenDark,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppLocalizations.of(context).inlineText(
                                            '${DateFormat.MMMd(Localizations.localeOf(context).languageCode).format(recent[index].dateTime)} • ',
                                          ) +
                                          AppLocalizations.of(context)
                                              .message('uiKgCrates', {
                                            'value0': recent[index]
                                                .weightKg
                                                .toStringAsFixed(1),
                                            'value1': recent[index].crates,
                                          }),
                                      style: const TextStyle(
                                        color: HarvestUi.muted,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              HarvestBadge(
                                label: AppLocalizations.of(context)
                                    .catalogText(recent[index].status),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (index != recent.length - 1)
                        const Divider(height: 1, color: Color(0xFFEAF1E7)),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _showHistory(List<Harvest> history) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.75,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                AppLocalizations.of(context).message('uiHarvestHistory'),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              if (history.isEmpty)
                Text(
                  AppLocalizations.of(context).message('uiNoHarvestRecordsYet'),
                )
              else
                for (final harvest in history)
                  ListTile(
                    title: Text(
                      AppLocalizations.of(context).inlineText(
                        '${harvest.cropType} • ${harvest.plotName}',
                      ),
                    ),
                    subtitle: Text(
                      AppLocalizations.of(context).inlineText(
                            '${DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(harvest.dateTime)} • ',
                          ) +
                          AppLocalizations.of(context).message(
                            'uiKg',
                            {'value0': harvest.weightKg.toStringAsFixed(1)},
                          ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _openDetail(harvest);
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareReport(List<Harvest> harvests, String title) async {
    try {
      await HarvestReportService.shareHarvests(
        harvests,
        title: title,
        localizations: AppLocalizations.of(context),
      );
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiCouldNotExportReport', {'value0': error}),
            ),
          ),
        );
      }
    }
  }

  Widget _reminderCard(
    List<Harvest> harvests,
    List<HarvestForecast> forecasts,
  ) =>
      StreamBuilder<List<HarvestReminder>>(
        stream: _repository.watchReminders(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return HarvestCard(
              child: Text(
                AppLocalizations.of(context).message(
                  'uiCouldNotLoadReminders',
                  {'value0': snapshot.error},
                ),
              ),
            );
          }
          final reminders = (snapshot.data ?? [])
              .where((item) => item.enabled)
              .toList()
            ..sort((a, b) => a.remindAt.compareTo(b.remindAt));
          final next = reminders.firstOrNull;
          return HarvestCard(
            color: HarvestUi.cream,
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE9B2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.alarm_rounded,
                    color: Color(0xFFF5A623),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next == null
                            ? AppLocalizations.of(context)
                                .message('uiNoCollectionReminders')
                            : AppLocalizations.of(context).message(
                                'uiNextReminder',
                                {'value0': next.cropType},
                              ),
                        style: const TextStyle(
                          color: Color(0xFF8A4B08),
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        next == null
                            ? AppLocalizations.of(context)
                                .message('uiSetAReminderForAPredictedHarvest')
                            : DateFormat.yMMMd(
                                Localizations.localeOf(context).languageCode,
                              ).add_jm().format(next.remindAt),
                        style: const TextStyle(
                          color: Color(0xFF9B6B2B),
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip:
                      AppLocalizations.of(context).message('uiManageReminders'),
                  onPressed: () => showHarvestReminders(
                    context,
                    harvest: _matchingHarvest(harvests, forecasts),
                    predictedDate: _matchingForecast(forecasts)?.nextDate,
                  ),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
          );
        },
      );

  HarvestForecast? _matchingForecast(List<HarvestForecast> forecasts) =>
      forecasts
          .where((item) => item.nextDate.isAfter(DateTime.now()))
          .firstOrNull;

  Harvest? _matchingHarvest(
    List<Harvest> harvests,
    List<HarvestForecast> forecasts,
  ) {
    final forecast = _matchingForecast(forecasts);
    if (forecast == null) return null;
    return harvests
        .where(
          forecast.matches,
        )
        .firstOrNull;
  }

  void _openDetail(Harvest harvest) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HarvestDetailPage(harvest: harvest),
      ),
    );
  }

  Harvest? _harvestForForecast(
    HarvestForecast forecast,
    List<Harvest> harvests,
  ) {
    final matching = harvests
        .where(
          (harvest) => forecast.matches(harvest),
        )
        .toList()
      ..sort((first, second) => second.dateTime.compareTo(first.dateTime));
    return matching.isEmpty ? null : matching.first;
  }

  void _changeMonth(int offset) {
    setState(() {
      _month = DateTime(_month.year, _month.month + offset);
      final lastDay = DateTime(_month.year, _month.month + 1, 0).day;
      _selectedDate = DateTime(
        _month.year,
        _month.month,
        _selectedDate.day.clamp(1, lastDay),
      );
    });
  }

  Widget _calendarArrow(IconData icon, VoidCallback onPressed) => Material(
        color: HarvestUi.greenLight,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 20, color: HarvestUi.green),
          ),
        ),
      );

  Widget _emojiTile(String emoji, {required double size}) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: HarvestUi.greenLight,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(emoji, style: TextStyle(fontSize: size * 0.48)),
      );

  Widget _harvestThumbnail(Harvest harvest, {required double size}) {
    final photoUrl = harvest.photoUrls.firstOrNull;
    final uri = photoUrl == null ? null : Uri.tryParse(photoUrl);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return _emojiTile(harvest.displayCropEmoji, size: size);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        photoUrl ?? '',
        width: size,
        height: size,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) =>
            loadingProgress == null
                ? child
                : _emojiTile(harvest.displayCropEmoji, size: size),
        errorBuilder: (_, __, ___) =>
            _emojiTile(harvest.displayCropEmoji, size: size),
      ),
    );
  }

  String _dateKey(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(color: HarvestUi.muted, fontSize: 9),
          ),
        ],
      );
}
