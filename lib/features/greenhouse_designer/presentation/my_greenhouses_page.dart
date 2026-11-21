import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_collection.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_estimates.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_designer_module.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'designer_style.dart';

class MyGreenhousesPage extends StatefulWidget {
  const MyGreenhousesPage({
    required this.ownerUid,
    this.repository,
    super.key,
  });

  MyGreenhousesPage.forOwner(
    String? ownerUid, {
    GreenhousePlanRepository? repository,
  }) : this(
          key: ValueKey<String?>(ownerUid),
          ownerUid: ownerUid,
          repository: repository,
        );

  final String? ownerUid;
  final GreenhousePlanRepository? repository;

  @override
  State<MyGreenhousesPage> createState() => _MyGreenhousesPageState();
}

// Lifecycle (Draft/Completed) and crop activity (Growing/Planned) are
// independent dimensions. Keep both available without relying on a particular
// GreenhouseCollection filter enum version during the merge.
enum _MyGreenhousesViewFilter { all, drafts, completed, growing, planned }

class _MyGreenhousesPageState extends State<MyGreenhousesPage> {
  late GreenhousePlanRepository _repository;
  final _searchController = TextEditingController();
  List<GreenhousePlan> _plans = const [];
  Set<String> _pendingSyncPlanIds = const {};
  _MyGreenhousesViewFilter _filter = _MyGreenhousesViewFilter.all;
  bool _isLoading = true;
  bool _isSyncing = false;
  String? _loadError;
  String? _syncWarning;
  int _loadRequest = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? GreenhousePlanRepository();
    _searchController.addListener(_onSearchChanged);
    _loadPlans();
  }

  @override
  void didUpdateWidget(covariant MyGreenhousesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ownerUid != widget.ownerUid ||
        oldWidget.repository != widget.repository) {
      _repository = widget.repository ?? GreenhousePlanRepository();
      _plans = const [];
      _pendingSyncPlanIds = const {};
      _syncWarning = null;
      _isSyncing = false;
      _filter = _MyGreenhousesViewFilter.all;
      _loadPlans();
    }
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadPlans() async {
    final request = ++_loadRequest;
    final ownerUid = widget.ownerUid;
    if (ownerUid == null || ownerUid.isEmpty) {
      setState(() {
        _isLoading = false;
        _loadError = null;
        _syncWarning = null;
        _plans = const [];
        _pendingSyncPlanIds = const {};
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final result = await _repository.loadPlans(ownerUid);
      if (!_isCurrentLoad(request)) return;
      setState(() {
        _plans = result.plans;
        _pendingSyncPlanIds = result.pendingSyncPlanIds;
        _isLoading = false;
        _syncWarning = result.errorCode == null
            ? null
            : result.plans.isEmpty
                ? null
                : AppLocalizations.of(context).message(
                    'uiCloudDataIsUnavailableShowingSavedDeviceData',
                    {'value0': result.errorCode},
                  );
        _loadError = result.errorCode != null && result.plans.isEmpty
            ? AppLocalizations.of(context).message(
                'uiGreenhouseDataCouldNotBeLoaded',
                {'value0': result.errorCode},
              )
            : null;
      });
    } on FirebaseException catch (error) {
      if (!_isCurrentLoad(request)) return;
      setState(() {
        _isLoading = false;
        _loadError = AppLocalizations.of(context).message(
          'uiGreenhouseDataCouldNotBeLoaded',
          {'value0': error.code},
        );
      });
    } on Object catch (error) {
      if (!_isCurrentLoad(request)) return;
      debugPrint('[MyGreenhouses] load failed: ${error.runtimeType}');
      setState(() {
        _isLoading = false;
        _loadError = AppLocalizations.of(context)
            .message('uiSavedGreenhouseDataCouldNotBeRead');
      });
    }
  }

  bool _isCurrentLoad(int request) =>
      mounted && request == _loadRequest && widget.ownerUid != null;

  Future<void> _openDesigner({
    String? planId,
    bool createNew = false,
    bool editPlan = false,
  }) async {
    final ownerUid = widget.ownerUid;
    if (ownerUid == null || ownerUid.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => GreenhouseDesignerModule(
          ownerUid: ownerUid,
          repository: _repository,
          initialPlanId: planId,
          openCreateFlow: createNew,
          openEditFlow: editPlan,
        ),
      ),
    );
    if (mounted) await _loadPlans();
  }

  Future<void> _retryPendingSync() async {
    final ownerUid = widget.ownerUid;
    if (ownerUid == null ||
        ownerUid.isEmpty ||
        _pendingSyncPlanIds.isEmpty ||
        _isSyncing) {
      return;
    }
    final repository = _repository;
    final pendingPlans =
        _plans.where((plan) => _pendingSyncPlanIds.contains(plan.id)).toList();
    setState(() => _isSyncing = true);
    String? failureCode;
    try {
      for (final plan in pendingPlans) {
        if (!mounted || widget.ownerUid != ownerUid) return;
        final result = await repository.savePlan(ownerUid, plan);
        if (!result.cloudSynced) {
          failureCode = result.errorCode ?? 'unknown';
          break;
        }
      }
    } on FirebaseException catch (error) {
      failureCode = error.code;
    } on Object catch (error) {
      debugPrint('[MyGreenhouses] sync failed: ${error.runtimeType}');
      failureCode = 'unknown';
    }
    if (!mounted || widget.ownerUid != ownerUid) return;
    setState(() => _isSyncing = false);
    await _loadPlans();
    if (!mounted || widget.ownerUid != ownerUid || failureCode == null) return;
    setState(() {
      _syncWarning = AppLocalizations.of(context)
          .message('uiSomeChangesStillNeedCloudSync', {'value0': failureCode});
    });
  }

  Future<void> _confirmDelete(GreenhousePlan plan) async {
    final ownerUid = widget.ownerUid;
    if (ownerUid == null || ownerUid.isEmpty) return;
    final repository = _repository;
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context).message('uiDeleteGreenhousePlan'),
        ),
        content: Text(
          AppLocalizations.of(context)
              .message('uiDeleteThisCannotBeUndone', {'value0': plan.name}),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: Text(AppLocalizations.of(context).message('delete')),
          ),
        ],
      ),
    );
    if (approved != true || !mounted || widget.ownerUid != ownerUid) return;
    try {
      await repository.deletePlan(ownerUid, plan.id);
      if (!mounted || widget.ownerUid != ownerUid) return;
      setState(() {
        _plans = _plans.where((item) => item.id != plan.id).toList();
        _pendingSyncPlanIds = _pendingSyncPlanIds.difference({plan.id});
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiDeleted', {'value0': plan.name}),
          ),
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted || widget.ownerUid != ownerUid) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).message(
              'uiCouldNotDelete',
              {'value0': plan.name, 'value1': error.code},
            ),
          ),
        ),
      );
    } on Object {
      if (!mounted || widget.ownerUid != ownerUid) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiCouldNotDeletee727d0', {'value0': plan.name}),
          ),
        ),
      );
    }
  }

  List<GreenhousePlan> get _searchedPlans =>
      GreenhouseCollection.search(_plans, _searchController.text);

  bool _matchesFilter(
    GreenhousePlan plan,
    _MyGreenhousesViewFilter filter,
  ) {
    final isCompleted = GreenhouseCollection.lifecycleOf(plan) ==
        GreenhousePlanLifecycle.completed;
    final crop = plan.activeCrop;
    final isGrowing = crop != null && crop.endedAt == null;
    return switch (filter) {
      _MyGreenhousesViewFilter.all => true,
      _MyGreenhousesViewFilter.drafts => !isCompleted,
      _MyGreenhousesViewFilter.completed => isCompleted,
      _MyGreenhousesViewFilter.growing => isGrowing,
      _MyGreenhousesViewFilter.planned => !isGrowing,
    };
  }

  @override
  Widget build(BuildContext context) =>
      DesignerTheme(child: Builder(builder: _buildPage));

  Widget _buildPage(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final searchedPlans = _searchedPlans;
    final counts = {
      for (final filter in _MyGreenhousesViewFilter.values)
        filter:
            searchedPlans.where((plan) => _matchesFilter(plan, filter)).length,
    };
    final visiblePlans =
        searchedPlans.where((plan) => _matchesFilter(plan, _filter)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF2F7F1),
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: const Color(0xFF004522),
        foregroundColor: Colors.white,
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.myGreenhouses,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              l10n.myGreenhousesSubtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.createGreenhouse,
            onPressed: widget.ownerUid == null
                ? null
                : () => _openDesigner(createNew: true),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: _buildBody(
              context,
              l10n,
              counts,
              searchedPlans,
              visiblePlans,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    Map<_MyGreenhousesViewFilter, int> counts,
    List<GreenhousePlan> searchedPlans,
    List<GreenhousePlan> visiblePlans,
  ) {
    if (widget.ownerUid == null || widget.ownerUid!.isEmpty) {
      return _MessageState(
        icon: Icons.lock_outline,
        title: l10n.signInToManageGreenhouses,
        message: l10n.signInGreenhousesDescription,
      );
    }
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
      );
    }
    if (_loadError != null && _plans.isEmpty) {
      return _MessageState(
        icon: Icons.cloud_off_outlined,
        title: l10n.greenhouseLoadFailed,
        message: _loadError!,
        actionLabel: l10n.retry,
        onAction: _loadPlans,
      );
    }

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: [
        _buildSearchField(context, l10n),
        const SizedBox(height: 14),
        _buildFilters(l10n, counts),
        if (_syncWarning != null || _pendingSyncPlanIds.isNotEmpty) ...[
          const SizedBox(height: 14),
          _SyncNotice(
            message: _syncWarning ?? l10n.greenhousePendingSync,
            syncing: _isSyncing,
            syncLabel: l10n.syncNow,
            onSync: _isSyncing ? null : _retryPendingSync,
          ),
        ],
        const SizedBox(height: 16),
        if (_plans.isEmpty)
          _emptyState(context, l10n)
        else if (visiblePlans.isEmpty)
          _noMatchesState(
            l10n,
            searchHasMatches: searchedPlans.isNotEmpty,
          )
        else ...[
          for (final plan in visiblePlans) ...[
            _GreenhousePlanCard(
              plan: plan,
              pendingSync: _pendingSyncPlanIds.contains(plan.id),
              onTap: () => _openDesigner(planId: plan.id),
              onEdit: () => _openDesigner(planId: plan.id, editPlan: true),
              onDelete: () => _confirmDelete(plan),
            ),
            const SizedBox(height: 12),
          ],
        ],
        const SizedBox(height: 8),
        _CreateGreenhouseButton(
          label: l10n.createGreenhouse,
          onPressed: () => _openDesigner(createNew: true),
        ),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context, AppLocalizations l10n) =>
      TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l10n.searchGreenhouses,
          prefixIcon: const Icon(Icons.search, color: Color(0xFF47744D)),
          suffixIcon: _searchController.text.trim().isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.clearSearch,
                  onPressed: _searchController.clear,
                  icon: const Icon(Icons.close),
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFDCE9DC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
          ),
        ),
      );

  Widget _buildFilters(
    AppLocalizations l10n,
    Map<_MyGreenhousesViewFilter, int> counts,
  ) {
    final filters = [
      (_MyGreenhousesViewFilter.all, l10n.all),
      (_MyGreenhousesViewFilter.drafts, 'Drafts'),
      (_MyGreenhousesViewFilter.completed, 'Completed'),
      (_MyGreenhousesViewFilter.growing, l10n.growing),
      (_MyGreenhousesViewFilter.planned, l10n.planned),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (filter, label) in filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: _filter == filter,
                showCheckmark: false,
                avatar: _filter == filter
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
                label: Text(
                  AppLocalizations.of(context)
                      .inlineText('$label (${counts[filter] ?? 0})'),
                ),
                selectedColor: const Color(0xFF004522),
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: _filter == filter
                      ? const Color(0xFF004522)
                      : const Color(0xFFDCE9DC),
                ),
                labelStyle: TextStyle(
                  color: _filter == filter
                      ? Colors.white
                      : const Color(0xFF285A31),
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _filter = filter),
              ),
            ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context, AppLocalizations l10n) => Padding(
        padding: const EdgeInsets.only(top: 42),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: Color(0xFFE2EFE1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.energy_savings_leaf_outlined,
                size: 48,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.noGreenhousesYet,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF004522),
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.createFirstGreenhouseDescription,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF5C6E5D), height: 1.45),
            ),
          ],
        ),
      );

  Widget _noMatchesState(
    AppLocalizations l10n, {
    required bool searchHasMatches,
  }) {
    return _MessageState(
      icon: Icons.search_off,
      title: searchHasMatches
          ? l10n.noFilterMatches
          : l10n.noGreenhouseSearchMatches,
      message:
          searchHasMatches ? l10n.noFilterMatchesHelp : l10n.tryDifferentSearch,
    );
  }
}

class _GreenhousePlanCard extends StatelessWidget {
  const _GreenhousePlanCard({
    required this.plan,
    required this.pendingSync,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final GreenhousePlan plan;
  final bool pendingSync;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCompleted = GreenhouseCollection.lifecycleOf(plan) ==
        GreenhousePlanLifecycle.completed;
    final crop = plan.activeCrop;
    final isGrowing = crop != null && crop.endedAt == null;
    final progress = isGrowing
        ? (GreenhouseEstimates.cropProgressPercent(crop) ?? 0).clamp(0, 100)
        : 0;
    final structure = GreenhouseEstimates.structureFor(
      plan.location.climateZone,
    );
    final pendingTasks = GreenhouseCollection.pendingTaskCount(plan);

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shadowColor: const Color(0x1A173D20),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _GreenhouseThumbnail(
                    previewBase64: plan.landPhotoPreviewBase64,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: const Color(0xFF183D20),
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)
                              .inlineText('${_dimension(plan.lengthMeters)} × '
                                  '${_dimension(plan.widthMeters)} m'),
                          style: const TextStyle(
                            color: Color(0xFF546858),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          AppLocalizations.of(context).inlineText(
                            '${l10n.structureIdea}: ${structure.name}',
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF647467),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          AppLocalizations.of(context).inlineText(
                              '${_irrigationLabel(plan, l10n)} · '
                              '${AppLocalizations.of(context).inlineText(plan.location.climateZone.label)} · '
                              '${plan.location.latitude.toStringAsFixed(3)}, '
                              '${plan.location.longitude.toStringAsFixed(3)}'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF647467),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _StatusBadge(
                        label: isCompleted
                            ? AppLocalizations.of(context).message('completed')
                            : AppLocalizations.of(context).message('uiDraft'),
                        growing: isCompleted,
                      ),
                      const SizedBox(height: 6),
                      _StatusBadge(
                        label: isGrowing ? l10n.growing : l10n.planned,
                        growing: isGrowing,
                      ),
                      if (pendingSync) ...[
                        const SizedBox(height: 6),
                        _PendingSyncBadge(label: l10n.pendingSync),
                      ],
                      PopupMenuButton<String>(
                        tooltip: AppLocalizations.of(context)
                            .message('uiPlanActions'),
                        onSelected: (action) => switch (action) {
                          'view' => onTap(),
                          'edit' => onEdit(),
                          'delete' => onDelete(),
                          _ => null,
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'view',
                            child: Text(
                              AppLocalizations.of(context)
                                  .message('uiViewPlanDetails'),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(
                              AppLocalizations.of(context)
                                  .message('uiEditPlan'),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              AppLocalizations.of(context)
                                  .message('uiDeletePlan'),
                            ),
                          ),
                        ],
                        icon: const Icon(
                          Icons.more_vert,
                          color: Color(0xFF47744D),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFE7EEE7)),
              const SizedBox(height: 12),
              if (!isGrowing)
                Row(
                  children: [
                    const Icon(
                      Icons.eco_outlined,
                      size: 19,
                      color: Color(0xFF53835A),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).inlineText(
                          '${l10n.noActiveCrop} · ${l10n.addCropToTrack}',
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF536657),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                )
              else ...[
                Row(
                  children: [
                    const Icon(
                      Icons.grass,
                      size: 19,
                      color: Color(0xFF2E7D32),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        crop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF244E2B),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)
                          .inlineText('${progress.round()}%'),
                      style: const TextStyle(
                        color: Color(0xFF004522),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress / 100,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                  color: const Color(0xFF43A047),
                  backgroundColor: const Color(0xFFE4EFE4),
                ),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    if (pendingTasks > 0)
                      _DetailLabel(
                        icon: Icons.event_note_outlined,
                        text: '$pendingTasks ${l10n.upcomingTasks}',
                      ),
                  ],
                ),
              ],
              if (pendingTasks > 0 && crop == null) ...[
                const SizedBox(height: 8),
                _DetailLabel(
                  icon: Icons.event_note_outlined,
                  text: '$pendingTasks ${l10n.upcomingTasks}',
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  _DetailLabel(
                    icon: Icons.grid_view_outlined,
                    text: '${plan.layout.plantCount} ${l10n.plantPositions}',
                  ),
                  _DetailLabel(
                    icon: Icons.square_foot_outlined,
                    text: '${plan.areaSquareMeters.toStringAsFixed(1)} '
                        '${l10n.squareMeters}',
                  ),
                  _DetailLabel(
                    icon: Icons.receipt_long_outlined,
                    text: AppLocalizations.of(context)
                        .message('uiBOMCostUnavailable'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _dimension(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';

  String _irrigationLabel(
    GreenhousePlan plan,
    AppLocalizations l10n,
  ) =>
      switch (plan.irrigationMethod) {
        GreenhouseIrrigationMethod.drip => l10n.dripIrrigation,
        GreenhouseIrrigationMethod.sprinkler => l10n.sprinkler,
        GreenhouseIrrigationMethod.manual => l10n.manualWatering,
      };
}

class _GreenhouseThumbnail extends StatelessWidget {
  const _GreenhouseThumbnail({required this.previewBase64});

  final String? previewBase64;

  @override
  Widget build(BuildContext context) {
    final encoded = previewBase64;
    if (encoded != null && encoded.isNotEmpty) {
      try {
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.memory(
            base64Decode(encoded),
            width: 58,
            height: 58,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _placeholder(),
          ),
        );
      } on FormatException {
        return _placeholder();
      }
    }
    return _placeholder();
  }

  Widget _placeholder() => const SizedBox(
        width: 68,
        height: 62,
        child: DesignerArtwork(height: 62),
      );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.growing});

  final String label;
  final bool growing;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(maxWidth: 96),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: growing ? const Color(0xFFE1F3E2) : const Color(0xFFF0F2E3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: growing ? const Color(0xFF23632B) : const Color(0xFF6D6727),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

class _PendingSyncBadge extends StatelessWidget {
  const _PendingSyncBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3D8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF76531A),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

class _DetailLabel extends StatelessWidget {
  const _DetailLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF66806A)),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF586B5B),
              fontSize: 12,
            ),
          ),
        ],
      );
}

class _CreateGreenhouseButton extends StatelessWidget {
  const _CreateGreenhouseButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.add),
          label: Text(label),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
}

class _SyncNotice extends StatelessWidget {
  const _SyncNotice({
    required this.message,
    required this.syncing,
    required this.syncLabel,
    required this.onSync,
  });

  final String message;
  final bool syncing;
  final String syncLabel;
  final VoidCallback? onSync;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5DF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEBD8A7)),
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_outlined, color: Color(0xFF8A681F)),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Color(0xFF654F23), fontSize: 12),
              ),
            ),
            if (onSync != null)
              TextButton(
                onPressed: onSync,
                child: syncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(syncLabel),
              ),
          ],
        ),
      );
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: const Color(0xFF628168)),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF004522),
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF5C6E5D), height: 1.45),
              ),
              if (onAction != null && actionLabel != null) ...[
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      );
}
