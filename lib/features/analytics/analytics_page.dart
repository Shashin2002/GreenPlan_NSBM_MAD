import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../farm_records/farm_records_page.dart';
import 'analytics_repository.dart';
import 'analytics_summary.dart';

const _green = Color(0xFF2E7D32);
const _ink = Color(0xFF1B5E20);

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key, this.loader, this.now});
  final Future<AnalyticsData> Function()? loader;
  final DateTime? now;
  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  AnalyticsPeriod _period = AnalyticsPeriod.week;
  AnalyticsData? _data;
  String? _currency;
  bool _loading = true, _exporting = false;
  String? _error;
  int? _selectedBar;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      AnalyticsData data;
      if (widget.loader != null) {
        data = await widget.loader!();
      } else {
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid == null) {
          throw StateError('Sign in to view your farm analytics.');
        }
        data = await AnalyticsRepository().load(uid);
      }
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Analytics could not load. Sign in and retry.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _export(AnalyticsSummary summary) async {
    setState(() => _exporting = true);
    try {
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Export farm records',
        fileName:
            'greenplan-${DateFormat('yyyy-MM-dd').format(summary.start)}.csv',
        type: FileType.custom,
        allowedExtensions: ['csv'],
        bytes: Uint8List.fromList(utf8.encode(summary.toCsv())),
      );
      if (mounted && result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Analytics records exported.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Export failed. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _records() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const FarmRecordsPage()));
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final currencies = _data?.records
            .map((r) => r.currency)
            .whereType<String>()
            .where((c) => c.isNotEmpty)
            .toSet()
            .toList() ??
        <String>[];
    currencies.sort();
    final currency = currencies.contains(_currency)
        ? _currency!
        : currencies.firstOrNull ?? 'LKR';
    final s = AnalyticsSummary(
      _data?.records ?? [],
      _period,
      currency,
      widget.now ?? DateTime.now(),
    );
    return ColoredBox(
      color: const Color(0xFFF1F8E9),
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: _green,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.eco_outlined, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Analytics',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        Text(
                          'Your farm performance',
                          style: TextStyle(color: _green, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Export CSV',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _green,
                    ),
                    onPressed: _loading || _exporting || s.records.isEmpty
                        ? null
                        : () => _export(s),
                    icon: _exporting
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.file_download_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final period in AnalyticsPeriod.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(period.label),
                          selected: period == _period,
                          showCheckmark: false,
                          selectedColor: _green,
                          backgroundColor: Colors.white,
                          side: BorderSide.none,
                          shape: const StadiumBorder(),
                          labelStyle: TextStyle(
                            color: period == _period ? Colors.white : _ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          onSelected: (_) => setState(() {
                            _period = period;
                            _selectedBar = null;
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${DateFormat('d MMM').format(s.start)} – ${DateFormat('d MMM yyyy').format(s.end.subtract(const Duration(days: 1)))}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF718078),
                      ),
                    ),
                  ),
                  if (currencies.length > 1)
                    DropdownButton<String>(
                      value: currency,
                      items: currencies
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (c) => setState(() => _currency = c),
                    ),
                ],
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(color: _green),
                  ),
                )
              else if (_error != null)
                _notice(_error!)
              else ...[
                if (_data?.notice != null) _notice(_data!.notice!),
                if (s.records.isEmpty)
                  _card(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Start your farm story',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _ink,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Add harvest, income and expense records to see your performance here.',
                        ),
                        TextButton.icon(
                          onPressed: _records,
                          icon: const Icon(Icons.add),
                          label: const Text('Add farm records'),
                        ),
                      ],
                    ),
                  ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = (constraints.maxWidth - 12) / 2;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _metric(
                          width,
                          'TOTAL YIELD',
                          '${_number(s.yieldKg)} kg',
                          Icons.grass,
                          _change(s.yieldKg, s.previousYield),
                          primary: true,
                        ),
                        _metric(
                          width,
                          'REVENUE',
                          _money(s.revenue, currency),
                          Icons.payments_outlined,
                          _change(s.revenue, s.previousRevenue),
                        ),
                        _metric(
                          width,
                          'ACTIVE CROPS',
                          _data?.cropCount?.toString() ?? '—',
                          Icons.spa_outlined,
                          'Current saved crops',
                        ),
                        _metric(
                          width,
                          'LOSSES',
                          '${_number(s.lossKg)} kg',
                          Icons.trending_down,
                          _change(s.lossKg, s.previousLoss),
                        ),
                      ],
                    );
                  },
                ),
                _heading(
                  'Yield trend',
                  trailing:
                      _period == AnalyticsPeriod.week ? 'Daily' : 'By period',
                ),
                Text(
                  'Last ${_period.days} days • kg harvested',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 8),
                _card(
                  Column(
                    children: [
                      SizedBox(
                        height: 170,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < s.buckets.length; i++)
                              Expanded(child: _bar(s, i)),
                          ],
                        ),
                      ),
                      const Divider(height: 26, color: Color(0xFFEDF5EB)),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _barCaption(s),
                              style: const TextStyle(
                                fontSize: 11,
                                color: _ink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            'Avg: ${_number(s.yieldKg / _period.days)} kg/day',
                            style: const TextStyle(fontSize: 10, color: _green),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (s.excludedUnits > 0)
                  Text(
                    '${s.excludedUnits} harvest record(s) use unsupported units and are excluded from kg totals.',
                    style: const TextStyle(fontSize: 11, color: Colors.brown),
                  ),
                _heading('Cost vs revenue'),
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _financial(
                        'Costs in this period',
                        s.costs,
                        currency,
                        Colors.amber,
                        s,
                      ),
                      const SizedBox(height: 20),
                      _financial(
                        'Revenue in this period',
                        s.revenue,
                        currency,
                        const Color(0xFF4CAF50),
                        s,
                      ),
                      const Divider(height: 32, color: Color(0xFFEDF5EB)),
                      const Text(
                        'NET PROFIT',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.blueGrey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 18,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _money(s.profit, currency),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: s.profit < 0 ? Colors.red : _ink,
                            ),
                          ),
                          Chip(
                            label: Text(
                              s.roi == null
                                  ? 'ROI unavailable'
                                  : '${s.roi!.toStringAsFixed(0)}% ROI',
                              style: const TextStyle(
                                color: _green,
                                fontSize: 11,
                              ),
                            ),
                            backgroundColor: const Color(0xFFE8F5E9),
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _heading('Top performing crops'),
                _cropCard(s),
                const SizedBox(height: 12),
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'HARVEST QUALITY SCORE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${s.qualityScore?.toStringAsFixed(1) ?? '—'} / 10',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        s.qualityScore == null
                            ? 'Add quality ratings to harvest records.'
                            : 'Based on ${s.ratings.length} recorded harvest ratings; not a farm health diagnosis.',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 14),
                      LinearProgressIndicator(
                        value: (s.qualityScore ?? 0) / 10,
                        backgroundColor: Colors.white24,
                        color: const Color(0xFF81C784),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                  color: _green,
                ),
                const SizedBox(height: 12),
                _card(
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.auto_awesome_outlined,
                        color: Color(0xFFBA6500),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Farm insight',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF9E4B00),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.insight,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF9E4B00),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Calculated from your records',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.brown,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  color: const Color(0xFFFFFAE9),
                ),
                TextButton.icon(
                  onPressed: _records,
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Manage farm records'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _number(double value) => NumberFormat('#,##0.#').format(value);
  String _money(double value, String currency) =>
      '${currency == 'LKR' ? 'Rs.' : currency} ${_number(value)}';
  String _change(double current, double previous) => previous <= 0
      ? 'No previous-period comparison'
      : '${current >= previous ? '↑' : '↓'} ${((current - previous).abs() / previous * 100).toStringAsFixed(0)}% vs previous period';
  Widget _notice(String text) => _card(
        Column(
          children: [
            Text(text),
            TextButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
  Widget _card(Widget child, {Color color = Colors.white}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: _green.withValues(alpha: 0.05),
              blurRadius: 22,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: child,
      );
  Widget _heading(String title, {String? trailing}) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: const TextStyle(
                  color: _green,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      );
  Widget _metric(
    double width,
    String label,
    String value,
    IconData icon,
    String detail, {
    bool primary = false,
  }) =>
      SizedBox(
        width: width,
        child: _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primary ? Colors.white12 : const Color(0xFFF0F7EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: primary ? const Color(0xFFC5E1A5) : _green,
                  size: 21,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: primary ? Colors.white70 : Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 25,
                  color: primary ? Colors.white : _ink,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                detail,
                style: TextStyle(
                  fontSize: 10,
                  color: primary ? Colors.white70 : Colors.blueGrey,
                ),
              ),
            ],
          ),
          color: primary ? _green : Colors.white,
        ),
      );
  Widget _bar(AnalyticsSummary s, int index) {
    final bucket = s.buckets[index];
    final max = s.buckets.map((b) => b.kg).fold(0.0, (a, b) => a > b ? a : b);
    return Tooltip(
      message: '${bucket.label}: ${_number(bucket.kg)} kg',
      child: InkWell(
        onTap: () => setState(() => _selectedBar = index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_selectedBar == index)
                Text(
                  _number(bucket.kg),
                  style: const TextStyle(fontSize: 9, color: _ink),
                ),
              Container(
                height: max == 0
                    ? 2
                    : (bucket.kg / max * 125).clamp(2, 125).toDouble(),
                decoration: BoxDecoration(
                  color: bucket.kg == max && max > 0
                      ? _green
                      : const Color(0xFF4CAF50),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                child: Text(
                  bucket.label,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.blueGrey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _barCaption(AnalyticsSummary s) {
    if (s.yieldKg == 0) return 'No recorded harvest';
    final b = _selectedBar == null
        ? s.buckets.reduce((a, b) => a.kg >= b.kg ? a : b)
        : s.buckets[_selectedBar!];
    return '${_selectedBar == null ? 'Best' : 'Selected'}: ${b.label} • ${_number(b.kg)} kg';
  }

  Widget _financial(
    String label,
    double value,
    String currency,
    Color color,
    AnalyticsSummary s,
  ) {
    final max = s.costs > s.revenue ? s.costs : s.revenue;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.blueGrey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              _money(value, currency),
              style: TextStyle(
                fontSize: 12,
                color: color == Colors.amber ? Colors.red : _green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        LinearProgressIndicator(
          value: max <= 0 ? 0 : (value / max).clamp(0, 1),
          color: color,
          backgroundColor: color.withValues(alpha: 0.08),
          minHeight: 11,
          borderRadius: BorderRadius.circular(10),
        ),
      ],
    );
  }

  Widget _cropCard(AnalyticsSummary s) {
    final crops = s.cropYield.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return _card(
      crops.isEmpty
          ? const Text(
              'No harvest records in this period.',
              style: TextStyle(color: Colors.blueGrey),
            )
          : Column(
              children: [
                for (var i = 0; i < crops.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 26, color: Color(0xFFEDF5EB)),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.eco, color: _green),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              crops[i].key,
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_number(crops[i].value)} kg harvested',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${(crops[i].value / s.yieldKg * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: _green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}
