import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

/// Counts only recorded task completions; elapsed time is not completion.
class DashboardCropProgress {
  DashboardCropProgress(Map<dynamic, dynamic> crop)
      : name = crop['name']?.toString() ?? '' {
    final weeks = crop['weeks'];
    if (weeks is! List) return;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final week in weeks.whereType<Map<dynamic, dynamic>>()) {
      final tasks = week['tasks'];
      if (tasks is List) {
        total += tasks.length;
        final recorded = week['completedTasks'];
        if (recorded is List) {
          completed += recorded
              .whereType<int>()
              .where((index) => index >= 0 && index < tasks.length)
              .toSet()
              .length;
        }
      }
      final dates = week['date_range'] ?? week['dateRange'];
      if (dates is List && dates.length >= 2) {
        final start = DateTime.tryParse('${dates.first}');
        final end = DateTime.tryParse('${dates.last}');
        if (start != null &&
            end != null &&
            !today.isBefore(start) &&
            !today.isAfter(end)) {
          stage = week['stage']?.toString() ?? '';
          daysRemaining = end.difference(today).inDays.clamp(0, 10000);
        }
      }
    }
  }
  final String name;
  String stage = '';
  int total = 0, completed = 0;
  int? daysRemaining;
  double? get fraction => total == 0 ? null : completed / total;
}

class DashboardCropOverview extends StatefulWidget {
  const DashboardCropOverview({
    required this.userId,
    required this.onOpen,
    super.key,
  });
  final String? userId;
  final VoidCallback onOpen;
  @override
  State<DashboardCropOverview> createState() => _DashboardCropOverviewState();
}

class _DashboardCropOverviewState extends State<DashboardCropOverview> {
  Stream<DocumentSnapshot<Map<String, dynamic>>>? _records;
  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(DashboardCropOverview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) _subscribe();
  }

  void _subscribe() {
    _records = widget.userId == null
        ? null
        : FirebaseFirestore.instance
            .collection('Farmers')
            .doc(widget.userId)
            .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          key: ValueKey(widget.userId),
          stream: _records,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return TextButton(
                onPressed: () => setState(_subscribe),
                child: Text(l.dashboardLoadError),
              );
            }
            if (widget.userId != null && !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final raw = snapshot.data?.data()?['crops'];
            final crops = raw is List
                ? raw
                    .whereType<Map<dynamic, dynamic>>()
                    .map(DashboardCropProgress.new)
                    .toList()
                : <DashboardCropProgress>[];
            if (crops.isEmpty) return Text(l.noCropsFound);
            return Column(
              children: [
                for (final crop in crops.take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: InkWell(
                      onTap: widget.onOpen,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.grass,
                            size: 32,
                            color: Color(0xFF118B38),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  crop.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (crop.stage.isNotEmpty) Text(crop.stage),
                                const SizedBox(height: 8),
                                if (crop.fraction != null) ...[
                                  LinearProgressIndicator(
                                    value: crop.fraction,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${crop.completed}/${crop.total} ${l.completedTasks}',
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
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
    );
  }
}
