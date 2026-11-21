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
        title:
            Text(AppLocalizations.of(context).message('uiGreenhouseDashboard')),
        actions: [
          PopupMenuButton<String>(
            tooltip:
                AppLocalizations.of(context).message('uiGreenhouseActions'),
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
                  AppLocalizations.of(context).message('uiEditLayout'),
                ),
              ),
              PopupMenuItem(
                value: 'location',
                child: Text(
                  AppLocalizations.of(context).message('uiEditLocation'),
                ),
              ),
              PopupMenuItem(
                value: 'materials',
                child: Text(
                  AppLocalizations.of(context).message('uiMaterialsIrrigation'),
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
                      label: AppLocalizations.of(context)
                          .message('uiPlantPositions'),
                      value: '${plan.layout.plantCount}',
                      detail: AppLocalizations.of(context)
                          .message('deepValuerowsvaluevaluetiers89f81e', {
                        'value0': plan.layout.rows,
                        'value1': plan.layout.columns,
                        'value2': plan.layout.tiers,
                      }),
                      icon: Icons.grid_view,
                    ),
                    _MetricCard(
                      label: AppLocalizations.of(context)
                          .message('uiHarvestLogged'),
                      value: '${harvestKg.toStringAsFixed(1)} kg',
                      detail: AppLocalizations.of(context)
                          .message('deepGrowerenteredharvestrecords6055dd'),
                      icon: Icons.scale_outlined,
                    ),
                    _MetricCard(
                      label: AppLocalizations.of(context)
                          .message('uiUpcomingTasks'),
                      value: '${tasks.length}',
                      detail: AppLocalizations.of(context)
                          .message('deepScheduledinthisgreenhouse469782'),
                      icon: Icons.event_note,
                    ),
                    _MetricCard(
                      label: AppLocalizations.of(context)
                          .message('uiLatestCropScan'),
                      value: latestScan.isEmpty
                          ? AppLocalizations.of(context)
                              .message('deepNotrecorded305cc3')
                          : AppLocalizations.of(context)
                              .message('deepSeenotea1609e'),
                      detail: latestScan.isEmpty
                          ? AppLocalizations.of(context)
                              .message('deepNogreenhousescanrecorded1818ac')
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
        title:
            Text(AppLocalizations.of(context).message('uiLogHarvestedYield')),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText:
                AppLocalizations.of(context).message('uiActualHarvestedWeight'),
            suffixText: 'kg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: () {
              final parsed = double.tryParse(controller.text.trim());
              Navigator.pop(
                context,
                parsed != null && parsed.isFinite && parsed > 0 ? parsed : null,
              );
            },
            child: Text(AppLocalizations.of(context).message('save')),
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
            AppLocalizations.of(context).message('uiScheduleGreenhouseTask'),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).message('uiTask'),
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
              child: Text(AppLocalizations.of(context).message('cancel')),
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
              child: Text(AppLocalizations.of(context).message('uiSchedule')),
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
                          .message('uiLocalPhotoPreviewUnavailable'),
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
                  AppLocalizations.of(context).message(
                    'uiBudgetEnteredLKR',
                    {'value0': _formatLkr(plan.budgetLkr)},
                  ),
                ),
                Text(
                  AppLocalizations.of(context).message(
                    'uiNoSupplierCostOrConstructionSuitabilityHasBeenInferred',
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
            Expanded(
              child: Text(AppLocalizations.of(context).catalogText(message)),
            ),
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).message('uiSync')),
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
                    AppLocalizations.of(context).message('uiCurrentCropCycle'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onStartCrop,
                  icon: const Icon(Icons.add),
                  label: Text(
                    crop == null
                        ? AppLocalizations.of(context).message('uiSelectCrop')
                        : AppLocalizations.of(context).message('uiChangeCrop'),
                  ),
                ),
              ],
            ),
            if (crop == null)
              Text(
                AppLocalizations.of(context)
                    .message('uiNoActiveCropHasBeenEntered'),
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
                AppLocalizations.of(context)
                    .message('uiOfPlannedDaysExpectedHarvest', {
                  'value0': (progress ?? 0).toStringAsFixed(0),
                  'value1': crop.durationDays,
                  'value2': MaterialLocalizations.of(context)
                      .formatMediumDate(crop.expectedHarvestAt),
                }),
              ),
              Text(
                AppLocalizations.of(context).message(
                  'uiCalendarEstimateFromTheGrowerEnteredPlantingDateAnd',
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
                          .message('uiLayoutIrrigation'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: onEditLayout,
                    child: Text(
                      AppLocalizations.of(context).message('recordsEdit'),
                    ),
                  ),
                ],
              ),
              Text(
                AppLocalizations.of(context)
                    .message('uiRowsPositionsPerRowTiersMPlantSpacingM', {
                  'value0': plan.layout.rows,
                  'value1': plan.layout.columns,
                  'value2': plan.layout.tiers,
                  'value3': plan.layout.plantSpacingMeters,
                  'value4': plan.layout.rowSpacingMeters,
                }),
              ),
              const SizedBox(height: 4),
              Text(
                AppLocalizations.of(context).message('uiMethod', {
                  'value0': AppLocalizations.of(context)
                      .inlineText(plan.irrigationMethod.label),
                }),
              ),
              Text(
                AppLocalizations.of(context).message(
                  'uiConfiguredLayoutValuesVerifyActualSiteAndCropSpacing',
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
            AppLocalizations.of(context).message('uiFarmLocationConditions'),
          ),
          subtitle: Text(
            AppLocalizations.of(context).message('uiClimateWater', {
              'value0': AppLocalizations.of(context)
                  .inlineText(plan.location.climateZone.label),
              'value1': AppLocalizations.of(context)
                  .inlineText(plan.location.waterSource.label),
              'value2': plan.location.latitude.toStringAsFixed(4),
              'value3': plan.location.longitude.toStringAsFixed(4),
            }),
          ),
          trailing: IconButton(
            tooltip: AppLocalizations.of(context).message('uiEditFarmLocation'),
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
                AppLocalizations.of(context).message('uiProductionActions'),
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ActionButton(
                    label:
                        AppLocalizations.of(context).message('uiLogWatering'),
                    icon: Icons.water_drop_outlined,
                    onPressed: onWater,
                  ),
                  _ActionButton(
                    label:
                        AppLocalizations.of(context).message('uiLogFertilizer'),
                    icon: Icons.grass,
                    onPressed: onFertilize,
                  ),
                  _ActionButton(
                    label: AppLocalizations.of(context).message('uiLogHarvest'),
                    icon: Icons.scale_outlined,
                    onPressed: onHarvest,
                  ),
                  _ActionButton(
                    label:
                        AppLocalizations.of(context).message('uiScheduleTask'),
                    icon: Icons.event_available,
                    onPressed: onTask,
                  ),
                  _ActionButton(
                    label:
                        AppLocalizations.of(context).message('uiScanDisease'),
                    icon: Icons.document_scanner_outlined,
                    onPressed: onScan,
                  ),
                  _ActionButton(
                    label: AppLocalizations.of(context)
                        .message('uiBillOfMaterialsb1fd14'),
                    icon: Icons.inventory_2_outlined,
                    onPressed: onMaterials,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)
                    .message('uiLogsAndTaskDatesAreGrowerEnteredAIScan'),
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
                AppLocalizations.of(context).message('uiUpcomingTasks'),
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
            AppLocalizations.of(context).message('uiCropHistory'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            AppLocalizations.of(context).message(
              'uiCompletedOrReplacedCycles',
              {'value0': crops.length},
            ),
          ),
          children: crops.isEmpty
              ? [
                  ListTile(
                    title: Text(
                      AppLocalizations.of(context)
                          .message('uiNoPreviousCropCyclesRecorded'),
                    ),
                  ),
                ]
              : [
                  for (final crop in crops.reversed)
                    ListTile(
                      title: Text(crop.name),
                      subtitle: Text(
                        AppLocalizations.of(context).message('uiPlannedDays', {
                          'value0': MaterialLocalizations.of(context)
                              .formatMediumDate(crop.plantedAt),
                          'value1': crop.durationDays,
                        }),
                      ),
                      trailing: crop.endedAt == null
                          ? null
                          : Text(
                              AppLocalizations.of(context).message('uiEnded', {
                                'value0': MaterialLocalizations.of(context)
                                    .formatShortDate(crop.endedAt!),
                              }),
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
          AppLocalizations.of(context).message('uiRecentFarmRecords'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          AppLocalizations.of(context)
              .message('uiRecords', {'value0': activities.length}),
        ),
        children: sorted.isEmpty
            ? [
                ListTile(
                  title: Text(
                    AppLocalizations.of(context)
                        .message('uiNoRecordsHaveBeenEntered'),
                  ),
                ),
              ]
            : [
                for (final activity in sorted.take(20))
                  ListTile(
                    leading: Icon(_activityIcon(activity.type)),
                    title: Text(
                      _activityTitle(AppLocalizations.of(context), activity),
                    ),
                    subtitle: Text(
                      '${MaterialLocalizations.of(context).formatMediumDate(activity.occurredAt)} · '
                      '${_activityDescription(AppLocalizations.of(context), activity)}',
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

String _activityTitle(AppLocalizations l10n, GreenhouseActivity activity) {
  if (activity.type == 'planting' &&
      activity.title.endsWith(' crop cycle started')) {
    return l10n.message('uiCropCycleStarted', {
      'value0': activity.title
          .substring(0, activity.title.length - ' crop cycle started'.length),
    });
  }
  // Task titles are entered by growers; disease titles can come from AI.
  return const ['watering', 'fertilizer', 'harvest'].contains(activity.type)
      ? l10n.catalogText(activity.title)
      : activity.title;
}

String _activityDescription(
  AppLocalizations l10n,
  GreenhouseActivity activity,
) {
  if (activity.type == 'planting') {
    final match = RegExp(
      r'^Planned duration: (\d+) days\. Planting date was selected by the grower\.$',
    ).firstMatch(activity.description);
    if (match != null) {
      return l10n.message(
        'uiPlannedDurationDaysPlantingDateWasSelectedByThe',
        {'value0': match[1]},
      );
    }
  }
  return l10n.catalogText(activity.description);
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
