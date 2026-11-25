import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_estimates.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class GreenhouseDashboardPage extends StatelessWidget {
  const GreenhouseDashboardPage({
    required this.plan,
    required this.syncStatus,
    required this.onEditLayout,
    required this.onEditLocation,
    required this.onOpenMaterials,
    required this.onStartCrop,
    required this.onScanDisease,
    required this.onAddActivity,
    required this.onRetrySync,
    super.key,
  });

  final GreenhousePlan plan;
  final String? syncStatus;
  final VoidCallback onEditLayout;
  final VoidCallback onEditLocation;
  final VoidCallback onOpenMaterials;
  final VoidCallback onStartCrop;
  final VoidCallback onScanDisease;
  final ValueChanged<GreenhouseActivity> onAddActivity;
  final VoidCallback onRetrySync;

  @override
  Widget build(BuildContext context) {
    final progress = GreenhouseEstimates.cropProgressPercent(plan.activeCrop);
    final tasks = plan.activities
        .where(
          (activity) =>
              activity.type == 'task' &&
              activity.occurredAt.isAfter(DateTime.now()),
        )
        .toList()
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final latestScan = plan.activities
        .where((activity) => activity.type == 'disease')
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    final harvestKg = GreenhouseEstimates.harvestedKilograms(plan.activities);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F1),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).inlineText('Greenhouse dashboard'),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip:
                AppLocalizations.of(context).inlineText('Greenhouse actions'),
            onSelected: (action) {
              switch (action) {
                case 'layout':
                  onEditLayout();
                case 'location':
                  onEditLocation();
                case 'materials':
                  onOpenMaterials();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'layout',
                child: Text(
                  AppLocalizations.of(context).inlineText('Edit layout'),
                ),
              ),
              PopupMenuItem(
                value: 'location',
                child: Text(
                  AppLocalizations.of(context).inlineText('Edit location'),
                ),
              ),
              PopupMenuItem(
                value: 'materials',
                child: Text(
                  AppLocalizations.of(context)
                      .inlineText('Materials & irrigation'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                _PlanHeader(plan: plan),
                if (syncStatus != null) ...[
                  const SizedBox(height: 10),
                  _SyncBanner(
                    message: syncStatus!,
                    onRetry: onRetrySync,
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _MetricCard(
                      label: 'Plant positions',
                      value: '${plan.layout.plantCount}',
                      detail:
                          '${plan.layout.rows} rows × ${plan.layout.columns} × ${plan.layout.tiers} tiers',
                      icon: Icons.grid_view,
                    ),
                    _MetricCard(
                      label: 'Harvest logged',
                      value: '${harvestKg.toStringAsFixed(1)} kg',
                      detail: 'Grower-entered harvest records',
                      icon: Icons.scale_outlined,
                    ),
                    _MetricCard(
                      label: 'Upcoming tasks',
                      value: '${tasks.length}',
                      detail: 'Scheduled in this greenhouse',
                      icon: Icons.event_note,
                    ),
                    _MetricCard(
                      label: 'Latest crop scan',
                      value: latestScan.isEmpty ? 'Not recorded' : 'See note',
                      detail: latestScan.isEmpty
                          ? 'No greenhouse scan recorded'
                          : latestScan.first.title,
                      icon: Icons.health_and_safety_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _CropCycleCard(
                  plan: plan,
                  progress: progress,
                  onStartCrop: onStartCrop,
                ),
                const SizedBox(height: 12),
                _LayoutSummary(
                  plan: plan,
                  onEditLayout: onEditLayout,
                ),
                const SizedBox(height: 12),
                _LocationSummary(
                  plan: plan,
                  onEditLocation: onEditLocation,
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  onWater: () => _recordActivity(
                    context,
                    type: 'watering',
                    title: 'Watering logged',
                    description: 'Recorded by the grower.',
                  ),
                  onFertilize: () => _recordActivity(
                    context,
                    type: 'fertilizer',
                    title: 'Fertilizer application logged',
                    description: 'Recorded by the grower.',
                  ),
                  onHarvest: () => _recordHarvest(context),
                  onTask: () => _scheduleTask(context),
                  onScan: onScanDisease,
                  onMaterials: onOpenMaterials,
                ),
                const SizedBox(height: 12),
                if (tasks.isNotEmpty) ...[
                  _TaskCard(tasks: tasks),
                  const SizedBox(height: 12),
                ],
                _CropHistoryCard(crops: plan.cropHistory),
                const SizedBox(height: 12),
                _ActivityCard(activities: plan.activities),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _recordActivity(
    BuildContext context, {
    required String type,
    required String title,
    required String description,
  }) async {
    onAddActivity(
      GreenhouseActivity(
        id: '${type}_${DateTime.now().microsecondsSinceEpoch}',
        type: type,
        title: title,
        description: description,
        occurredAt: DateTime.now(),
      ),
    );
  }

  Future<void> _recordHarvest(BuildContext context) async {
    final controller = TextEditingController();
    final quantity = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context).inlineText('Log harvested yield'),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context)
                .inlineText('Actual harvested weight'),
            suffixText: 'kg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).inlineText('Cancel')),
          ),
          FilledButton(
            onPressed: () {
              final parsed = double.tryParse(controller.text.trim());
              Navigator.pop(
                context,
                parsed != null && parsed.isFinite && parsed > 0 ? parsed : null,
              );
            },
            child: Text(AppLocalizations.of(context).inlineText('Save')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (quantity == null) return;
    final now = DateTime.now();
    onAddActivity(
      GreenhouseActivity(
        id: 'harvest_${now.microsecondsSinceEpoch}',
        type: 'harvest',
        title: 'Harvest logged',
        description: 'Actual harvested weight entered by the grower.',
        occurredAt: now,
        quantity: quantity,
        unit: 'kg',
      ),
    );
  }

  Future<void> _scheduleTask(BuildContext context) async {
    final titleController = TextEditingController();
    var dueDate = DateTime.now().add(const Duration(days: 1));
    final activity = await showDialog<GreenhouseActivity>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            AppLocalizations.of(context).inlineText('Schedule greenhouse task'),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).inlineText('Task'),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: dueDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) setDialogState(() => dueDate = date);
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  MaterialLocalizations.of(context).formatMediumDate(dueDate),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context).inlineText('Cancel')),
            ),
            FilledButton(
              onPressed: () {
                final title = titleController.text.trim();
                if (title.isEmpty) return;
                Navigator.pop(
                  context,
                  GreenhouseActivity(
                    id: 'task_${DateTime.now().microsecondsSinceEpoch}',
                    type: 'task',
                    title: title,
                    description: 'Scheduled by the grower.',
                    occurredAt: DateTime(
                      dueDate.year,
                      dueDate.month,
                      dueDate.day,
                      9,
                    ),
                  ),
                );
              },
              child: Text(AppLocalizations.of(context).inlineText('Schedule')),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    if (activity != null) onAddActivity(activity);
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader({required this.plan});

  final GreenhousePlan plan;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (plan.landPhotoPreviewBase64 != null)
            SizedBox(
              height: 150,
              width: double.infinity,
              child: Image.memory(
                base64Decode(plan.landPhotoPreviewBase64!),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => SizedBox(
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context)
                          .inlineText('Local photo preview unavailable'),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: const Color(0xFF205F2C),
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).inlineText(
                    '${plan.lengthMeters} m × ${plan.widthMeters} m × ${plan.heightMeters} m  ·  ${plan.areaSquareMeters.toStringAsFixed(1)} m²',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).inlineText(
                    'Budget entered: LKR ${_formatLkr(plan.budgetLkr)}',
                  ),
                ),
                Text(
                  AppLocalizations.of(context).inlineText(
                    'No supplier cost or construction suitability has been inferred.',
                  ),
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncBanner extends StatelessWidget {
  const _SyncBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3D6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.sync_problem, color: Color(0xFF9A5A00)),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).inlineText('Sync')),
            ),
          ],
        ),
      );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 240,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: const Color(0xFF2E7D32)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF205F2C),
                        ),
                      ),
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _CropCycleCard extends StatelessWidget {
  const _CropCycleCard({
    required this.plan,
    required this.progress,
    required this.onStartCrop,
  });

  final GreenhousePlan plan;
  final double? progress;
  final VoidCallback onStartCrop;

  @override
  Widget build(BuildContext context) {
    final crop = plan.activeCrop;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)
                        .inlineText('Current crop cycle'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onStartCrop,
                  icon: const Icon(Icons.add),
                  label: Text(crop == null ? 'Select crop' : 'Change crop'),
                ),
              ],
            ),
            if (crop == null)
              Text(
                AppLocalizations.of(context)
                    .inlineText('No active crop has been entered.'),
              )
            else ...[
              Text(
                crop.name,
                style: const TextStyle(
                  color: Color(0xFF205F2C),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: (progress ?? 0) / 100),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context).inlineText(
                  '${(progress ?? 0).toStringAsFixed(0)}% of ${crop.durationDays} planned days · expected harvest ${MaterialLocalizations.of(context).formatMediumDate(crop.expectedHarvestAt)}',
                ),
              ),
              Text(
                AppLocalizations.of(context).inlineText(
                  'Calendar estimate from the grower-entered planting date and duration.',
                ),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LayoutSummary extends StatelessWidget {
  const _LayoutSummary({
    required this.plan,
    required this.onEditLayout,
  });

  final GreenhousePlan plan;
  final VoidCallback onEditLayout;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)
                          .inlineText('Layout & irrigation'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onEditLayout,
                    child:
                        Text(AppLocalizations.of(context).inlineText('Edit')),
                  ),
                ],
              ),
              Text(
                AppLocalizations.of(context).inlineText(
                  '${plan.layout.rows} rows · ${plan.layout.columns} positions per row · ${plan.layout.tiers} tiers · ${plan.layout.plantSpacingMeters} m plant spacing · ${plan.layout.rowSpacingMeters} m row spacing',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppLocalizations.of(context)
                    .inlineText('Method: ${plan.irrigationMethod.label}'),
              ),
              Text(
                AppLocalizations.of(context).inlineText(
                  'Configured layout values; verify actual site and crop spacing.',
                ),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      );
}

class _LocationSummary extends StatelessWidget {
  const _LocationSummary({
    required this.plan,
    required this.onEditLocation,
  });

  final GreenhousePlan plan;
  final VoidCallback onEditLocation;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE4EFE1),
            child: Icon(Icons.place_outlined, color: Color(0xFF2E7D32)),
          ),
          title: Text(
            AppLocalizations.of(context)
                .inlineText('Farm location & conditions'),
          ),
          subtitle: Text(
            AppLocalizations.of(context).inlineText(
              '${plan.location.climateZone.label} climate · ${plan.location.waterSource.label} water · ${plan.location.latitude.toStringAsFixed(4)}, ${plan.location.longitude.toStringAsFixed(4)}',
            ),
          ),
          trailing: IconButton(
            tooltip:
                AppLocalizations.of(context).inlineText('Edit farm location'),
            onPressed: onEditLocation,
            icon: const Icon(Icons.edit_outlined),
          ),
        ),
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.onWater,
    required this.onFertilize,
    required this.onHarvest,
    required this.onTask,
    required this.onScan,
    required this.onMaterials,
  });

  final VoidCallback onWater;
  final VoidCallback onFertilize;
  final VoidCallback onHarvest;
  final VoidCallback onTask;
  final VoidCallback onScan;
  final VoidCallback onMaterials;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).inlineText('Production actions'),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ActionButton(
                    label: 'Log watering',
                    icon: Icons.water_drop_outlined,
                    onPressed: onWater,
                  ),
                  _ActionButton(
                    label: 'Log fertilizer',
                    icon: Icons.grass,
                    onPressed: onFertilize,
                  ),
                  _ActionButton(
                    label: 'Log harvest',
                    icon: Icons.scale_outlined,
                    onPressed: onHarvest,
                  ),
                  _ActionButton(
                    label: 'Schedule task',
                    icon: Icons.event_available,
                    onPressed: onTask,
                  ),
                  _ActionButton(
                    label: 'Scan disease',
                    icon: Icons.document_scanner_outlined,
                    onPressed: onScan,
                  ),
                  _ActionButton(
                    label: 'Bill of materials',
                    icon: Icons.inventory_2_outlined,
                    onPressed: onMaterials,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).inlineText(
                  'Logs and task dates are grower-entered. AI scan output is a screening aid, not a diagnosis.',
                ),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.tasks});

  final List<GreenhouseActivity> tasks;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).inlineText('Upcoming tasks'),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              for (final task in tasks)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_note),
                  title: Text(task.title),
                  subtitle: Text(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(task.occurredAt),
                  ),
                ),
            ],
          ),
        ),
      );
}

class _CropHistoryCard extends StatelessWidget {
  const _CropHistoryCard({required this.crops});

  final List<GreenhouseCropCycle> crops;

  @override
  Widget build(BuildContext context) => Card(
        child: ExpansionTile(
          title: Text(
            AppLocalizations.of(context).inlineText('Crop history'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            AppLocalizations.of(context)
                .inlineText('${crops.length} completed or replaced cycles'),
          ),
          children: crops.isEmpty
              ? [
                  ListTile(
                    title: Text(
                      AppLocalizations.of(context)
                          .inlineText('No previous crop cycles recorded.'),
                    ),
                  ),
                ]
              : [
                  for (final crop in crops.reversed)
                    ListTile(
                      title: Text(crop.name),
                      subtitle: Text(
                        AppLocalizations.of(context).inlineText(
                          '${MaterialLocalizations.of(context).formatMediumDate(crop.plantedAt)} · planned ${crop.durationDays} days',
                        ),
                      ),
                      trailing: crop.endedAt == null
                          ? null
                          : Text(
                              AppLocalizations.of(context).inlineText(
                                'Ended ${MaterialLocalizations.of(context).formatShortDate(crop.endedAt!)}',
                              ),
                            ),
                    ),
                ],
        ),
      );
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activities});

  final List<GreenhouseActivity> activities;

  @override
  Widget build(BuildContext context) {
    final sorted = [...activities]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return Card(
      child: ExpansionTile(
        title: Text(
          AppLocalizations.of(context).inlineText('Recent farm records'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          AppLocalizations.of(context)
              .inlineText('${activities.length} records'),
        ),
        children: sorted.isEmpty
            ? [
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)
                        .inlineText('No records have been entered.'),
                  ),
                ),
              ]
            : [
                for (final activity in sorted.take(20))
                  ListTile(
                    leading: Icon(_activityIcon(activity.type)),
                    title: Text(activity.title),
                    subtitle: Text(
                      AppLocalizations.of(context).inlineText(
                        '${MaterialLocalizations.of(context).formatMediumDate(activity.occurredAt)} · ${activity.description}',
                      ),
                    ),
                    trailing: activity.quantity == null
                        ? null
                        : Text(
                            AppLocalizations.of(context).inlineText(
                              '${activity.quantity!.toStringAsFixed(1)} ${activity.unit ?? ''}',
                            ),
                          ),
                  ),
              ],
      ),
    );
  }
}

IconData _activityIcon(String type) => switch (type) {
      'watering' => Icons.water_drop_outlined,
      'fertilizer' => Icons.grass,
      'harvest' => Icons.scale_outlined,
      'disease' => Icons.health_and_safety_outlined,
      'task' => Icons.event_note,
      _ => Icons.history,
    };

String _formatLkr(double value) => value.toStringAsFixed(2);
