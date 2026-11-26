import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/Disease_page/DiseaseDetection.dart' as disease;
import 'package:smart_gebere/core/models/detection_history.dart';
import 'package:smart_gebere/core/widgets/green_plan_profile_menu.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/designer_entry_pages.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_design_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_location_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_materials_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_plan_success_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_setup_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/my_greenhouses_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/unified_designer_dashboard.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import 'designer_style.dart';

enum _GreenhouseDesignerView {
  overview,
  setup,
  location,
  design,
  materials,
  dashboard,
  success,
}

class GreenhouseDesignerModule extends StatefulWidget {
  const GreenhouseDesignerModule({
    required this.ownerUid,
    this.repository,
    this.initialPlanId,
    this.openCreateFlow = false,
    this.openEditFlow = false,
    this.onPlanSaved,
    this.onBack,
    this.onProfile,
    this.onGreenhouses,
    this.onOpenSettings,
    this.onLogout,
    this.onNotifications,
    this.notificationListenable,
    this.unreadCount,
    super.key,
  })  : assert(initialPlanId == null || !openCreateFlow),
        assert(!openCreateFlow || !openEditFlow),
        assert(!openEditFlow || initialPlanId != null);

  final String? ownerUid;
  final GreenhousePlanRepository? repository;
  final String? initialPlanId;
  final bool openCreateFlow;
  final bool openEditFlow;

  /// Optional completion hook, called only after an acknowledged cloud save.
  final ValueChanged<GreenhousePlan>? onPlanSaved;

  /// Shell navigation callbacks used when Designer is displayed as a Home tab.
  final VoidCallback? onBack, onProfile, onNotifications;
  final VoidCallback? onGreenhouses, onOpenSettings, onLogout;
  final Listenable? notificationListenable;
  final int Function()? unreadCount;

  @override
  State<GreenhouseDesignerModule> createState() =>
      GreenhouseDesignerModuleState();
}

class GreenhouseDesignerModuleState extends State<GreenhouseDesignerModule> {
  late GreenhousePlanRepository _repository;
  List<GreenhousePlan> _plans = const [];
  GreenhousePlan? _selectedPlan;
  GreenhouseSetupDraft? _setupDraft;
  _GreenhouseDesignerView _view = _GreenhouseDesignerView.overview;
  bool _isLoading = true;
  String? _loadError;
  String? _syncStatus;
  Set<String> _pendingSyncPlanIds = const {};
  bool _editingLocation = false;
  bool _editingPlan = false;
  bool _isSaving = false;
  int _loadRequest = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? GreenhousePlanRepository();
    if (widget.openCreateFlow) {
      _view = _GreenhouseDesignerView.setup;
    }
    _loadPlans();
  }

  @override
  void didUpdateWidget(covariant GreenhouseDesignerModule oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ownerUid != widget.ownerUid) {
      _plans = const [];
      _selectedPlan = null;
      _view = _GreenhouseDesignerView.overview;
      _loadPlans();
    }
    if (oldWidget.repository != widget.repository &&
        widget.repository != null) {
      _repository = widget.repository!;
      _loadPlans();
    }
  }

  Future<void> _loadPlans() async {
    final request = ++_loadRequest;
    final ownerUid = widget.ownerUid;
    if (ownerUid == null || ownerUid.isEmpty) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = null;
          _plans = const [];
        });
      }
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
        _isLoading = false;
        _pendingSyncPlanIds = result.pendingSyncPlanIds;
        if (widget.initialPlanId case final planId?) {
          final selected =
              result.plans.where((plan) => plan.id == planId).firstOrNull;
          if (selected == null) {
            _loadError = 'This greenhouse is no longer available.';
          } else {
            _selectedPlan = selected;
            if (widget.openEditFlow) {
              _editingPlan = true;
              _setupDraft = GreenhouseSetupDraft(
                name: selected.name,
                lengthMeters: selected.lengthMeters,
                widthMeters: selected.widthMeters,
                heightMeters: selected.heightMeters,
                budgetLkr: selected.budgetLkr,
                orientation: selected.orientation,
                aisleWidthMeters: selected.aisleWidthMeters,
                tiers: selected.layout.tiers,
                cropName: selected.activeCrop?.name ?? selected.templateId,
              );
              _view = _GreenhouseDesignerView.setup;
            } else {
              _view = _GreenhouseDesignerView.dashboard;
            }
          }
        } else if (widget.openCreateFlow) {
          _view = _GreenhouseDesignerView.setup;
        }
        if (result.errorCode != null) {
          _pendingSyncPlanIds = result.plans.map((plan) => plan.id).toSet();
          _syncStatus =
              'Showing device data; cloud read failed (${result.errorCode}).';
        } else if (_pendingSyncPlanIds.isNotEmpty) {
          _syncStatus =
              'Some greenhouse changes are saved on this device and need cloud sync.';
        } else {
          _syncStatus = null;
        }
      });
    } on FirebaseException catch (error) {
      if (!_isCurrentLoad(request)) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Unable to load greenhouse data (${error.code}).';
      });
    } on Object catch (error) {
      if (!_isCurrentLoad(request)) return;
      debugPrint('[GreenhouseDesigner] load failed: ${error.runtimeType}');
      setState(() {
        _isLoading = false;
        _loadError = 'Stored greenhouse data could not be read.';
      });
    }
  }

  bool _isCurrentLoad(int request) =>
      mounted && request == _loadRequest && widget.ownerUid != null;

  /// Handles system back inside the in-place Home tab before its shell can
  /// return the user to Home.
  bool handleSystemBack() {
    if (!mounted || _isLoading) return false;
    switch (_view) {
      case _GreenhouseDesignerView.setup:
        _backFromSetup();
        return true;
      case _GreenhouseDesignerView.location:
        _backFromLocation();
        return true;
      case _GreenhouseDesignerView.design:
        _backFromDesign();
        return true;
      case _GreenhouseDesignerView.materials:
        _backFromMaterials();
        return true;
      case _GreenhouseDesignerView.dashboard:
        setState(() => _view = _GreenhouseDesignerView.overview);
        return true;
      case _GreenhouseDesignerView.success:
        _backFromSuccess();
        return true;
      case _GreenhouseDesignerView.overview:
        return false;
    }
  }

  void _backFromSetup() =>
      setState(() => _view = _GreenhouseDesignerView.overview);

  void _backFromLocation() => setState(() {
        _view = _editingLocation
            ? _GreenhouseDesignerView.dashboard
            : _GreenhouseDesignerView.setup;
      });

  void _backFromDesign() => setState(() {
        _view = _setupDraft == null
            ? _GreenhouseDesignerView.dashboard
            : _GreenhouseDesignerView.location;
      });

  void _backFromMaterials() =>
      setState(() => _view = _GreenhouseDesignerView.design);

  void _backFromSuccess() =>
      setState(() => _view = _GreenhouseDesignerView.materials);

  @override
  Widget build(BuildContext context) => DesignerTheme(
        child: DesignerWizardChrome(
          actions: _wizardActions(),
          child: Builder(builder: _buildDesigner),
        ),
      );

  Widget _wizardActions() {
    Widget actions(BuildContext context, Widget? child) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: widget.onNotifications,
              tooltip: 'Notifications',
              icon: Badge(
                isLabelVisible: (widget.unreadCount?.call() ?? 0) > 0,
                child: const Icon(
                  Icons.notifications_none,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
            GreenPlanProfileMenu(
              onProfile: widget.onProfile ?? () {},
              onGreenhouses: widget.onGreenhouses,
              onOpenSettings: widget.onOpenSettings,
              onLogout: widget.onLogout,
              child: const CircleAvatar(
                radius: 15,
                backgroundColor: Color(0xFF73A783),
                child: Icon(Icons.person, size: 19, color: Colors.white),
              ),
            ),
          ],
        );
    final listener = widget.notificationListenable;
    return listener == null
        ? actions(context, null)
        : AnimatedBuilder(animation: listener, builder: actions);
  }

  Widget _buildDesigner(BuildContext context) {
    final ownerUid = widget.ownerUid;
    if (ownerUid == null || ownerUid.isEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            AppLocalizations.of(context)
                .inlineText('Sign in to manage greenhouse plans.'),
          ),
        ),
      );
    }
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F8F1),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F8F1),
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context).inlineText('Greenhouse Designer'),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 42, color: Colors.red),
                const SizedBox(height: 12),
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _loadPlans,
                  child: Text(AppLocalizations.of(context).inlineText('Retry')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    switch (_view) {
      case _GreenhouseDesignerView.overview:
        return _buildUnifiedOverview();
      case _GreenhouseDesignerView.setup:
        return GreenhouseSetupPage(
          initialDraft: _setupDraft,
          onBack: _backFromSetup,
          onContinue: (draft) {
            setState(() {
              _setupDraft = draft;
              if (!_editingPlan) _selectedPlan = null;
              _editingLocation = false;
              _view = _GreenhouseDesignerView.location;
            });
          },
        );
      case _GreenhouseDesignerView.location:
        final currentPlan = _selectedPlan;
        return GreenhouseLocationPage(
          initialLocation: currentPlan?.location,
          initialPhotoPreview: currentPlan?.landPhotoPreviewBase64,
          onBack: _backFromLocation,
          onContinue: _onLocationContinue,
        );
      case _GreenhouseDesignerView.design:
        final plan = _selectedPlan;
        if (plan == null) return _buildOverview();
        return GreenhouseDesignPage(
          plan: plan,
          onBack: _backFromDesign,
          onContinue: _onDesignContinue,
        );
      case _GreenhouseDesignerView.materials:
        final plan = _selectedPlan;
        if (plan == null) return _buildOverview();
        return GreenhouseMaterialsPage(
          plan: plan,
          isSaving: _isSaving,
          onBack: _backFromMaterials,
          onSave: (updated) async {
            if (_isSaving) return;
            setState(() => _isSaving = true);
            final savedToCloud = await _savePlan(
              updated.copyWith(lifecycle: GreenhousePlanLifecycle.completed),
            );
            if (!mounted) return;
            // Only a confirmed cloud save may notify a parent workflow.
            // Fertilizer Schedule uses this callback to refresh its eligible
            // crops and close the Designer route. Without the callback,
            // the user remains on the success screen and the parent never
            // learns about the newly saved plan.
            if (savedToCloud && widget.onPlanSaved != null) {
              final savedPlan = _selectedPlan;
              setState(() => _isSaving = false);
              if (savedPlan != null) widget.onPlanSaved!(savedPlan);
              return;
            }
            setState(() {
              _isSaving = false;
              if (savedToCloud) {
                _view = _GreenhouseDesignerView.success;
              }
            });
          },
        );
      case _GreenhouseDesignerView.dashboard:
        final plan = _selectedPlan;
        if (plan == null) return _buildOverview();
        return GreenhouseDashboardPage(
          plan: plan,
          syncStatus: _syncStatus,
          onEditLayout: () => setState(() {
            _setupDraft = null;
            _view = _GreenhouseDesignerView.design;
          }),
          onEditLocation: () => setState(() {
            _editingLocation = true;
            _view = _GreenhouseDesignerView.location;
          }),
          onOpenMaterials: () =>
              setState(() => _view = _GreenhouseDesignerView.materials),
          onStartCrop: () => setState(() {
            _setupDraft = null;
            _view = _GreenhouseDesignerView.design;
          }),
          onScanDisease: _openDiseaseScan,
          onAddActivity: _addActivity,
          onRetrySync: _retrySync,
        );
      case _GreenhouseDesignerView.success:
        final plan = _selectedPlan;
        if (plan == null) return _buildUnifiedOverview();
        return GreenhousePlanSuccessPage(
          plan: plan,
          onBack: _backFromSuccess,
          onDetails: () =>
              setState(() => _view = _GreenhouseDesignerView.dashboard),
          onAnother: () => setState(() {
            _setupDraft = null;
            _selectedPlan = null;
            _editingPlan = false;
            _view = _GreenhouseDesignerView.setup;
          }),
        );
    }
  }

  Widget _buildUnifiedOverview() => UnifiedDesignerDashboard(
        onBack: _leaveDesigner,
        onProfile: widget.onProfile,
        onGreenhouses: widget.onGreenhouses,
        onOpenSettings: widget.onOpenSettings,
        onLogout: widget.onLogout,
        onNotifications: widget.onNotifications,
        notificationListenable: widget.notificationListenable,
        unreadCount: widget.unreadCount,
        onNewPlan: () => setState(() {
          _setupDraft = null;
          _selectedPlan = null;
          _editingPlan = false;
          _view = _GreenhouseDesignerView.setup;
        }),
        onMyPlans: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => MyGreenhousesPage(
              ownerUid: widget.ownerUid,
              repository: _repository,
            ),
          ),
        ),
        onTemplates: _openTemplates,
        onMeasurement: _openMeasurement,
      );

  void _leaveDesigner() {
    final onBack = widget.onBack;
    if (onBack != null) {
      onBack();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _openTemplates() async {
    final draft = await Navigator.of(context).push<GreenhouseSetupDraft>(
      MaterialPageRoute<GreenhouseSetupDraft>(
        builder: (_) => const DesignerTemplatesPage(),
      ),
    );
    if (draft != null && mounted) {
      setState(() {
        _setupDraft = draft;
        _view = _GreenhouseDesignerView.setup;
      });
    }
  }

  Future<void> _openMeasurement() async {
    final draft = await Navigator.of(context).push<GreenhouseSetupDraft>(
      MaterialPageRoute<GreenhouseSetupDraft>(
        builder: (_) => const MeasurementPlanPage(),
      ),
    );
    if (draft != null && mounted) {
      setState(() {
        _setupDraft = draft;
        _view = _GreenhouseDesignerView.setup;
      });
    }
  }

  Widget _buildOverview() => Scaffold(
        backgroundColor: const Color(0xFFF4F8F1),
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context).inlineText('Greenhouse Designer'),
          ),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    AppLocalizations.of(context)
                        .inlineText('Plan, design and track production'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF205F2C),
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(context).inlineText(
                      'Greenhouse measurements, crop cycles and farm records are kept in a user-scoped plan.',
                    ),
                  ),
                  if (_syncStatus != null) ...[
                    const SizedBox(height: 12),
                    _OverviewWarning(
                      message: _syncStatus!,
                      onRetry: _retrySync,
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => setState(() {
                      _setupDraft = null;
                      _selectedPlan = null;
                      _view = _GreenhouseDesignerView.setup;
                    }),
                    icon: const Icon(Icons.add),
                    label: Text(
                      AppLocalizations.of(context)
                          .inlineText('Create greenhouse plan'),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_plans.isEmpty)
                    const _EmptyPlans()
                  else ...[
                    Text(
                      AppLocalizations.of(context)
                          .inlineText('Your greenhouses'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    for (final plan in _plans)
                      Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFE4EFE1),
                            child: Icon(
                              Icons.agriculture_outlined,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                          title: Text(plan.name),
                          subtitle: Text(
                            AppLocalizations.of(context).inlineText(
                              '${plan.areaSquareMeters.toStringAsFixed(1)} m² · ${plan.layout.plantCount} configured positions · ${plan.location.climateZone.label}',
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => setState(() {
                            _selectedPlan = plan;
                            _setupDraft = null;
                            _syncStatus = null;
                            _view = _GreenhouseDesignerView.dashboard;
                          }),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );

  void _onLocationContinue(GreenhouseLocationDraft draft) {
    if (_editingLocation && _selectedPlan != null) {
      final updated = _selectedPlan!.copyWith(
        location: draft.location,
        landPhotoPreviewBase64: draft.photoPreviewBase64,
        updatedAt: DateTime.now(),
      );
      _savePlanAndReturn(updated);
      return;
    }
    final setup = _setupDraft;
    final ownerUid = widget.ownerUid;
    if (setup == null || ownerUid == null) return;
    if (_editingPlan && _selectedPlan != null) {
      final updated = _selectedPlan!.copyWith(
        name: setup.name,
        lengthMeters: setup.lengthMeters,
        widthMeters: setup.widthMeters,
        heightMeters: setup.heightMeters,
        budgetLkr: setup.budgetLkr,
        orientation: setup.orientation,
        aisleWidthMeters: setup.aisleWidthMeters,
        layout: GreenhouseLayout(
          rows: _selectedPlan!.layout.rows,
          columns: _selectedPlan!.layout.columns,
          tiers: setup.tiers,
          plantSpacingMeters: _selectedPlan!.layout.plantSpacingMeters,
          rowSpacingMeters: _selectedPlan!.layout.rowSpacingMeters,
        ),
        location: draft.location,
        landPhotoPreviewBase64: draft.photoPreviewBase64,
        updatedAt: DateTime.now(),
      );
      setState(() {
        _selectedPlan = updated;
        _view = _GreenhouseDesignerView.design;
      });
      return;
    }
    final now = DateTime.now();
    final id = const Uuid().v4();
    final plan = GreenhousePlan(
      id: id,
      ownerUid: ownerUid,
      name: setup.name,
      lengthMeters: setup.lengthMeters,
      widthMeters: setup.widthMeters,
      heightMeters: setup.heightMeters,
      budgetLkr: setup.budgetLkr,
      orientation: setup.orientation,
      irrigationMethod: GreenhouseIrrigationMethod.drip,
      layout: GreenhouseLayout(
        rows: ((setup.widthMeters - setup.aisleWidthMeters) / .65)
            .floor()
            .clamp(1, 1000),
        columns: (setup.lengthMeters / .45).floor().clamp(1, 1000),
        tiers: setup.tiers,
        plantSpacingMeters: .45,
        rowSpacingMeters: .65,
      ),
      location: draft.location,
      createdAt: now,
      updatedAt: now,
      landPhotoPreviewBase64: draft.photoPreviewBase64,
      aisleWidthMeters: setup.aisleWidthMeters,
      templateId: setup.cropName,
    );
    setState(() {
      _selectedPlan = plan;
      _view = _GreenhouseDesignerView.design;
    });
  }

  void _onDesignContinue(GreenhousePlan plan) {
    setState(() {
      _selectedPlan = plan;
      _view = _GreenhouseDesignerView.materials;
    });
  }

  Future<void> _savePlanAndReturn(GreenhousePlan plan) async {
    final cloudSaved = await _savePlan(plan);
    if (!mounted) return;
    if (cloudSaved && widget.onPlanSaved != null) {
      widget.onPlanSaved!(plan);
      return;
    }
    setState(() {
      _editingLocation = false;
      _view = _GreenhouseDesignerView.dashboard;
    });
  }

  Future<bool> _savePlan(GreenhousePlan plan) async {
    final ownerUid = widget.ownerUid;
    if (ownerUid == null || ownerUid.isEmpty) {
      _showMessage('Sign in to save a crop plan.');
      return false;
    }
    try {
      final result = await _repository.savePlan(ownerUid, plan);
      if (!mounted) return false;
      setState(() {
        _plans = [
          for (final item in _plans)
            if (item.id != result.plan.id) item,
          result.plan,
        ];
        _selectedPlan = result.plan;
        _pendingSyncPlanIds = result.pendingSyncPlanIds;
        _syncStatus = !result.cloudSynced
            ? 'Saved on this device. Cloud sync failed (${result.errorCode ?? 'unknown'}).'
            : _pendingSyncPlanIds.isNotEmpty
                ? 'Some greenhouse changes are saved on this device and need cloud sync.'
                : null;
      });
      if (!result.cloudSynced) {
        _showMessage(
          'Plan saved on this device; cloud sync failed (${result.errorCode ?? 'unknown'}).',
        );
      }
      return result.cloudSynced;
    } on FirebaseException catch (error) {
      if (!mounted) return false;
      setState(() {
        _syncStatus = 'Could not save this plan (${error.code}).';
        _pendingSyncPlanIds = {..._pendingSyncPlanIds, plan.id};
      });
      _showMessage('Could not save this plan (${error.code}).');
      return false;
    } on Object catch (error) {
      debugPrint('[GreenhouseDesigner] save failed: ${error.runtimeType}');
      if (!mounted) return false;
      setState(() {
        _syncStatus = 'Could not save this plan on this device.';
        _pendingSyncPlanIds = {..._pendingSyncPlanIds, plan.id};
      });
      _showMessage('Could not save this plan on this device.');
      return false;
    }
  }

  Future<void> _addActivity(GreenhouseActivity activity) async {
    final plan = _selectedPlan;
    if (plan == null) return;
    final updated = plan.copyWith(
      activities: [...plan.activities, activity],
      updatedAt: DateTime.now(),
    );
    await _savePlan(updated);
  }

  Future<void> _retrySync() async {
    final ownerUid = widget.ownerUid;
    if (ownerUid == null || _plans.isEmpty) return;
    await _savePlan(_plans.last);
  }

  Future<void> _openDiseaseScan() async {
    final plan = _selectedPlan;
    if (plan == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => disease.ImageAnalyzer(
          onDetectionSaved: (entry) => _saveDetection(plan, entry),
        ),
      ),
    );
  }

  Future<void> _saveDetection(
    GreenhousePlan plan,
    DetectionEntry entry,
  ) async {
    final cropName = plan.activeCrop?.name;
    final diseaseName = entry.diseaseName?.trim();
    final result = entry.isHealthy
        ? 'No disease detected in scan'
        : 'Potential issue: ${diseaseName == null || diseaseName.isEmpty ? 'unclassified' : diseaseName}';
    await _addActivity(
      GreenhouseActivity(
        id: 'disease_${entry.id}',
        type: 'disease',
        title: result,
        description:
            'AI image screening only; not a diagnosis.${cropName == null ? '' : ' Crop at scan: $cropName.'}',
        occurredAt: entry.timestamp,
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _EmptyPlans extends StatelessWidget {
  const _EmptyPlans();

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(
                Icons.agriculture_outlined,
                size: 48,
                color: Color(0xFF2E7D32),
              ),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)
                    .inlineText('No greenhouse plans yet'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                AppLocalizations.of(context).inlineText(
                  'Create a plan to configure your farm location, structure and crop layout.',
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}

class _OverviewWarning extends StatelessWidget {
  const _OverviewWarning({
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
            Expanded(child: Text(message)),
            TextButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).inlineText('Sync')),
            ),
          ],
        ),
      );
}
