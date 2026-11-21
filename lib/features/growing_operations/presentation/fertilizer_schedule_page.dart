import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

import '../../greenhouse_designer/data/greenhouse_plan_repository.dart';
import '../../greenhouse_designer/presentation/greenhouse_designer_module.dart';
import '../data/firestore_fertilizer_recipe_repository.dart';
import '../domain/fertilizer_feeding_entry.dart';
import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';
import '../domain/fertilizer_schedule_repository.dart';
import 'fertilizer_growth_stage_panel.dart';
import 'fertilizer_mix_calculator_page.dart';
import 'fertilizer_schedule_widgets.dart';

const _green = Color(0xFF07951A);

ThemeData _scheduleTheme(BuildContext context) => Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: _green,
            onPrimary: Colors.white,
            secondary: const Color(0xFF1B5E20),
          ),
    );

class FertilizerSchedulePage extends StatefulWidget {
  const FertilizerSchedulePage({
    required this.repository,
    this.initialCropId,
    this.recipeRepository,
    this.designerRepository,
    super.key,
  });
  final FertilizerScheduleRepository repository;
  final FertilizerRecipeRepository? recipeRepository;
  final GreenhousePlanRepository? designerRepository;
  final String? initialCropId;
  @override
  State<FertilizerSchedulePage> createState() => _FertilizerSchedulePageState();
}

class _FertilizerSchedulePageState extends State<FertilizerSchedulePage> {
  StreamSubscription<String?>? _auth;
  late Future<List<FeedingCrop>> _crops;
  late Stream<FeedingListing> _entries;
  String? _cropId;
  bool _active = true;
  bool _opening = false;
  final _busy = <String>{};
  final _deleting = <String, FertilizerFeedingEntry>{};
  final _retainedDeletes = <String, FertilizerFeedingEntry>{};
  final _deleted = <String>{};
  final _deleteErrors = <String>{};
  FeedingFilter _filter = FeedingFilter.all;
  String? _recentlySavedId;
  Timer? _clock;
  @override
  void initState() {
    super.initState();
    _active = widget.repository.isCurrentOwner;
    _cropId = widget.initialCropId;
    _reload();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted && _active) setState(() {});
    });
    _auth = widget.repository.authChanges.listen((uid) {
      if (uid != widget.repository.ownerUid && mounted) {
        final route = ModalRoute.of(context);
        Navigator.of(context).popUntil((r) => r == route || r.isFirst);
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        setState(() {
          _active = false;
          _cropId = null;
          _busy.clear();
          _deleting.clear();
          _retainedDeletes.clear();
          _deleted.clear();
          _deleteErrors.clear();
          _recentlySavedId = null;
        });
      }
    });
  }

  void _reload() {
    if (!_active) return;
    _crops = widget.repository.loadCrops();
    _entries = widget.repository.watch();
  }

  @override
  void dispose() {
    _clock?.cancel();
    _auth?.cancel();
    super.dispose();
  }

  bool get _valid => mounted && _active && widget.repository.isCurrentOwner;

  Future<void> _openDesigner({bool createNew = false}) async {
    if (_opening) return;
    if (!_valid) {
      if (mounted) _planMessage('Sign in to create a crop plan.');
      return;
    }
    setState(() => _opening = true);
    try {
      final result = await Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (routeContext) => Scaffold(
            appBar: AppBar(
              title: Text(
                AppLocalizations.of(context).message('dashboardDesigner'),
              ),
              leading: IconButton(
                tooltip:
                    AppLocalizations.of(context).message('uiReturnToSchedule'),
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            body: GreenhouseDesignerModule(
              ownerUid: widget.repository.ownerUid,
              repository: widget.designerRepository,
              openCreateFlow: createNew,
              onPlanSaved: createNew
                  ? (plan) => Navigator.of(routeContext).pop(plan.id)
                  : null,
            ),
          ),
        ),
      );
      if (!_valid) return;
      if (!createNew) {
        setState(_reload);
        return;
      }
      if (result == null) return;
      final crops = await widget.repository.loadCrops();
      if (!_valid) return;
      final crop = crops
          .where(
            (crop) =>
                crop.source == 'greenhousePlans' &&
                crop.id.startsWith('$result:'),
          )
          .firstOrNull;
      setState(() {
        // Keep the existing feeding StreamBuilder mounted during a plan-only refresh.
        _crops = SynchronousFuture(crops);
        if (crop != null) _cropId = crop.id;
      });
      if (crop != null) {
        _planMessage('Crop plan saved and selected.');
      } else {
        final plans =
            await (widget.designerRepository ?? GreenhousePlanRepository())
                .loadPlans(widget.repository.ownerUid);
        if (!_valid) return;
        final plan = plans.plans.where((plan) => plan.id == result).firstOrNull;
        _planMessage(
          plan != null &&
                  (plan.activeCrop == null || plan.activeCrop!.endedAt != null)
              ? 'No cloud-saved active crops yet. Save a plan with an active crop in Designer, then return. Device-only plans must finish cloud sync first.'
              : "Plan saved. Pull to refresh if it isn't listed yet",
        );
      }
    } on Object {
      if (_valid) {
        _planMessage(
          'Could not open or reload crop plans. Check your connection and retry.',
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  void _planMessage(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).catalogText(message)),
      ),
    );

  String _cropLoadError(Object? error) {
    if (error is FormatException) {
      return 'Saved crop data could not be read. The plan format or ownership is invalid.';
    }
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return 'Permission denied while loading crop plans.';
      }
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        return 'Crop plans could not be loaded. Check your connection and retry.';
      }
    }
    return 'Crop plans could not be loaded. A connection is required.';
  }

  Future<void> _edit(
    List<FeedingCrop> crops, {
    FertilizerFeedingEntry? entry,
  }) async {
    if (!_valid || _opening) {
      if (kDebugMode) {
        debugPrint(
          '[FertilizerSchedule] open-form ignored account-valid=$_valid route-pending=$_opening',
        );
      }
      return;
    }
    if (kDebugMode) debugPrint('[FertilizerSchedule] open-form');
    _opening = true;
    final saved = await Navigator.of(context).push<FertilizerFeedingEntry>(
      MaterialPageRoute<FertilizerFeedingEntry>(
        builder: (_) => _FeedingForm(
          repository: widget.repository,
          crops: crops,
          cropId: entry?.cropId ?? _cropId,
          entry: entry,
        ),
      ),
    );
    _opening = false;
    if (saved != null && mounted && _valid) {
      setState(() {
        _cropId = saved.cropId;
        _filter = FeedingFilter.all;
        _recentlySavedId = saved.id;
        _reload();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiFeedingSavedShowingAllStatusesForItsCropPlan'),
          ),
        ),
      );
    }
  }

  Future<void> _transition(
    FertilizerFeedingEntry entry,
    FeedingStatus status,
  ) async {
    if (!_valid || _busy.contains(entry.id)) return;
    setState(() => _busy.add(entry.id));
    final verb =
        status == FeedingStatus.completed ? 'Complete' : 'Cancel feeding';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: _scheduleTheme(context),
        child: AlertDialog(
          title: Text(AppLocalizations.of(context).inlineText('$verb?')),
          content: Text(
            AppLocalizations.of(context).inlineText(
                  '${entry.product.displayName}\n${DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_jm().format(entry.scheduledAt.toLocal())}\n',
                ) +
                AppLocalizations.of(context)
                    .message('uiThisIsAnExplicitScheduleStatusChangeItDoes'),
          ),
          actions: [
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context).message('uiGoBack')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(verb),
            ),
          ],
        ),
      ),
    );
    if ((confirmed ?? false) && _valid) {
      try {
        await widget.repository.save(entry.transitionTo(status));
      } on Object {
        if (mounted && _valid) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).message(
                  'uiChangeWasNotConfirmedCheckYourConnectionAndRetry',
                ),
              ),
              action: SnackBarAction(
                label: AppLocalizations.of(context).message('retry'),
                onPressed: () => _transition(entry, status),
              ),
            ),
          );
        }
      }
    }
    if (mounted) setState(() => _busy.remove(entry.id));
  }

  Future<void> _delete(FertilizerFeedingEntry entry, String cropName) async {
    if (!_valid || _busy.contains(entry.id)) return;
    setState(() => _busy.add(entry.id));
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiDeleteFeeding')),
        scrollable: true,
        content: Text(
          AppLocalizations.of(context).inlineText(
                '$cropName\n${entry.product.displayName}\n${DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_jm().format(entry.scheduledAt.toLocal())}\n\n',
              ) +
              AppLocalizations.of(context).message(
                'uiThisScheduleRecordWillBePermanentlyDeletedYourCrop',
              ),
        ),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GreenPlanPopupTheme.destructiveSurface,
              foregroundColor: GreenPlanPopupTheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).message('delete')),
          ),
        ],
      ),
    );
    if ((confirmed ?? false) && _valid) {
      setState(() {
        _deleting[entry.id] = entry;
        _retainedDeletes[entry.id] = entry;
        _deleteErrors.remove(entry.id);
      });
      try {
        await widget.repository.delete(entry.id);
        if (mounted && _valid) {
          setState(() {
            _deleted.add(entry.id);
            _retainedDeletes.remove(entry.id);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).message('uiFeedingDeleted'),
              ),
            ),
          );
        }
      } on Object {
        if (_valid) setState(() => _deleteErrors.add(entry.id));
      } finally {
        if (mounted) setState(() => _deleting.remove(entry.id));
      }
    }
    if (mounted) setState(() => _busy.remove(entry.id));
  }

  @override
  Widget build(BuildContext context) => Theme(
        data: _scheduleTheme(context),
        child: Scaffold(
          backgroundColor: const Color(0xFFF7F9F8),
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context).message('uiFertilizerSchedule'),
              maxLines: 2,
            ),
            toolbarHeight: 56 * MediaQuery.textScalerOf(context).scale(1),
            backgroundColor: _green,
            foregroundColor: Colors.white,
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: !_active
                  ? Center(
                      child: Text(
                        AppLocalizations.of(context).message(
                          'uiYourAccountChangedReturnHomeToReopenYourSchedule',
                        ),
                      ),
                    )
                  : FutureBuilder<List<FeedingCrop>>(
                      future: _crops,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return Center(
                            child: CircularProgressIndicator(
                              semanticsLabel: AppLocalizations.of(context)
                                  .message('uiRefreshingCropPlans'),
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          return _error(
                            _cropLoadError(snapshot.error),
                            () => setState(_reload),
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final crops = snapshot.data!;
                        final selected =
                            crops.any((c) => c.id == _cropId) ? _cropId : null;
                        final selectedCrop = selected == null
                            ? null
                            : crops.where((c) => c.id == selected).firstOrNull;
                        return StreamBuilder<FeedingListing>(
                          stream: _entries,
                          builder: (context, data) {
                            final now = DateTime.now();
                            final combined = {
                              ..._retainedDeletes,
                              for (final e in data.data?.entries ??
                                  <FertilizerFeedingEntry>[])
                                e.id: e,
                              ..._deleting,
                            };
                            final entries = combined.values
                                .where(
                                  (e) =>
                                      !_deleted.contains(e.id) &&
                                      (selected == null ||
                                          e.cropId == selected) &&
                                      _filter.matches(e, now),
                                )
                                .toList()
                              ..sort(
                                (a, b) {
                                  if (a.id == _recentlySavedId &&
                                      b.id != _recentlySavedId) {
                                    return -1;
                                  }
                                  if (b.id == _recentlySavedId &&
                                      a.id != _recentlySavedId) {
                                    return 1;
                                  }
                                  return a.scheduledAt.compareTo(b.scheduledAt);
                                },
                              );
                            return ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                Text(
                                  AppLocalizations.of(context)
                                      .message('uiPlanYourNextFeeding'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF1B5E20),
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppLocalizations.of(context).message(
                                    'uiKeepYourCropFeedingsInOnePlaceUseQuantities',
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppLocalizations.of(context).message(
                                    'uiTimesShownInYourDeviceSLocalTime',
                                  ),
                                ),
                                SchedulePanel(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      DropdownButtonFormField<String>(
                                        key: ValueKey(selected),
                                        initialValue: selected,
                                        isExpanded: true,
                                        decoration: InputDecoration(
                                          labelText:
                                              AppLocalizations.of(context)
                                                  .message('uiCropPlanfc3c2d'),
                                          border: const OutlineInputBorder(),
                                        ),
                                        items: [
                                          DropdownMenuItem<String>(
                                            child: Text(
                                              AppLocalizations.of(context)
                                                  .message('uiAllCropPlans'),
                                            ),
                                          ),
                                          ...crops.map(
                                            (c) => DropdownMenuItem(
                                              value: c.id,
                                              child: Text(
                                                c.name,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ],
                                        onChanged: (id) => setState(() {
                                          _cropId = id;
                                          _recentlySavedId = null;
                                        }),
                                      ),
                                      const SizedBox(height: 16),
                                      Wrap(
                                        spacing: 12,
                                        runSpacing: 8,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          FilledButton.icon(
                                            onPressed: _opening
                                                ? null
                                                : () => _openDesigner(
                                                      createNew: true,
                                                    ),
                                            icon: const Icon(Icons.add),
                                            label: Text(
                                              AppLocalizations.of(context)
                                                  .message('uiNewCropPlan'),
                                            ),
                                          ),
                                          FilledButton.icon(
                                            onPressed: crops.isEmpty
                                                ? null
                                                : () => _edit(crops),
                                            icon: const Icon(Icons.add),
                                            label: Text(
                                              AppLocalizations.of(context)
                                                  .message('uiAddFeeding'),
                                            ),
                                          ),
                                          Tooltip(
                                            message: AppLocalizations.of(
                                              context,
                                            ).message(
                                              'uiRefreshPlansAndEntries',
                                            ),
                                            child: TextButton.icon(
                                              onPressed: () => setState(() {
                                                _recentlySavedId = null;
                                                _reload();
                                              }),
                                              icon: const Icon(
                                                Icons.refresh,
                                              ),
                                              label: Text(
                                                AppLocalizations.of(context)
                                                    .message('uiRefresh'),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (crops.isEmpty) ...[
                                        const SizedBox(height: 12),
                                        Text(
                                          AppLocalizations.of(context).message(
                                            'uiNoCloudSavedActiveCropsYetSaveAPlan',
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: TextButton.icon(
                                            onPressed: _openDesigner,
                                            icon: const Icon(
                                              Icons.agriculture_outlined,
                                            ),
                                            label: Text(
                                              AppLocalizations.of(context)
                                                  .message('fcCreatePlan'),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (selectedCrop != null &&
                                    selectedCrop.hasGrowthCycle) ...[
                                  const SizedBox(height: 8),
                                  FertilizerGrowthStagePanel(
                                    crop: selectedCrop,
                                    now: now,
                                  ),
                                ],
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final filter in FeedingFilter.values)
                                      ChoiceChip(
                                        label: Text(
                                          AppLocalizations.of(context)
                                              .inlineText(filter.label),
                                        ),
                                        selected: _filter == filter,
                                        onSelected: (_) => setState(
                                          () {
                                            _filter = filter;
                                            _recentlySavedId = null;
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (data.hasError) ...[
                                  _error(
                                    AppLocalizations.of(context)
                                        .message('uiScheduleCouldNotBeLoaded'),
                                    () => setState(_reload),
                                  ),
                                  ...entries
                                      .where(
                                        (e) =>
                                            _retainedDeletes.containsKey(e.id),
                                      )
                                      .map((e) => _card(e, crops)),
                                ] else if (!data.hasData)
                                  Center(
                                    child: CircularProgressIndicator(
                                      semanticsLabel:
                                          AppLocalizations.of(context)
                                              .message('uiLoadingFeedings'),
                                    ),
                                  )
                                else ...[
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    child: Text(
                                      entries.length ==
                                              combined.keys
                                                  .where(
                                                    (id) =>
                                                        !_deleted.contains(id),
                                                  )
                                                  .length
                                          ? AppLocalizations.of(context)
                                              .feedingCount(entries.length)
                                          : AppLocalizations.of(context)
                                              .message('uiOfFeedings', {
                                              'value0': entries.length,
                                              'value1': combined.keys
                                                  .where(
                                                    (id) =>
                                                        !_deleted.contains(id),
                                                  )
                                                  .length,
                                            }),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  if (_recentlySavedId != null &&
                                      entries
                                          .any((e) => e.id == _recentlySavedId))
                                    Text(
                                      AppLocalizations.of(context)
                                          .message('uiJustSavedIsShownFirst'),
                                    ),
                                  if (data.data!.fromCache)
                                    SchedulePanel(
                                      child: Text(
                                        AppLocalizations.of(context).message(
                                          'uiCachedScheduleMayNotReflectCurrentCloudDataChanges',
                                        ),
                                      ),
                                    ),
                                  if (data.data!.hasPendingWrites)
                                    Text(
                                      AppLocalizations.of(context).message(
                                        'uiPendingChangesNotYetConfirmedByTheServer',
                                      ),
                                    ),
                                  if (entries.isEmpty)
                                    SchedulePanel(
                                      child: Column(
                                        children: [
                                          const Icon(
                                            Icons.event_note_outlined,
                                            size: 32,
                                            color: _green,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            AppLocalizations.of(context)
                                                .message(
                                              'uiNoFeedingEntriesForThisSelection',
                                            ),
                                          ),
                                          Text(
                                            AppLocalizations.of(context)
                                                .message(
                                              'uiChooseAnotherFilterOrAddYourNextFeeding',
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ...entries.map(
                                    (entry) => _card(
                                      entry,
                                      crops,
                                      pending: data.data!.hasPendingWrites,
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        ),
      );

  Widget _error(
    String message,
    VoidCallback retry, {
    String action = 'Retry',
  }) =>
      SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppLocalizations.of(context).catalogText(message)),
              const SizedBox(height: 12),
              TextButton(onPressed: retry, child: Text(action)),
            ],
          ),
        ),
      );

  Widget _card(
    FertilizerFeedingEntry entry,
    List<FeedingCrop> crops, {
    bool pending = false,
  }) {
    final matches = crops
        .where((c) => c.id == entry.cropId && c.source == entry.cropSource);
    final available = matches.isNotEmpty;
    final name = available
        ? matches.first.name
        : AppLocalizations.of(context).message('deepCropplanunavailable0e344f');
    final busy = _busy.contains(entry.id) || pending;
    final deleting = _deleting.containsKey(entry.id);
    return SchedulePanel(
      key: ValueKey('feeding-${entry.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (entry.id == _recentlySavedId)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                AppLocalizations.of(context).message('uiJustSaved'),
                style:
                    const TextStyle(color: _green, fontWeight: FontWeight.w700),
              ),
            ),
          FeedingStatusLabel(label: entry.labelAt(DateTime.now())),
          const SizedBox(height: 12),
          Text(
            entry.product.displayName,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(name, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(
            DateFormat.yMMMd(Localizations.localeOf(context).languageCode)
                .add_jm()
                .format(entry.scheduledAt.toLocal()),
          ),
          const Divider(height: 28),
          FeedingBatchSummary(calculation: entry.calculation),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              AppLocalizations.of(context).message('uiMixAndTimeDetails'),
            ),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).message('uiPlantsMlPlantGLLTank', {
                  'value0': entry.parameters.plantCount,
                  'value1': feedingNumber(entry.parameters.waterPerPlantMl),
                  'value2': feedingNumber(
                    entry.parameters.concentrationGramsPerLitre,
                  ),
                  'value3': feedingNumber(entry.parameters.tankCapacityLitres),
                }),
              ),
              FeedingTimeDetails(
                date: entry.scheduledAt,
                offset: entry.utcOffsetMinutes,
              ),
            ],
          ),
          if (entry.notes.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).message('notes'),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Text(
                    entry.notes,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Material(
                    color: Colors.transparent,
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: Text(
                        AppLocalizations.of(context).message('uiReadFullNotes'),
                      ),
                      children: [SelectableText(entry.notes)],
                    ),
                  ),
                ],
              ),
            ),
          if (busy) ...[
            Text(
              deleting
                  ? AppLocalizations.of(context).message('uiDeletingFeeding')
                  : AppLocalizations.of(context)
                      .message('uiWaitingForConfirmation'),
            ),
            LinearProgressIndicator(
              semanticsLabel: deleting
                  ? AppLocalizations.of(context).message(
                      'uiDeletingFeedingWaitingForServerAcknowledgement',
                    )
                  : AppLocalizations.of(context)
                      .message('uiWaitingForServerAcknowledgement'),
            ),
            const SizedBox(height: 8),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () {
                        if (!_valid) return;
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => FertilizerMixCalculatorPage(
                              initialValues: entry.parameters,
                              initialProduct: entry.product,
                              recipeRepository: widget.recipeRepository ??
                                  FirestoreFertilizerRecipeRepository(
                                    ownerUid: widget.repository.ownerUid,
                                  ),
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.science_outlined),
                label: Text(
                  AppLocalizations.of(context).message('uiOpenMixCalculator'),
                ),
              ),
              if (entry.status == FeedingStatus.scheduled) ...[
                TextButton(
                  onPressed: busy || !available
                      ? null
                      : () => _edit(crops, entry: entry),
                  child: Text(
                    AppLocalizations.of(context).message('uiEditFeeding'),
                  ),
                ),
                TextButton(
                  onPressed: busy || !available
                      ? null
                      : () => _transition(entry, FeedingStatus.cancelled),
                  child: Text(
                    AppLocalizations.of(context).message('uiCancelFeeding'),
                  ),
                ),
                FilledButton(
                  onPressed: busy || !available
                      ? null
                      : () => _transition(entry, FeedingStatus.completed),
                  child:
                      Text(AppLocalizations.of(context).message('fcComplete')),
                ),
              ],
            ],
          ),
          const Divider(height: 24),
          if (_deleteErrors.contains(entry.id))
            Semantics(
              liveRegion: true,
              child: Text(
                AppLocalizations.of(context).message(
                  'uiDeletionWasNotConfirmedCheckYourConnectionAndRetry',
                ),
              ),
            ),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: busy ? null : () => _delete(entry, name),
            icon: const Icon(Icons.delete_outline),
            label: Text(
              _deleteErrors.contains(entry.id)
                  ? AppLocalizations.of(context).message('uiRetryDeleteFeeding')
                  : AppLocalizations.of(context)
                      .message('uiDeleteFeedingf30754'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedingForm extends StatefulWidget {
  const _FeedingForm({
    required this.repository,
    required this.crops,
    this.cropId,
    this.entry,
  });
  final FertilizerScheduleRepository repository;
  final List<FeedingCrop> crops;
  final String? cropId;
  final FertilizerFeedingEntry? entry;
  @override
  State<_FeedingForm> createState() => _FeedingFormState();
}

class _FeedingFormState extends State<_FeedingForm> {
  final _form = GlobalKey<FormState>();
  late final _fieldKeys =
      List.generate(5, (_) => GlobalKey<FormFieldState<String>>());
  String? _validationError;
  late final List<TextEditingController> _fields;
  late String _crop;
  late FertilizerProduct _product;
  DateTime? _date;
  int? _utcOffsetMinutes;
  bool _saving = false;
  bool _confirming = false;
  String? _error;
  late final String _id;
  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _id = e?.id ?? widget.repository.newId();
    _crop = widget.crops.any((c) => c.id == widget.cropId)
        ? widget.cropId!
        : widget.crops.first.id;
    _product = e?.product ?? FertilizerProduct.npk202020;
    _date = e?.scheduledAt.toLocal();
    _utcOffsetMinutes = e?.utcOffsetMinutes;
    final p = e?.parameters;
    _fields = [
      p?.plantCount.toString() ?? '',
      p?.waterPerPlantMl.toString() ?? '',
      p?.concentrationGramsPerLitre.toString() ?? '',
      p?.tankCapacityLitres.toString() ?? '',
      e?.notes ?? '',
    ].map((text) => TextEditingController(text: text)).toList();
  }

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    if (kDebugMode) debugPrint('[FertilizerSchedule] date-picker opened');
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) {
      if (kDebugMode) {
        debugPrint('[FertilizerSchedule] date-picker cancelled or form closed');
      }
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date ?? now),
    );
    if (time == null || !mounted) {
      if (kDebugMode) {
        debugPrint('[FertilizerSchedule] time-picker cancelled or form closed');
      }
      return;
    }
    setState(() {
      _date = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _utcOffsetMinutes = _date!.timeZoneOffset.inMinutes;
    });
    if (kDebugMode) debugPrint('[FertilizerSchedule] date-and-time selected');
  }

  Future<void> _save() async {
    if (kDebugMode) {
      debugPrint(
        '[FertilizerSchedule] Save tapped saving=$_saving confirmation-pending=$_confirming',
      );
    }
    if (_saving || _confirming) {
      if (kDebugMode) debugPrint('[FertilizerSchedule] duplicate Save ignored');
      return;
    }
    if (!widget.repository.isCurrentOwner) {
      setState(
        () => _error = AppLocalizations.of(context)
            .message('uiYourAccountChangedReturnToScheduleAndSignIn'),
      );
      return;
    }
    if (!_form.currentState!.validate()) {
      final invalid = List.generate(5, (i) => i)
          .where((i) => _fieldKeys[i].currentState?.hasError ?? false)
          .toList();
      setState(
        () => _validationError = AppLocalizations.of(context)
            .message('uiCheckTheHighlightedFieldsBeforeSaving'),
      );
      if (kDebugMode) {
        const labels = [
          'plant-count',
          'water-per-plant',
          'concentration',
          'tank-capacity',
          'notes',
        ];
        debugPrint(
          '[FertilizerSchedule] form validation failed fields=${invalid.map((i) => labels[i]).join(',')}',
        );
      }
      if (invalid.isNotEmpty &&
          _fieldKeys[invalid.first].currentContext != null) {
        await Scrollable.ensureVisible(
          _fieldKeys[invalid.first].currentContext!,
          duration: const Duration(milliseconds: 200),
          alignment: 0.2,
        );
      }
      return;
    }
    setState(() => _validationError = null);
    if (_date == null) {
      if (kDebugMode) {
        debugPrint('[FertilizerSchedule] save stopped: date-and-time missing');
      }
      setState(
        () => _error = AppLocalizations.of(context)
            .message('uiChooseAScheduledDateAndTime'),
      );
      return;
    }
    _confirming = true;
    if (kDebugMode) debugPrint('[FertilizerSchedule] save confirmation opened');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: _scheduleTheme(context),
        child: AlertDialog(
          title: Text(
            AppLocalizations.of(context).message('uiConfirmScheduledTime'),
          ),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat.yMMMd(Localizations.localeOf(context).languageCode)
                    .add_jm()
                    .format(_date!),
              ),
              Text(
                AppLocalizations.of(context)
                    .message('uiTimesShownInYourDeviceSLocalTime'),
              ),
              FeedingTimeDetails(date: _date!, offset: _utcOffsetMinutes!),
            ],
          ),
          actions: [
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context).message('uiGoBack')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                AppLocalizations.of(context).message('uiConfirmDateAndSave'),
              ),
            ),
          ],
        ),
      ),
    );
    _confirming = false;
    if (!mounted || !widget.repository.isCurrentOwner || confirmed != true) {
      if (kDebugMode) {
        debugPrint(
          '[FertilizerSchedule] save confirmation cancelled or account/form changed',
        );
      }
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final entry = FertilizerFeedingEntry(
        id: _id,
        cropId: _crop,
        cropSource: widget.entry?.cropSource ??
            widget.crops.firstWhere((c) => c.id == _crop).source,
        product: _product,
        parameters: FertilizerMixParameters(
          plantCount: int.parse(_fields[0].text.trim()),
          waterPerPlantMl: double.parse(_fields[1].text.trim()),
          concentrationGramsPerLitre: double.parse(_fields[2].text.trim()),
          tankCapacityLitres: double.parse(_fields[3].text.trim()),
        ),
        scheduledAt: _date!.toUtc(),
        utcOffsetMinutes: _utcOffsetMinutes!,
        notes: _fields[4].text.trim(),
      );
      await widget.repository.save(
        entry,
        create: widget.entry == null,
      );
      if (mounted && widget.repository.isCurrentOwner) {
        Navigator.pop(context, entry);
      }
    } on Object catch (error) {
      if (kDebugMode) {
        final code = error is FirebaseException
            ? error.code
            : error.runtimeType.toString();
        debugPrint('[FertilizerSchedule] form save failed code=$code');
      }
      if (mounted && widget.repository.isCurrentOwner) {
        setState(() => _error = _saveError(error));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _saveError(Object error) {
    if (error is FirebaseException) {
      final code = error.code;
      if (code == 'permission-denied') {
        return AppLocalizations.of(context)
            .message('deepSavewasnotconfirmedpermissiondenied33279d');
      }
      if (code == 'unauthenticated') {
        return AppLocalizations.of(context)
            .message('deepSavewasnotconfirmedunauthenticatedsign862b7f');
      }
      return AppLocalizations.of(context)
          .message('deepSavewasnotconfirmedvaluecheck6107d1', {'value0': code});
    }
    if (error is TimeoutException) {
      return AppLocalizations.of(context)
          .message('deepSavewasnotconfirmedtimeoutthe353025');
    }
    if (error is FormatException) {
      return AppLocalizations.of(context)
          .message('deepSavewasnotconfirmedsavedcropbf6cbb');
    }
    if (error is StateError && error.message == 'Invalid new entry.') {
      return AppLocalizations.of(context)
          .message('deepSavewasnotconfirmedthisfeeding8197e1');
    }
    if (error is StateError && error.message.contains('crop')) {
      return AppLocalizations.of(context)
          .message('deepSavewasnotconfirmedthecrop7c81ec');
    }
    return AppLocalizations.of(context)
        .message('deepSavewasnotconfirmedcheckyour462e42');
  }

  Widget _quantity(int i) => TextFormField(
        key: _fieldKeys[i],
        controller: _fields[i],
        enabled: !_saving,
        keyboardType: TextInputType.numberWithOptions(decimal: i != 0),
        decoration: InputDecoration(
          labelText: [
            AppLocalizations.of(context).message('uiPlantCount'),
            AppLocalizations.of(context).message('uiWaterPerPlantMl'),
            AppLocalizations.of(context).message('uiConcentrationGL'),
            AppLocalizations.of(context).message('uiTankCapacityL'),
          ][i],
          floatingLabelBehavior: FloatingLabelBehavior.always,
          suffixText: AppLocalizations.of(context)
              .catalogText(['plants', 'ml', 'g/L', 'L'][i]),
          helperText: [
            AppLocalizations.of(context).message('uiNumberOfPlantsToFeed'),
            AppLocalizations.of(context).message('uiWaterForEachPlant'),
            AppLocalizations.of(context)
                .message('uiFromYourPlanOrProductLabel'),
            AppLocalizations.of(context).message('uiUsableVolumePerTankFill'),
          ][i],
          helperMaxLines: 3,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (i == 0) {
            return AppLocalizations.of(context)
                .validationText(FertilizerMixValidator.plantCount(value));
          }
          final error = AppLocalizations.of(context).validationText(
            FertilizerMixValidator.positiveDecimal(
              value,
              fieldName: AppLocalizations.of(context).message('uiQuantity'),
            ),
          );
          if (error != null) return error;
          final v = double.parse(value!.trim());
          return i == 2 && (v < 0.5 || v > 4)
              ? AppLocalizations.of(context)
                  .message('uiEnterAConcentrationFromToGL')
              : null;
        },
      );

  Widget _section(String title, IconData icon, List<Widget> children) =>
      SchedulePanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: _green),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Theme(
        data: _scheduleTheme(context),
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              widget.entry == null
                  ? AppLocalizations.of(context).message('uiAddFeeding')
                  : AppLocalizations.of(context).message('uiEditFeeding'),
            ),
            toolbarHeight: 56 * MediaQuery.textScalerOf(context).scale(1),
            backgroundColor: _green,
            foregroundColor: Colors.white,
          ),
          backgroundColor: const Color(0xFFF7F9F8),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Keep every field mounted so validation also covers fields
                    // above the viewport after scrolling to Save.
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          AppLocalizations.of(context).message(
                            'uiPlanAFeedingUsingQuantitiesFromYourApprovedPlan',
                          ),
                        ),
                        const SizedBox(height: 8),
                        _section(
                            AppLocalizations.of(context)
                                .message('uiCropAndFertilizer'),
                            Icons.eco_outlined,
                            [
                              DropdownButtonFormField<String>(
                                initialValue: _crop,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: AppLocalizations.of(context)
                                      .message('uiCropPlanfc3c2d'),
                                  border: const OutlineInputBorder(),
                                ),
                                items: widget.crops
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c.id,
                                        child: Text(
                                          c.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: _saving || widget.entry != null
                                    ? null
                                    : (v) => setState(() => _crop = v!),
                              ),
                              const SizedBox(height: 20),
                              DropdownButtonFormField<FertilizerProduct>(
                                initialValue: _product,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: AppLocalizations.of(context)
                                      .message('uiFertilizerProduct'),
                                  border: const OutlineInputBorder(),
                                ),
                                items: FertilizerProduct.values
                                    .map(
                                      (p) => DropdownMenuItem(
                                        value: p,
                                        child: Text(
                                          p.displayName,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: _saving
                                    ? null
                                    : (v) => setState(() => _product = v!),
                              ),
                            ]),
                        _section(
                            AppLocalizations.of(context).message('uiSchedule'),
                            Icons.event_outlined, [
                          Text(
                            AppLocalizations.of(context)
                                .message('uiTimesShownInYourDeviceSLocalTime'),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _saving ? null : _pickDate,
                            icon: const Icon(Icons.calendar_month),
                            label: Text(
                              _date == null
                                  ? AppLocalizations.of(context)
                                      .message('uiChooseDateAndTime')
                                  : DateFormat.yMMMd(
                                      Localizations.localeOf(context)
                                          .languageCode,
                                    ).add_jm().format(_date!),
                            ),
                          ),
                          if (_date != null)
                            FeedingTimeDetails(
                              date: _date!,
                              offset: _utcOffsetMinutes!,
                            ),
                        ]),
                        _section(
                            AppLocalizations.of(context)
                                .message('uiMixQuantities'),
                            Icons.science_outlined,
                            [
                              Text(
                                AppLocalizations.of(context).message(
                                  'uiEnterYourOwnQuantitiesNoFertilizerDoseIsRecommended',
                                ),
                              ),
                              const SizedBox(height: 20),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final columns = constraints.maxWidth >= 600 &&
                                          MediaQuery.textScalerOf(context)
                                                  .scale(1) <=
                                              1.3
                                      ? 2
                                      : 1;
                                  return Wrap(
                                    spacing: 16,
                                    runSpacing: 20,
                                    children: [
                                      for (var i = 0; i < 4; i++)
                                        SizedBox(
                                          width: (constraints.maxWidth -
                                                  (columns - 1) * 16) /
                                              columns,
                                          child: _quantity(i),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ]),
                        _section(AppLocalizations.of(context).message('notes'),
                            Icons.notes_outlined, [
                          TextFormField(
                            key: _fieldKeys[4],
                            controller: _fields[4],
                            enabled: !_saving,
                            maxLength: 2000,
                            minLines: 2,
                            maxLines: 5,
                            decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)
                                  .message('fertilizerInventoryNotes'),
                              helperText: AppLocalizations.of(context).message(
                                'uiAnythingYouWantToRememberForThisFeeding',
                              ),
                              helperMaxLines: 3,
                              border: const OutlineInputBorder(),
                            ),
                            validator: (value) => (value?.length ?? 0) > 2000
                                ? AppLocalizations.of(context)
                                    .message('uiUseAtMostCharacters')
                                : null,
                          ),
                        ]),
                        if (_validationError != null)
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _validationError!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                _error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          ),
                        if (_saving)
                          LinearProgressIndicator(
                            semanticsLabel: AppLocalizations.of(context)
                                .message('uiWaitingForServerAcknowledgement'),
                          ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: _saving ? null : _save,
                              icon: const Icon(Icons.check),
                              label: Text(
                                _saving
                                    ? AppLocalizations.of(context).message(
                                        'uiWaitingForCloudConfirmation',
                                      )
                                    : _error == null
                                        ? AppLocalizations.of(context)
                                            .message('uiSaveFeeding')
                                        : AppLocalizations.of(context)
                                            .message('uiRetrySave'),
                              ),
                            ),
                            TextButton(
                              onPressed: _saving
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: Text(
                                AppLocalizations.of(context).message('cancel'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(context).message(
                            'uiAConnectionIsRequiredToConfirmChangesSavingDoes',
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
