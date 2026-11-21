import 'package:flutter/material.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

/// Uses the existing harvest repository and never substitutes sample yield.
class DashboardYieldSummary extends StatefulWidget {
  const DashboardYieldSummary({
    required this.userId,
    required this.onOpen,
    super.key,
  });
  final String? userId;
  final VoidCallback onOpen;
  @override
  State<DashboardYieldSummary> createState() => _DashboardYieldSummaryState();
}

class _DashboardYieldSummaryState extends State<DashboardYieldSummary> {
  Stream<List<Harvest>>? _harvests;
  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(DashboardYieldSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) _subscribe();
  }

  void _subscribe() {
    _harvests = widget.userId == null
        ? Stream.value(<Harvest>[])
        : HarvestRepository.instance.watchHarvests();
  }

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.text('dashboardYield'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<Harvest>>(
            key: ValueKey(widget.userId),
            stream: _harvests,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Column(
                  children: [
                    Text(l.dashboardLoadError),
                    TextButton(
                      onPressed: () => setState(_subscribe),
                      child: Text(l.retry),
                    ),
                  ],
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final totals = <String, double>{};
              for (final harvest in snapshot.data!) {
                if (harvest.userId != widget.userId) continue;
                totals.update(
                  harvest.cropName,
                  (weight) => weight + harvest.weightKg,
                  ifAbsent: () => harvest.weightKg,
                );
              }
              if (totals.isEmpty) return Text(l.text('dashboardNoHarvest'));
              return Column(
                children: [
                  for (final entry in totals.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.grass, color: Color(0xFF118B38)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(entry.key)),
                          Text(
                            AppLocalizations.of(context).message(
                              'uiKg',
                              {'value0': entry.value.toStringAsFixed(1)},
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          TextButton(
            onPressed: widget.onOpen,
            child: Text(l.text('dashboardViewAll')),
          ),
        ],
      ),
    );
  }
}
