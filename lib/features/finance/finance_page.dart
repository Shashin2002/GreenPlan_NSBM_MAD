import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

import '../../core/services/offline_storage.dart';
import '../harvest/log_harvest_page.dart';
import 'finance_export.dart';
import 'finance_forms.dart';
import 'finance_store.dart';
import 'finance_widgets.dart';

enum FinanceView { analytics, income, costs }

class IncomeTrackerPage extends StatelessWidget {
  const IncomeTrackerPage({super.key});
  @override
  Widget build(BuildContext context) => const FinancePage(
        initialView: FinanceView.income,
        embedded: true,
        singleView: true,
      );
}

class CostAnalysisPage extends StatelessWidget {
  const CostAnalysisPage({super.key});
  @override
  Widget build(BuildContext context) => const FinancePage(
        initialView: FinanceView.costs,
        embedded: true,
        singleView: true,
      );
}

class FinancePage extends StatefulWidget {
  const FinancePage({
    super.key,
    this.initialView = FinanceView.analytics,
    this.owner,
    this.embedded = false,
    this.dashboardOnly = false,
    this.singleView = false,
    this.onNavigate,
  });
  final FinanceView initialView;
  final String? owner;
  final bool embedded;
  final bool dashboardOnly;
  final bool singleView;
  final ValueChanged<int>? onNavigate;
  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  late FinanceStore store;
  late FinanceView view;
  bool loading = true;
  bool showAllTransactions = false;
  String? error;
  String period = 'This week';
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  @override
  void initState() {
    super.initState();
    view = widget.initialView;
    final uid = widget.owner ??
        (Firebase.apps.isNotEmpty
            ? FirebaseAuth.instance.currentUser?.uid
            : null) ??
        'local';
    store = FinanceStore(uid);
    store.addListener(changed);
    load();
  }

  String _buyerDisplayName(dynamic id) {
    final name = store.buyerName(id);
    return store.buyers.any((buyer) => buyer['id'] == id)
        ? name
        : AppLocalizations.of(context).catalogText(name);
  }

  void changed() {
    if (mounted) setState(() {});
  }

  Future<void> load() async {
    try {
      await store.load();
      if (widget.dashboardOnly && store.demo) period = 'This month';
      if (mounted) setState(() => error = null);
    } on Object catch (_) {
      if (mounted) {
        setState(
          () => error = AppLocalizations.of(context)
              .message('uiCouldNotReadTheSavedLedgerRetryBeforeAdding'),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    store.removeListener(changed);
    store.dispose();
    super.dispose();
  }

  void toast(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).catalogText(message)),
        ),
      );
    }
  }

  Future<void> guarded(Future<void> Function() action) async {
    final operationL10n = AppLocalizations.of(context);

    try {
      await action();
    } on Object catch (_) {
      toast(
        operationL10n.message('uiCouldNotCompleteTheActionPleaseRetry'),
      );
    }
  }

  Future<void> addSale([FinanceRow? sale]) async {
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<Object?>(
        builder: (_) => SaleForm(store: store, sale: sale),
      ),
    );
    if (mounted) await load();
  }

  Future<void> addHarvest() async {
    final result =
        await Navigator.of(context, rootNavigator: true).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (_) => const LogHarvestPage(),
      ),
    );
    if (result != null && mounted) await load();
  }

  DateTime get start {
    final now = DateTime.now(),
        today = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        );
    return switch (period) {
      'This week' => today.subtract(Duration(days: today.weekday - 1)),
      'This month' => DateTime(now.year, now.month),
      'Season' => DateTime(now.year, ((now.month - 1) ~/ 3) * 3 + 1),
      _ => DateTime(now.year)
    };
  }

  DateTime get end {
    final now = DateTime.now();
    return switch (period) {
      'This week' => start.add(const Duration(days: 7)),
      'This month' => DateTime(now.year, now.month + 1),
      'Season' => DateTime(start.year, start.month + 3),
      _ => DateTime(now.year + 1)
    };
  }

  List<FinanceRow> rowsIn(List<FinanceRow> rows, DateTime a, DateTime b) =>
      rows.where((r) {
        final d = DateTime.parse(r['date'] as String);
        return !d.isBefore(a) && d.isBefore(b);
      }).toList();
  double sum(List<FinanceRow> rows, String key) =>
      rows.fold<double>(0, (s, r) => s + FinanceStore.number(r[key]));
  double revenue(List<FinanceRow> rows) =>
      rows.fold<double>(0, (s, r) => s + FinanceStore.amount(r));
  double paid(List<FinanceRow> rows) =>
      revenue(rows.where((s) => s['status'] == 'Paid now').toList());
  Widget muted(String value) => Text(
        AppLocalizations.of(context).catalogText(value),
        style: const TextStyle(color: financeMuted, fontSize: 11),
      );
  Widget smallRow(String a, String b) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: muted(a)),
          const SizedBox(width: 10),
          Text(
            b,
            style: const TextStyle(
              color: financeInk,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
  Widget ledgerReadyCard() => FinanceCard(
        padding: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).message('uiYourFarmLedgerIsReady'),
              style: const TextStyle(
                color: financeInk,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            muted(
              AppLocalizations.of(context)
                  .message('uiAddAHarvestAndBuyerThenLogYourFirst'),
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: addHarvest,
                  child:
                      Text(AppLocalizations.of(context).message('uiHarvest')),
                ),
                TextButton(
                  onPressed: () => guarded(store.seedDemo),
                  child: Text(
                    AppLocalizations.of(context).message('uiExploreDemo'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
  Widget pills(
    List<String> labels,
    String selected,
    ValueChanged<String> select,
  ) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: labels
              .map(
                (s) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      AppLocalizations.of(context).catalogText(s),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    selected: s == selected,
                    showCheckmark: false,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    backgroundColor: Colors.white,
                    selectedColor: financeGreen,
                    labelStyle: TextStyle(
                      color: s == selected ? Colors.white : financeInk,
                    ),
                    onSelected: (_) => select(s),
                  ),
                ),
              )
              .toList(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final title = switch (view) {
      FinanceView.analytics => 'Analytics',
      FinanceView.income => 'Income Tracker',
      FinanceView.costs => 'Cost Analysis'
    };
    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: financeBackground,
        colorScheme: ColorScheme.fromSeed(seedColor: financeGreen),
        textTheme: Theme.of(context)
            .textTheme
            .apply(bodyColor: financeInk, displayColor: financeInk),
      ),
      child: Scaffold(
        backgroundColor: financeBackground,
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: widget.dashboardOnly || widget.embedded
                    ? double.infinity
                    : 560,
              ),
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppLocalizations.of(context)
                                    .catalogText(error!),
                              ),
                              TextButton(
                                onPressed: load,
                                child: Text(
                                  AppLocalizations.of(context).message('retry'),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(
                            20,
                            24,
                            20,
                            24,
                          ),
                          children: [
                            Row(
                              children: [
                                if (widget.embedded &&
                                    Navigator.canPop(context))
                                  IconButton(
                                    tooltip: AppLocalizations.of(context)
                                        .message('back'),
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(
                                      Icons.arrow_back,
                                      color: financeGreen,
                                    ),
                                  ),
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: financeGreen,
                                    borderRadius: BorderRadius.circular(
                                      18,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.eco_outlined,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)
                                            .catalogText(title),
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        switch (view) {
                                          FinanceView.analytics =>
                                            AppLocalizations.of(context)
                                                .message(
                                              'uiYourFarmPerformance',
                                            ),
                                          FinanceView.income =>
                                            AppLocalizations.of(context)
                                                .message('uiAllSalesEarnings'),
                                          FinanceView.costs =>
                                            AppLocalizations.of(context)
                                                .message(
                                              'uiEstimatePlanProfitability',
                                            )
                                        },
                                        style: const TextStyle(
                                          color: Color(0xFF65A67A),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (view == FinanceView.income)
                                  IconButton.filled(
                                    onPressed: addSale,
                                    style: IconButton.styleFrom(
                                      backgroundColor: financeGreen,
                                    ),
                                    icon: const Icon(Icons.add),
                                  ),
                                if (view == FinanceView.analytics)
                                  IconButton.filledTonal(
                                    tooltip: AppLocalizations.of(context)
                                        .message('uiExportAnalyticsPDF'),
                                    onPressed: exportAnalytics,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: financeGreen,
                                    ),
                                    icon: const Icon(
                                      Icons.download_outlined,
                                    ),
                                  ),
                                if (view == FinanceView.costs)
                                  IconButton.filledTonal(
                                    tooltip: AppLocalizations.of(context)
                                        .message('uiPaymentReminders'),
                                    onPressed: reminders,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: financeGreen,
                                    ),
                                    icon: const Icon(
                                      Icons.notifications_none,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            if (view == FinanceView.analytics)
                              ledgerReadyCard(),
                            if (!widget.dashboardOnly && !widget.singleView)
                              pills(
                                ['Analytics', 'Income', 'Costs'],
                                [
                                  'Analytics',
                                  'Income',
                                  'Costs',
                                ][view.index],
                                (s) => setState(
                                  () => view = FinanceView.values[[
                                    'Analytics',
                                    'Income',
                                    'Costs',
                                  ].indexOf(s)],
                                ),
                              ),
                            const SizedBox(height: 14),
                            if (view != FinanceView.analytics &&
                                !store.demo &&
                                store.sales.isEmpty &&
                                store.harvests.isEmpty)
                              ledgerReadyCard(),
                            if (store.demo)
                              FinanceCard(
                                padding: 12,
                                color: const Color(0xFFFFF7DC),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        AppLocalizations.of(context)
                                            .message('uiDemoLedgerSampleData'),
                                        style: const TextStyle(
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Flexible(
                                      child: TextButton(
                                        onPressed: resetDemo,
                                        child: Text(
                                          AppLocalizations.of(context)
                                              .message('uiClearDemo'),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (view == FinanceView.analytics) ...analytics(),
                            if (view == FinanceView.income) ...income(),
                            if (view == FinanceView.costs) ...costs(),
                            const SizedBox(height: 12),
                            Text(
                              store.owner == 'local'
                                  ? AppLocalizations.of(context)
                                      .message('uiSavedLocallyOnThisDevice')
                                  : AppLocalizations.of(context).message(
                                      'uiSavedLocallyForThisAccountOnThisDevice',
                                    ),
                              style: const TextStyle(
                                fontSize: 11,
                                color: financeMuted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            if (!widget.dashboardOnly) management(),
                            if (widget.dashboardOnly)
                              Wrap(
                                alignment: WrapAlignment.center,
                                children: [
                                  TextButton(
                                    onPressed: importRecords,
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .message('uiImportFarmRecords'),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        financeEditor(context, store, 'Plan'),
                                    child: Text(
                                      AppLocalizations.of(context)
                                          .message('uiEditFarmObservations'),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
            ),
          ),
        ),
        bottomNavigationBar: widget.embedded || widget.dashboardOnly
            ? null
            : SafeArea(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: List.generate(
                      5,
                      (i) => Expanded(
                        child: InkWell(
                          onTap: () => navigate(i),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                [
                                  Icons.home_outlined,
                                  Icons.architecture,
                                  Icons.smart_toy_outlined,
                                  Icons.calendar_today_outlined,
                                  Icons.bar_chart,
                                ][i],
                                color: i == 4 ? financeGreen : financeMuted,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                [
                                  AppLocalizations.of(context)
                                      .message('dashboardHome'),
                                  AppLocalizations.of(context)
                                      .message('dashboardDesigner'),
                                  AppLocalizations.of(context)
                                      .message('dashboardBot'),
                                  AppLocalizations.of(context)
                                      .message('dashboardCalendar'),
                                  AppLocalizations.of(context)
                                      .message('analyticsTab'),
                                ][i],
                                style: TextStyle(
                                  fontSize: 10,
                                  color: i == 4 ? financeGreen : financeMuted,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (i == 4)
                                Text(
                                  AppLocalizations.of(context).inlineText('•'),
                                  style: const TextStyle(
                                    color: financeGreen,
                                    height: .7,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  void navigate(int index) {
    if (index == 4 || index == 1) {
      setState(
        () => view = index == 4 ? FinanceView.analytics : FinanceView.costs,
      );
      return;
    }
    if (index == 3) {
      showCalendar();
      return;
    }
    if (widget.onNavigate != null) {
      widget.onNavigate!(index);
      return;
    }
    if (index == 0 && Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }
    if (index == 0) {
      setState(() => view = FinanceView.income);
      return;
    }
    final sales = store.between(start, end);
    final cost = sum(rowsIn(store.expenses, start, end), 'amount');
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiFarmInsights')),
        content: Text(
          AppLocalizations.of(context)
                  .message('uiForYourLedgerRecordsInSalesAndInCosts', {
                'value0': period,
                'value1': money(revenue(sales)),
                'value2': money(cost),
              }) +
              AppLocalizations.of(context).message(
                'uiIsStillOutstandingReviewPendingPaymentsAndCompareCrop',
                {'value0': money(revenue(sales) - paid(sales))},
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).message('close')),
          ),
        ],
      ),
    );
  }

  Future<void> showCalendar() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d == null || !mounted) return;
    final sales = store.between(d, d.add(const Duration(days: 1)));
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          DateFormat.yMMMd(Localizations.localeOf(context).languageCode)
              .format(d),
        ),
        content: Text(
          AppLocalizations.of(context).message('uiSalesHarvestEntries', {
            'value0': sales.length,
            'value1': money(revenue(sales)),
            'value2': rowsIn(store.harvests, d, d.add(const Duration(days: 1)))
                .length,
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).message('close')),
          ),
        ],
      ),
    );
  }

  List<Widget> analytics() {
    final sales = store.between(start, end),
        harvests = rowsIn(store.harvests, start, end);
    final expenses = rowsIn(store.expenses, start, end),
        earned = revenue(sales),
        cost = sum(expenses, 'amount'),
        yield = sum(harvests, 'weight');
    final previous =
        store.between(start.subtract(end.difference(start)), start);
    final trend = revenue(previous) == 0
        ? 'No previous period'
        : '${((earned / revenue(previous) - 1) * 100).toStringAsFixed(0)}% vs previous period';
    final values = <double>[];
    final labels = <String>[];
    final days = end.difference(start).inDays;
    final buckets = period == 'This week'
        ? 7
        : period == 'Year'
            ? 12
            : period == 'Season'
                ? 3
                : 4;
    for (var i = 0; i < buckets; i++) {
      final a = period == 'Year' || period == 'Season'
          ? DateTime(start.year, start.month + i)
          : start.add(Duration(days: (days * i / buckets).floor()));
      final b = period == 'Year' || period == 'Season'
          ? DateTime(start.year, start.month + i + 1)
          : start.add(Duration(days: (days * (i + 1) / buckets).floor()));
      values.add(sum(rowsIn(store.harvests, a, b), 'weight'));
      labels.add(
        period == 'This week'
            ? DateFormat('E', Localizations.localeOf(context).languageCode)
                .format(a)
            : period == 'Year' || period == 'Season'
                ? DateFormat(
                    'MMM',
                    Localizations.localeOf(context).languageCode,
                  ).format(a)
                : AppLocalizations.of(context)
                    .message('deepWvalue60f695', {'value0': i + 1}),
      );
    }
    final crops = <String, double>{};
    final cropEmojis = <String, String>{};
    for (final h in harvests) {
      final c = h['crop'] as String;
      crops[c] = (crops[c] ?? 0) + FinanceStore.number(h['weight']);
      final emoji = h['cropEmoji'] as String?;
      if (emoji != null && emoji.isNotEmpty) {
        cropEmojis.putIfAbsent(c, () => emoji);
      }
    }
    final ranked = crops.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final best = values.isEmpty ? 0.0 : values.reduce((a, b) => a > b ? a : b);
    return [
      pills(
        ['This week', 'This month', 'Season', 'Year'],
        period,
        (s) => setState(() => period = s),
      ),
      const SizedBox(height: 12),
      FinanceResponsiveGrid(
        metrics: true,
        children: [
          metric(
            '🌾',
            AppLocalizations.of(context).message('uiTOTALYIELD'),
            '${NumberFormat('0.#').format(yield)} kg',
            trend,
            green: true,
          ),
          metric(
            'Rs',
            AppLocalizations.of(context).message('uiREVENUE'),
            compactMoney(earned),
            AppLocalizations.of(context)
                .message('uiRecordedSales', {'value0': sales.length}),
          ),
          metric(
            '🪴',
            AppLocalizations.of(context).message('uiACTIVEPLANTS'),
            '${FinanceStore.number(store.plan['plants']).toInt()}',
            AppLocalizations.of(context).message('uiCurrentPlanAllPeriods'),
          ),
          metric(
            'kg',
            AppLocalizations.of(context).message('uiLOSSES'),
            '${FinanceStore.number(store.plan['loss'])} kg',
            AppLocalizations.of(context).message('uiCurrentCycleRecordedLoss'),
          ),
        ],
      ),
      FinanceResponsiveGrid(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: financeTitle(
                      context,
                      AppLocalizations.of(context).message('uiYieldTrend'),
                    ),
                  ),
                  muted(
                    period == 'This week'
                        ? AppLocalizations.of(context).message('uiDaily')
                        : AppLocalizations.of(context).message('uiByPeriod'),
                  ),
                ],
              ),
              FinanceBars(
                values: values,
                labels: labels,
                footer: smallRow(
                  best == 0
                      ? AppLocalizations.of(context)
                          .message('uiNoHarvestsInThisPeriod')
                      : AppLocalizations.of(context).message('uiBestKg', {
                          'value0': labels[values.indexOf(best)],
                          'value1': best.toStringAsFixed(1),
                        }),
                  AppLocalizations.of(context).message('uiAvgKg', {
                    'value0': (values.fold<double>(0, (a, b) => a + b) /
                            values.length)
                        .toStringAsFixed(1),
                  }),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              financeTitle(
                context,
                AppLocalizations.of(context).message('uiCostVsRevenue'),
              ),
              profitCard(cost, earned),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              financeTitle(
                context,
                AppLocalizations.of(context).message('uiTopPerformingCrops'),
              ),
              FinanceCard(
                padding: 0,
                child: ranked.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          AppLocalizations.of(context)
                              .message('uiAddHarvestRecordsToCompareCrops'),
                        ),
                      )
                    : Column(
                        children: ranked.map((e) {
                          final cropSales =
                              sales.where((s) => s['crop'] == e.key).toList();
                          return dataTile(
                            cropEmoji(cropEmojis[e.key]),
                            AppLocalizations.of(context).catalogText(e.key),
                            AppLocalizations.of(context)
                                .message('uiKgRevenue', {
                              'value0': e.value.toStringAsFixed(1),
                              'value1': compactMoney(revenue(cropSales)),
                            }),
                            '${yield == 0 ? 0 : (e.value / yield * 100).round()}%',
                            subtitleRight: AppLocalizations.of(context)
                                .message('uiOfTotal'),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FinanceCard(
                color: financeGreen,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).message('uiFARMHEALTHSCORE'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      store.plan['health'] == null
                          ? '— / 10'
                          : '${FinanceStore.number(store.plan['health']).toStringAsFixed(1)} / 10',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context).message(
                        'uiObservedScoreEditInFarmPlanRecordedByYou',
                      ),
                      style: const TextStyle(
                        color: Color(0xFFD5EAD7),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: FinanceStore.number(store.plan['health']) / 10,
                      color: Colors.white,
                      backgroundColor: const Color(0xFF5C9C60),
                    ),
                  ],
                ),
              ),
              FinanceCard(
                color: const Color(0xFFFFFAE8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context).inlineText('🤖')),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context)
                                .message('uiFarmInsight'),
                            style: const TextStyle(
                              color: Color(0xFFAA4D12),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            ranked.isEmpty
                                ? AppLocalizations.of(context).message(
                                    'uiLogHarvestsAndSalesToDiscoverYourBestPerforming',
                                  )
                                : AppLocalizations.of(context).message(
                                    'uiLeadsThisPeriodWithKgHarvested', {
                                    'value0': ranked.first.key,
                                    'value1':
                                        ranked.first.value.toStringAsFixed(1),
                                    'value2': AppLocalizations.of(context)
                                        .catalogText(
                                      earned >= cost
                                          ? 'Recorded revenue covers recorded costs.'
                                          : 'Recorded costs exceed revenue this period.',
                                    ),
                                  }),
                            style: const TextStyle(
                              color: Color(0xFFB76522),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ];
  }

  Widget metric(
    String icon,
    String label,
    String value,
    String detail, {
    bool green = false,
  }) =>
      FinanceCard(
        color: green ? financeGreen : Colors.white,
        padding: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: green
                    ? Colors.white.withValues(alpha: .15)
                    : financeBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(icon),
            ),
            const SizedBox(height: 14),
            Text(
              label,
              style: TextStyle(
                color: green ? const Color(0xFFD4EBD6) : financeMuted,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: green ? Colors.white : financeInk,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              detail,
              maxLines: 2,
              style: TextStyle(
                color: green ? const Color(0xFFD4EBD6) : financeMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      );
  Widget profitCard(double cost, double earned) {
    final max = cost > earned ? cost : earned;
    final profit = earned - cost;
    return FinanceCard(
      child: Column(
        children: [
          smallRow(
            AppLocalizations.of(context).message('uiCostsThisPeriod'),
            compactMoney(cost),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: max == 0 ? 0 : cost / max,
              minHeight: 10,
              color: const Color(0xFFFFBD1C),
              backgroundColor: const Color(0xFFFFF1F1),
            ),
          ),
          const SizedBox(height: 14),
          smallRow(
            AppLocalizations.of(context).message('uiRevenueThisPeriod'),
            compactMoney(earned),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: max == 0 ? 0 : earned / max,
              minHeight: 10,
              color: const Color(0xFF49AF4E),
              backgroundColor: const Color(0xFFEDF9EF),
            ),
          ),
          const Divider(height: 28, color: Color(0xFFEDF9EF)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    muted(AppLocalizations.of(context).message('uiNETPROFIT')),
                    const SizedBox(height: 5),
                    Text(
                      money(profit),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(
                  cost == 0
                      ? AppLocalizations.of(context).message('uiROI')
                      : AppLocalizations.of(context).message(
                          'uiROI9c5c6c',
                          {'value0': (profit / cost * 100).toStringAsFixed(0)},
                        ),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: financeGreen,
                  ),
                ),
                side: BorderSide.none,
                backgroundColor: const Color(0xFFE7F4E9),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget dataTile(
    String icon,
    String title,
    String subtitle,
    String right, {
    String? subtitleRight,
    VoidCallback? onTap,
    Color? rightColor,
  }) =>
      InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFFF0F9F1))),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5E9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(icon, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: financeMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    right,
                    style: TextStyle(
                      color: rightColor ?? financeGreen,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  if (subtitleRight != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      AppLocalizations.of(context).catalogText(subtitleRight),
                      style: TextStyle(
                        fontSize: 9,
                        color: subtitleRight == 'PENDING' ||
                                subtitleRight == 'CREDIT'
                            ? Colors.orange
                            : financeGreen,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );

  List<Widget> income() {
    final next = DateTime(month.year, month.month + 1),
        sales = store.between(month, next);
    final expenses = rowsIn(store.expenses, month, next),
        total = paid(sales),
        pending = revenue(sales) - total;
    final prev =
        paid(store.between(DateTime(month.year, month.month - 1), month));
    final weeks = List<double>.filled(4, 0);
    for (final s in sales.where((s) => s['status'] == 'Paid now')) {
      final day = DateTime.parse(s['date'] as String).day;
      weeks[((day - 1) ~/ 7).clamp(0, 3)] += FinanceStore.amount(s);
    }
    final best = weeks.reduce((a, b) => a > b ? a : b);
    final recent = <FinanceRow>[
      ...sales.map((s) => {...s, 'isSale': true}),
      ...expenses,
    ]..sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
    final buyerTotals = <String, double>{};
    for (final s in sales) {
      final id = s['buyerId'] as String;
      buyerTotals[id] = (buyerTotals[id] ?? 0) + FinanceStore.amount(s);
    }
    final ranked = buyerTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final drafts = store.sales.where((s) => s['draft'] == true).toList();
    final months = List.generate(
      6,
      (i) => DateTime(DateTime.now().year, DateTime.now().month - i),
    );
    return [
      FinanceResponsiveGrid(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FinanceCard(
                color: financeGreen,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).message('uiTOTALEARNINGS', {
                        'value0': DateFormat(
                          'MMMM yyyy',
                          Localizations.localeOf(context).languageCode,
                        ).format(month).toUpperCase(),
                      }),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FittedBox(
                      child: Text(
                        money(total),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      prev == 0
                          ? AppLocalizations.of(context)
                              .message('uiNoPaidIncomeInPreviousMonth')
                          : AppLocalizations.of(context)
                              .message('uiVsLastMonth', {
                              'value0':
                                  ((total / prev - 1) * 100).toStringAsFixed(0),
                            }),
                      style: const TextStyle(
                        color: Color(0xFFD1EBD4),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        for (final entry in {
                          'CROPS': revenue(sales),
                          'PENDING': pending,
                          'COSTS': sum(expenses, 'amount'),
                        }.entries)
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .17),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    AppLocalizations.of(context)
                                        .catalogText(entry.key),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  FittedBox(
                                    child: Text(
                                      compactMoney(entry.value),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: pills(
                      months
                          .map(
                            (m) => DateFormat(
                              'MMM',
                              Localizations.localeOf(context).languageCode,
                            ).format(m),
                          )
                          .toList(),
                      DateFormat(
                        'MMM',
                        Localizations.localeOf(context).languageCode,
                      ).format(month),
                      (s) => setState(
                        () => month = months.firstWhere(
                          (m) =>
                              DateFormat(
                                'MMM',
                                Localizations.localeOf(context).languageCode,
                              ).format(m) ==
                              AppLocalizations.of(context).catalogText(s),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip:
                        AppLocalizations.of(context).message('uiChooseMonth'),
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: month,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (d != null && mounted) {
                        setState(() => month = DateTime(d.year, d.month));
                      }
                    },
                    icon: const Icon(Icons.calendar_month, size: 20),
                  ),
                ],
              ),
              financeTitle(
                context,
                AppLocalizations.of(context).message('uiWeeklyEarnings'),
              ),
              FinanceBars(
                values: weeks,
                labels: [
                  for (var i = 1; i <= 4; i++)
                    AppLocalizations.of(context)
                        .message('deepWvalue60f695', {'value0': i}),
                ],
                footer: smallRow(
                  best == 0
                      ? AppLocalizations.of(context).message('uiNoPaidSales')
                      : AppLocalizations.of(context).message('uiBestWeekW', {
                          'value0': weeks.indexOf(best) + 1,
                          'value1': compactMoney(best),
                        }),
                  AppLocalizations.of(context)
                      .message('uiAvg', {'value0': compactMoney(total / 4)}),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              financeTitle(
                context,
                AppLocalizations.of(context).message('uiRecentSales'),
              ),
              FinanceCard(
                padding: 0,
                child: recent.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          AppLocalizations.of(context)
                              .message('uiNoTransactionsForThisMonth'),
                        ),
                      )
                    : Column(
                        children: recent
                            .take(showAllTransactions ? recent.length : 4)
                            .map((r) {
                          final sale = r['isSale'] == true;
                          return dataTile(
                            sale ? cropEmoji(r['cropEmoji'] as String?) : '🧪',
                            sale
                                ? '${r['crop']} • ${r['weight']} kg'
                                : r['description'] as String,
                            '${DateFormat('MMM d', Localizations.localeOf(context).languageCode).format(DateTime.parse(r['date'] as String))} • ${sale ? _buyerDisplayName(r['buyerId']) : r['category']}',
                            '${sale ? '+' : '−'}${money(sale ? FinanceStore.amount(r) : FinanceStore.number(r['amount']))}',
                            subtitleRight: sale
                                ? (r['status'] == 'Paid now'
                                    ? AppLocalizations.of(context)
                                        .message('uiPAID')
                                    : (r['status'] as String).toUpperCase())
                                : null,
                            rightColor: sale ? financeGreen : Colors.redAccent,
                            onTap: sale ? () => saleDetails(r) : null,
                          );
                        }).toList(),
                      ),
              ),
              if (recent.length > 4)
                TextButton(
                  onPressed: () => setState(
                    () => showAllTransactions = !showAllTransactions,
                  ),
                  child: Text(
                    showAllTransactions
                        ? AppLocalizations.of(context)
                            .message('uiShowRecentOnly')
                        : AppLocalizations.of(context).message(
                            'uiViewAllTransactions',
                            {'value0': recent.length},
                          ),
                  ),
                ),
              if (drafts.isNotEmpty) ...[
                financeTitle(
                  context,
                  AppLocalizations.of(context).message('uiDrafts'),
                ),
                FinanceCard(
                  padding: 0,
                  child: Column(
                    children: drafts
                        .map(
                          (s) => dataTile(
                            cropEmoji(s['cropEmoji'] as String?),
                            '${s['crop']} • ${s['weight']} kg',
                            AppLocalizations.of(context)
                                .message('uiTapToResumeDraft'),
                            money(FinanceStore.amount(s)),
                            onTap: () => addSale(s),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              financeTitle(
                context,
                AppLocalizations.of(context).message('uiTopBuyers'),
              ),
              if (ranked.isEmpty)
                FinanceCard(
                  child: Text(
                    AppLocalizations.of(context)
                        .message('uiBuyerRankingsAppearAfterYourFirstSale'),
                  ),
                ),
              ...ranked.map((e) {
                final bs = sales.where((s) => s['buyerId'] == e.key).toList();
                final name = _buyerDisplayName(e.key);
                return FinanceCard(
                  padding: 0,
                  child: dataTile(
                    initials(name),
                    name,
                    AppLocalizations.of(context).message('uiPurchasesKg', {
                      'value0': bs.length,
                      'value1': sum(bs, 'weight').toStringAsFixed(1),
                    }),
                    compactMoney(e.value),
                    onTap: buyers,
                  ),
                );
              }),
              Row(
                children: [
                  Expanded(
                    child: financeButton(
                      context,
                      AppLocalizations.of(context).message('uiExportReport'),
                      exportIncome,
                      outlined: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: financeButton(
                      context,
                      AppLocalizations.of(context).message('uiAddSale'),
                      addSale,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ];
  }

  String initials(String name) => name
      .split(' ')
      .where((s) => s.isNotEmpty)
      .take(2)
      .map((s) => s[0])
      .join();

  List<Widget> costs() {
    final cost = ['Structure', 'Irrigation', 'Crop inputs']
        .fold<double>(0, (s, c) => s + FinanceStore.number(store.plan[c]));
    final earned = FinanceStore.number(store.plan['revenue']),
        profit = earned - cost;
    final base = DateTime(DateTime.now().year, DateTime.now().month);
    final forecast =
        [.12, .08, .19, .27, .34].map((p) => earned * p - cost / 5).toList();
    return [
      FinanceResponsiveGrid(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: metric(
                      'Rs',
                      AppLocalizations.of(context).message('uiESTIMATEDCOST'),
                      compactMoney(cost),
                      AppLocalizations.of(context)
                          .message('uiMaterialsCropInputs'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: metric(
                      '↗',
                      AppLocalizations.of(context)
                          .message('uiPROJECTEDREVENUE'),
                      compactMoney(earned),
                      AppLocalizations.of(context).message('uiHarvestCycle'),
                      green: true,
                    ),
                  ),
                ],
              ),
              FinanceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    smallRow(
                      AppLocalizations.of(context).message('uiPROJECTEDPROFIT'),
                      cost == 0
                          ? AppLocalizations.of(context).message('uiROI')
                          : AppLocalizations.of(context)
                              .message('uiROI9c5c6c', {
                              'value0':
                                  (profit / cost * 100).toStringAsFixed(0),
                            }),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      money(profit),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 24),
                    smallRow(
                      AppLocalizations.of(context).message('uiCOST'),
                      AppLocalizations.of(context).message('uiREVENUE'),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        children: [
                          Expanded(
                            flex: cost <= 0
                                ? 1
                                : cost.round().clamp(1, 1000000000),
                            child: Container(
                              height: 22,
                              color: const Color(0xFFFFBE1D),
                            ),
                          ),
                          Expanded(
                            flex: earned <= 0
                                ? 1
                                : earned.round().clamp(1, 1000000000),
                            child: Container(
                              height: 22,
                              color: const Color(0xFF49AF4E),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    smallRow(
                      '🟡 ${compactMoney(cost)}',
                      '🟢 ${compactMoney(earned)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: financeTitle(
                      context,
                      AppLocalizations.of(context).message('uiProfitForecast'),
                    ),
                  ),
                  muted(AppLocalizations.of(context).message('uiMonthly')),
                ],
              ),
              muted(
                AppLocalizations.of(context)
                    .message('uiProjectedRevenueDistributionMonthCycle'),
              ),
              const SizedBox(height: 10),
              FinanceBars(
                values: forecast,
                labels: List.generate(
                  5,
                  (i) => DateFormat(
                    'MMM',
                    Localizations.localeOf(context).languageCode,
                  ).format(DateTime(base.year, base.month + i)),
                ),
                colors: const [
                  Color(0xFFFFD54A),
                  Color(0xFF49AF4E),
                  Color(0xFF49AF4E),
                  Color(0xFF49AF4E),
                  Color(0xFF49AF4E),
                ],
                footer: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    muted(
                      AppLocalizations.of(context)
                          .message('uiAssumptionRevenueEqualMonthlyCosts'),
                    ),
                    if (forecast.any((v) => v < 0))
                      muted(
                        AppLocalizations.of(context)
                            .message('uiRedBarsShowProjectedLosses', {
                          'value0': forecast
                              .where((v) => v < 0)
                              .map(money)
                              .join(', '),
                        }),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              financeTitle(
                context,
                AppLocalizations.of(context).message('uiCostBreakdown'),
              ),
              FinanceCard(
                padding: 0,
                child: Column(
                  children: [
                    for (final e in {
                      'Structure': 'Frame, cover, shade',
                      'Irrigation': 'Pipes + emitters',
                      'Crop inputs': 'Seeds, substrate, fertilizer',
                    }.entries)
                      dataTile(
                        {
                          'Structure': '🏗️',
                          'Irrigation': '💧',
                          'Crop inputs': '🌱',
                        }[e.key]!,
                        AppLocalizations.of(context).catalogText(e.key),
                        AppLocalizations.of(context).catalogText(e.value),
                        money(FinanceStore.number(store.plan[e.key])),
                        onTap: () => financeEditor(context, store, 'Plan'),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              financeButton(
                context,
                AppLocalizations.of(context).message('uiExportPDFPlan'),
                exportPlan,
                icon: Icons.download_outlined,
              ),
              const SizedBox(height: 10),
              financeButton(
                context,
                AppLocalizations.of(context).message('uiEditPlanAssumptions'),
                () => financeEditor(context, store, 'Plan'),
                outlined: true,
              ),
            ],
          ),
        ],
      ),
    ];
  }

  Widget management() => Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        runSpacing: 4,
        children: [
          TextButton.icon(
            onPressed: buyers,
            icon: const Icon(Icons.people_outline, size: 18),
            label: Text(AppLocalizations.of(context).message('uiBuyers')),
          ),
          TextButton.icon(
            onPressed: addHarvest,
            icon: const Icon(Icons.grass, size: 18),
            label: Text(AppLocalizations.of(context).message('noticeHarvest')),
          ),
          TextButton.icon(
            onPressed: () => financeEditor(context, store, 'Expense'),
            icon: const Icon(Icons.add, size: 18),
            label: Text(AppLocalizations.of(context).message('uiExpense')),
          ),
          TextButton(
            onPressed: () => financeEditor(context, store, 'Plan'),
            child: Text(AppLocalizations.of(context).message('uiFarmPlan')),
          ),
          TextButton(
            onPressed: importRecords,
            child: Text(
              AppLocalizations.of(context).message('uiImportFarmRecords'),
            ),
          ),
        ],
      );
  Future<void> buyers() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(ctx).height * .7,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).message('uiBuyers'),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip:
                            AppLocalizations.of(context).message('uiAddBuyer'),
                        onPressed: () async {
                          await Navigator.push(
                            ctx,
                            MaterialPageRoute<Object?>(
                              builder: (_) => BuyerForm(store: store),
                            ),
                          );
                          if (ctx.mounted) refresh(() {});
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: store.buyers.isEmpty
                      ? Center(
                          child: Text(
                            AppLocalizations.of(context)
                                .message('uiNoBuyersYetTapToAddOne'),
                          ),
                        )
                      : ListView(
                          children: store.buyers
                              .map(
                                (b) => ListTile(
                                  leading: CircleAvatar(
                                    child: Text(
                                      initials(
                                        b['name'] as String,
                                      ),
                                    ),
                                  ),
                                  title: Text(b['name'] as String),
                                  subtitle: Text(
                                    '${b['phone']} • ${AppLocalizations.of(context).catalogText(b['terms'].toString())}',
                                  ),
                                  trailing: const Icon(Icons.edit_outlined),
                                  onTap: () async {
                                    await Navigator.push(
                                      ctx,
                                      MaterialPageRoute<Object?>(
                                        builder: (_) => BuyerForm(
                                          store: store,
                                          buyer: b,
                                        ),
                                      ),
                                    );
                                    if (ctx.mounted) refresh(() {});
                                  },
                                ),
                              )
                              .toList(),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> saleDetails(FinanceRow sale) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          AppLocalizations.of(context)
              .message('uiSale', {'value0': sale['crop']}),
        ),
        content: Text(
          '${money(FinanceStore.amount(sale))}\n${_buyerDisplayName(sale['buyerId'])}\n${AppLocalizations.of(context).catalogText(sale['status'].toString())} • ${AppLocalizations.of(context).catalogText(sale['method'].toString())}\n${sale['notes']}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).message('close')),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await addSale(sale);
            },
            child: Text(AppLocalizations.of(context).message('uiEditSale')),
          ),
          if (sale['status'] != 'Paid now')
            FilledButton(
              onPressed: () async {
                final operationL10n = AppLocalizations.of(context);

                try {
                  await store.saveSale({...sale, 'status': 'Paid now'});
                  if (ctx.mounted) Navigator.pop(ctx);
                } on Object catch (_) {
                  toast(
                    operationL10n.message('uiCouldNotUpdatePayment'),
                  );
                }
              },
              child: Text(AppLocalizations.of(context).message('uiMarkPaid')),
            ),
        ],
      ),
    );
  }

  Future<void> reminders() async {
    final pending = store.sales
        .where((s) => s['draft'] != true && s['status'] != 'Paid now')
        .toList();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiPaymentReminders')),
        content: SizedBox(
          width: 360,
          child: pending.isEmpty
              ? Text(
                  AppLocalizations.of(context)
                      .message('uiNoOutstandingPayments'),
                )
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: pending
                        .map(
                          (s) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(_buyerDisplayName(s['buyerId'])),
                            subtitle: Text(
                              '${DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(DateTime.parse(s['date'] as String))} • ${AppLocalizations.of(context).catalogText(s['status'].toString())}',
                            ),
                            trailing: Text(money(FinanceStore.amount(s))),
                            onTap: () {
                              Navigator.pop(ctx);
                              saleDetails(s);
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context).message('close')),
          ),
        ],
      ),
    );
  }

  Future<void> exportIncome() => guarded(() async {
        final operationL10n = AppLocalizations.of(context);

        final sales =
            store.between(month, DateTime(month.year, month.month + 1));
        final lines = [
          [
            ...[
              'Date',
              'Type',
              'Crop / Description',
              'Buyer / Category',
              'Weight kg',
              'Rate LKR',
              'Total LKR',
              'Status',
              'Payment method',
            ].map(operationL10n.catalogText),
          ],
          ...sales.map(
            (s) => [
              s['date'],
              operationL10n.catalogText('Sale'),
              s['crop'],
              _buyerDisplayName(s['buyerId']),
              s['weight'],
              s['rate'],
              FinanceStore.amount(s),
              s['status'],
              s['method'],
            ],
          ),
          ...rowsIn(
            store.expenses,
            month,
            DateTime(month.year, month.month + 1),
          ).map(
            (e) => [
              e['date'],
              operationL10n.catalogText('Expense'),
              e['description'],
              e['category'],
              '',
              '',
              -FinanceStore.number(e['amount']),
              '',
              '',
            ],
          ),
        ];
        final saved = await saveFinanceFile(
          'greenplan-income-${DateFormat('yyyy-MM').format(month)}.csv',
          utf8.encode(
            lines.map((r) => r.map(csvCell).join(',')).join('\r\n'),
          ),
          dialogTitle: operationL10n.message('exportDialogTitle'),
        );
        toast(
          saved
              ? operationL10n.message('uiReportExported')
              : operationL10n.message('uiExportCancelled'),
        );
      });
  Future<void> exportPlan() => guarded(() async {
        final operationL10n = AppLocalizations.of(context);

        final cost = ['Structure', 'Irrigation', 'Crop inputs']
            .fold<double>(0, (s, k) => s + FinanceStore.number(store.plan[k]));
        final revenue = FinanceStore.number(store.plan['revenue']);
        final saved = await saveFinanceFile(
          'greenplan-cost-plan.pdf',
          await financeLocalizedPdf(
            [
              operationL10n.message('exportCostAnalysis'),
              operationL10n.message('exportGenerated', {
                'date': DateFormat.yMMMd(operationL10n.locale.languageCode)
                    .format(DateTime.now()),
              }),
              if (store.demo) operationL10n.message('exportDemoData'),
              '',
              ...[
                'Structure',
                'Irrigation',
                'Crop inputs',
              ].map(
                (k) =>
                    '${operationL10n.catalogText(k)}: ${money(FinanceStore.number(store.plan[k]))}',
              ),
              '',
              '${operationL10n.catalogText('Estimated cost')}: ${money(cost)}',
              '${operationL10n.catalogText('Projected revenue')}: ${money(revenue)}',
              '${operationL10n.catalogText('Projected profit')}: ${money(revenue - cost)}',
              if (cost == 0)
                operationL10n.message('exportRoiUnavailable')
              else
                'ROI: ${((revenue - cost) / cost * 100).toStringAsFixed(1)}%',
              '',
              operationL10n.message('exportForecastAssumptions'),
              operationL10n.message('exportPlanningDisclaimer'),
            ],
            operationL10n.locale,
          ),
          dialogTitle: operationL10n.message('exportDialogTitle'),
        );
        toast(
          saved
              ? operationL10n.message('uiPDFExported')
              : operationL10n.message('uiExportCancelled'),
        );
      });
  Future<void> exportAnalytics() => guarded(() async {
        final operationL10n = AppLocalizations.of(context);

        final sales = store.between(start, end),
            cost = sum(rowsIn(store.expenses, start, end), 'amount');
        final saved = await saveFinanceFile(
          'greenplan-analytics.pdf',
          await financeLocalizedPdf(
            [
              operationL10n.message('exportFarmAnalytics'),
              operationL10n.catalogText(period),
              operationL10n.message('exportFromTo', {
                'start': DateFormat.yMMMd(operationL10n.locale.languageCode)
                    .format(start),
                'end': DateFormat.yMMMd(operationL10n.locale.languageCode)
                    .format(end.subtract(const Duration(days: 1))),
              }),
              if (store.demo) operationL10n.message('exportDemoData'),
              '',
              '${operationL10n.catalogText('Revenue')}: ${money(revenue(sales))}',
              '${operationL10n.catalogText('Paid income')}: ${money(paid(sales))}',
              '${operationL10n.catalogText('Outstanding')}: ${money(revenue(sales) - paid(sales))}',
              '${operationL10n.catalogText('Costs')}: ${money(cost)}',
              '${operationL10n.catalogText('Profit')}: ${money(revenue(sales) - cost)}',
              '${operationL10n.catalogText('Harvested yield')}: ${sum(rowsIn(store.harvests, start, end), 'weight')} kg',
              '',
              ...sales.map(
                (s) =>
                    '${DateFormat('MMM d', operationL10n.locale.languageCode).format(DateTime.parse(s['date'] as String))} ${s['crop']} ${money(FinanceStore.amount(s))} ${operationL10n.catalogText(s['status'].toString())}',
              ),
            ],
            operationL10n.locale,
          ),
          dialogTitle: operationL10n.message('exportDialogTitle'),
        );
        toast(
          saved
              ? operationL10n.message('uiAnalyticsPDFExported')
              : operationL10n.message('uiExportCancelled'),
        );
      });
  Future<void> resetDemo() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiClearDemoLedger')),
        content: Text(
          AppLocalizations.of(context)
              .message('uiThisRemovesTheDemoLedgerIncludingChangesMadeWhile'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GreenPlanPopupTheme.destructiveSurface,
              foregroundColor: GreenPlanPopupTheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(context).message('uiClearDemo')),
          ),
        ],
      ),
    );
    if (yes ?? false) {
      await guarded(
        () => store.commit(
          newBuyers: [],
          newSales: [],
          newHarvests: [],
          newExpenses: [],
          isDemo: false,
          newPlan: {
            'Structure': 0.0,
            'Irrigation': 0.0,
            'Crop inputs': 0.0,
            'revenue': 0.0,
            'plants': 0,
            'loss': 0.0,
          },
        ),
      );
    }
  }

  Future<void> importRecords() => guarded(() async {
        final operationL10n = AppLocalizations.of(context);

        if (store.demo) {
          toast(
            AppLocalizations.of(context)
                .message('uiClearTheDemoBeforeImportingYourFarmRecords'),
          );
          return;
        }
        final records = OfflineStorage.getAll(OfflineStorage.farmRecordsBox)
            .where((r) => r['userId'] == store.owner)
            .toList();
        final harvests = [...store.harvests], expenses = [...store.expenses];
        for (final r in records) {
          final id = 'record-${r['id']}';
          if (r['type'] == 'harvest' &&
              (r['harvestUnit'] == 'kg' || r['harvestUnit'] == null) &&
              !harvests.any((h) => h['id'] == id)) {
            harvests.add({
              'id': id,
              'crop': r['cropName'],
              'weight': FinanceStore.number(r['harvestQuantity']),
              'date': r['date'],
            });
          }
          if (['expense', 'input', 'labor'].contains(r['type']) &&
              r['currency'] == 'LKR' &&
              !expenses.any((e) => e['id'] == id)) {
            expenses.add({
              'id': id,
              'description': r['description'],
              'category': r['expenseCategory'] ?? 'Other',
              'amount': FinanceStore.number(r['amount']),
              'date': r['date'],
            });
          }
        }
        final count = harvests.length +
            expenses.length -
            store.harvests.length -
            store.expenses.length;
        await store.commit(newHarvests: harvests, newExpenses: expenses);
        toast(
          operationL10n.message(
            'uiImportedRecordsOnlyKgHarvestsAndLKRCostsAre',
            {'value0': count},
          ),
        );
      });
}
