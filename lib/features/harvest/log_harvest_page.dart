import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_gebere/features/harvest/harvest_ui.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import 'data/harvest_models.dart';
import 'data/harvest_photo_thumbnail_web.dart'
    if (dart.library.io) 'data/harvest_photo_thumbnail_io.dart'
    as photo_thumbnail;
import 'data/harvest_photo_upload_service.dart';
import 'data/harvest_prediction_engine.dart';
import 'data/harvest_repository.dart';
import 'harvest_detail_page.dart';

class LogHarvestPage extends StatefulWidget {
  const LogHarvestPage({
    super.key,
    this.initialDate,
    this.harvest,
    this.returnSavedHarvest = false,
  });

  final DateTime? initialDate;
  final Harvest? harvest;

  /// Return the saved record to the caller instead of opening its detail page.
  /// Callers using this option should push a route typed to accept [Harvest].
  final bool returnSavedHarvest;

  @override
  State<LogHarvestPage> createState() => _LogHarvestPageState();
}

class _LogHarvestPageState extends State<LogHarvestPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightController;
  late final TextEditingController _crateController;
  final _notesController = TextEditingController();
  final HarvestRepository _repository = HarvestRepository.instance;
  final List<GreenhousePlot> _plots = [];
  final List<CropLibraryCrop> _crops = [];
  final List<Harvest> _harvests = [];
  late DateTime _harvestDate;
  late TimeOfDay _harvestTime;
  String _selectedCrop = '';
  String? _selectedCropId;
  String _selectedCropEmoji = '🌱';
  String? _cropLoadError;
  String? _cropError;
  String _selectedGreenhouse = '';
  String? _selectedPlotId;
  late final String _recordId;
  String _quality = 'Excellent';
  bool _isSubmitting = false;
  bool _allowPop = false;
  bool _isSaved = false;
  final List<XFile> _pickedPhotos = [];
  final List<String> _retainedPhotoUrls = [];
  final List<String> _retainedPhotoPublicIds = [];
  late final List<String> _initialPhotoUrls;
  late final StreamSubscription<List<CropLibraryCrop>> _cropsSubscription;
  late final StreamSubscription<List<GreenhousePlot>> _plotsSubscription;
  late final StreamSubscription<List<Harvest>> _harvestsSubscription;
  String? _initialCropName;
  String? _initialCropId;
  late final String _initialPlot;
  late final DateTime _initialDate;
  late final TimeOfDay _initialTime;
  late final String _initialWeight;
  late final String _initialCrates;
  late final String _initialQuality;
  late final String _initialNotes;

  @override
  void initState() {
    super.initState();
    final existing = widget.harvest;
    _recordId = existing?.id ?? const Uuid().v4();
    _selectedPlotId = existing?.plotId;
    final initial = existing?.dateTime ?? widget.initialDate ?? DateTime.now();
    _harvestDate = DateTime(initial.year, initial.month, initial.day);
    _harvestTime = TimeOfDay(hour: initial.hour, minute: initial.minute);
    _selectedCrop = existing?.cropType ?? '';
    _selectedCropId = existing?.cropId;
    _selectedCropEmoji = existing?.displayCropEmoji ?? '🌱';
    _selectedGreenhouse = existing?.plotName ?? '';
    _quality = existing?.quality ?? 'Excellent';
    _weightController = TextEditingController(
      text: existing?.weightKg.toString() ?? '',
    );
    _crateController = TextEditingController(
      text: existing?.crates.toString() ?? '',
    );
    _notesController.text = existing?.notes ?? '';
    _retainedPhotoUrls.addAll(existing?.photoUrls ?? const <String>[]);
    _retainedPhotoPublicIds.addAll(
      existing?.photoPublicIds ?? const <String>[],
    );
    while (_retainedPhotoPublicIds.length < _retainedPhotoUrls.length) {
      _retainedPhotoPublicIds.add('');
    }
    _initialPhotoUrls = List.of(_retainedPhotoUrls);
    _initialCropName = existing?.cropType;
    _initialCropId = existing?.cropId;
    _initialPlot = _selectedGreenhouse;
    _initialDate = _harvestDate;
    _initialTime = _harvestTime;
    _initialWeight = _weightController.text;
    _initialCrates = _crateController.text;
    _initialQuality = _quality;
    _initialNotes = _notesController.text;
    _cropsSubscription = _repository.watchCropLibrary().listen(
      (crops) {
        if (!mounted) return;
        setState(() {
          _cropLoadError = null;
          _crops
            ..clear()
            ..addAll(crops);
          if (_selectedCrop.isEmpty) {
            final preferred = _preferredDefaultCrop(crops);
            if (preferred != null) _selectCrop(preferred);
          } else {
            final selected = _findSelectedCrop(crops);
            if (selected != null) {
              _selectedCrop = selected.name;
              _selectedCropId = selected.id;
              _selectedCropEmoji = selected.emoji;
            }
          }
          if (_initialCropName == null && _selectedCrop.isNotEmpty) {
            _initialCropName = _selectedCrop;
            _initialCropId = _selectedCropId;
          }
        });
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() => _cropLoadError = error.toString());
      },
    );
    _plotsSubscription = _repository.watchPlots().listen(
      (plots) {
        if (!mounted) return;
        setState(() {
          _plots
            ..clear()
            ..addAll(plots);
          final linked =
              plots.where((plot) => plot.id == _selectedPlotId).firstOrNull;
          if (linked != null) _selectedGreenhouse = linked.name;
          if (_selectedPlotId == null && _selectedGreenhouse.isNotEmpty) {
            final matches = _availablePlots
                .where((plot) => plot.name == _selectedGreenhouse)
                .toList();
            if (matches.length == 1) _selectedPlotId = matches.single.id;
          }
          if (_selectedGreenhouse.isEmpty && plots.isNotEmpty) {
            if (_selectedCrop.isEmpty && plots.first.cropType.isNotEmpty) {
              final crop = _crops.where(
                (item) =>
                    item.name.toLowerCase() ==
                    plots.first.cropType.toLowerCase(),
              );
              if (crop.isNotEmpty) _selectCrop(crop.first);
            }
            // Only choose a plot compatible with the selected crop.
            final available = _availablePlots;
            if (available.isNotEmpty) {
              _selectedGreenhouse = available.first.name;
              _selectedPlotId = available.first.id;
            }
          }
        });
      },
      onError: (Object error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)
                    .message('uiCouldNotLoadPlots', {'value0': error}),
              ),
            ),
          );
        }
      },
    );
    _harvestsSubscription = _repository.watchHarvests().listen(
      (harvests) {
        if (!mounted) return;
        setState(() {
          _harvests
            ..clear()
            ..addAll(harvests);
        });
      },
      onError: (Object error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).message(
                  'uiCouldNotLoadHarvestHistory',
                  {'value0': error},
                ),
              ),
            ),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _cropsSubscription.cancel();
    _plotsSubscription.cancel();
    _harvestsSubscription.cancel();
    _weightController.dispose();
    _crateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  CropLibraryCrop? _preferredDefaultCrop(List<CropLibraryCrop> crops) {
    for (final term in ['tomato', 'cucumber', 'pepper']) {
      final matches = crops.where(
        (crop) => crop.name.trim().toLowerCase() == term,
      );
      if (matches.isNotEmpty) return matches.first;
    }
    return crops.firstOrNull;
  }

  CropLibraryCrop? _findSelectedCrop(List<CropLibraryCrop> crops) {
    if (_selectedCropId != null) {
      final byId = crops.where((crop) => crop.id == _selectedCropId);
      if (byId.isNotEmpty) return byId.first;
    }
    final byName = crops.where(
      (crop) => crop.name.toLowerCase() == _selectedCrop.toLowerCase(),
    );
    return byName.firstOrNull;
  }

  void _selectCrop(CropLibraryCrop crop) {
    _selectedCrop = crop.name;
    _selectedCropId = crop.id.isEmpty ? null : crop.id;
    _selectedCropEmoji = crop.emoji.isEmpty ? '🌱' : crop.emoji;
    _cropError = null;
    if (!_availablePlots.any(
      (plot) => _selectedPlotId != null
          ? plot.id == _selectedPlotId
          : plot.name == _selectedGreenhouse,
    )) {
      _selectedPlotId = null;
      _selectedGreenhouse = '';
    }
  }

  List<GreenhousePlot> get _availablePlots => _plots
      .where(
        (plot) =>
            plot.cropType.isEmpty ||
            plot.cropType.trim().toLowerCase() ==
                _selectedCrop.trim().toLowerCase(),
      )
      .toList();

  bool get _hasUnsavedChanges {
    if (_isSaved) return false;
    final cropChanged = _initialCropName == null
        ? _selectedCrop.isNotEmpty
        : _selectedCrop.toLowerCase() != _initialCropName!.toLowerCase() ||
            (_initialCropId != null && _selectedCropId != _initialCropId);
    return cropChanged ||
        _selectedGreenhouse != _initialPlot ||
        _harvestDate != _initialDate ||
        _harvestTime != _initialTime ||
        _weightController.text != _initialWeight ||
        _crateController.text != _initialCrates ||
        _quality != _initialQuality ||
        _notesController.text != _initialNotes ||
        _pickedPhotos.isNotEmpty ||
        _retainedPhotoUrls.length != _initialPhotoUrls.length ||
        List.generate(
          _retainedPhotoUrls.length,
          (index) =>
              index < _initialPhotoUrls.length &&
              _retainedPhotoUrls[index] == _initialPhotoUrls[index],
        ).any((matches) => !matches);
  }

  Future<void> _requestClose() async {
    if (!_hasUnsavedChanges) {
      Navigator.of(context).maybePop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiDiscardChanges')),
        content: Text(
          AppLocalizations.of(context)
              .message('uiYourHarvestChangesHaveNotBeenSaved'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).message('uiKeepEditing')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).message('uiDiscard')),
          ),
        ],
      ),
    );
    if ((discard ?? false) && mounted) {
      setState(() => _allowPop = true);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) Navigator.of(context).maybePop();
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _harvestDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date != null) setState(() => _harvestDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _harvestTime,
    );
    if (time != null) setState(() => _harvestTime = time);
  }

  Future<void> _addPlot() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppLocalizations.of(context).message('uiAddAGreenhouseOrPlot'),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: AppLocalizations.of(context).message('uiPlotName'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(AppLocalizations.of(context).message('uiSavePlot')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    try {
      final plotId = const Uuid().v4();
      await _repository.savePlot(
        GreenhousePlot(
          id: plotId,
          userId: _repository.userId,
          name: name,
          cropType: _selectedCrop,
          plantCount: 0,
        ),
      );
      if (mounted) {
        setState(() {
          _selectedGreenhouse = name;
          _selectedPlotId = plotId;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiUnableToSavePlot', {'value0': error}),
            ),
          ),
        );
      }
    }
  }

  Future<void> _pickPhoto() async {
    final operationL10n = AppLocalizations.of(context);
    final remaining = 3 - _retainedPhotoUrls.length - _pickedPhotos.length;
    if (remaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).message('uiYouCanAddUpToPhotos'),
          ),
        ),
      );
      return;
    }
    try {
      final picked = await ImagePicker().pickMultiImage(
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (!mounted) return;
      final accepted = <XFile>[];
      final rejected = <String>[];
      for (final file in picked) {
        final size = await file.length();
        if (!mounted) return;
        if (size > HarvestPhotoUploadService.maxFileSizeBytes) {
          rejected.add(file.name);
        } else {
          accepted.add(file);
        }
      }
      setState(() {
        _pickedPhotos.addAll(accepted.take(remaining));
      });
      if (rejected.isNotEmpty || accepted.length > remaining) {
        final messages = <String>[
          if (rejected.isNotEmpty)
            operationL10n.message(
              'deepPhotosmustbemborsmaller54b685',
              {'value0': rejected.join(', ')},
            ),
          if (accepted.length > remaining) 'You can add up to 3 photos.',
        ];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(messages.join(' '))),
        );
      }
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiUnableToAttachPhoto', {'value0': error}),
            ),
          ),
        );
      }
    }
  }

  Future<void> _saveHarvest() async {
    if (_isSubmitting) return;
    if (_selectedCrop.isEmpty) {
      setState(
        () =>
            _cropError = AppLocalizations.of(context).message('uiSelectACrop'),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).message('uiSelectACropBeforeSaving'),
          ),
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGreenhouse.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiSelectOrAddAGreenhouseOrPlot'),
          ),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final selectedPlot =
        _availablePlots.where((plot) => plot.id == _selectedPlotId).firstOrNull;
    if (_selectedPlotId != null && selectedPlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiThisCropOrPlotHasChangedSelectACurrent'),
          ),
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);

    try {
      final weight = double.parse(_weightController.text);
      final crateCount = int.parse(_crateController.text);
      final now = DateTime.now();
      final notes = _notesController.text.trim();
      final date = DateTime(
        _harvestDate.year,
        _harvestDate.month,
        _harvestDate.day,
        _harvestTime.hour,
        _harvestTime.minute,
      );
      final old = widget.harvest;
      final ownerId = _repository.userId;
      final uploadResult = await _repository.uploadPhotos(_pickedPhotos);
      if (!mounted) return;
      if (_repository.userId != ownerId) {
        throw StateError('The signed-in account changed. Reopen Log Harvest.');
      }
      final record = await _repository.saveHarvest(
        Harvest(
          id: _recordId,
          userId: _repository.userId,
          cropType: _selectedCrop,
          cropId: _selectedCropId,
          cropEmoji: _selectedCropEmoji,
          plotName: _selectedGreenhouse,
          plotId: _selectedPlotId,
          dateTime: date,
          weightKg: weight,
          crates: crateCount,
          quality: _quality,
          grade: switch (_quality) {
            'Excellent' => 'A',
            'Good' => 'B',
            _ => 'C',
          },
          notes: notes,
          photoUrls: [
            ..._retainedPhotoUrls,
            ...uploadResult.assets.map((asset) => asset.secureUrl),
          ],
          photoPublicIds: [
            ..._retainedPhotoPublicIds,
            ...uploadResult.assets.map((asset) => asset.publicId),
          ],
          status: old?.status ?? 'Collected',
          buyerId: old?.buyerId,
          pricePerKg: old?.pricePerKg ?? 0,
          totalValue: old != null && old.pricePerKg > 0
              ? old.pricePerKg * weight
              : old?.totalValue ?? 0,
          paymentStatus: old?.paymentStatus ?? 'Pending',
          paymentMethod: old?.paymentMethod ?? '',
          cycleNumber: old?.cycleNumber ?? 0,
          avgPerPlantGrams: selectedPlot != null && selectedPlot.plantCount > 0
              ? weight * 1000 / selectedPlot.plantCount
              : old?.plotId == _selectedPlotId && old?.cropId == _selectedCropId
                  ? old?.avgPerPlantGrams ?? 0
                  : 0,
          createdAt: old?.createdAt ?? now,
          updatedAt: now,
        ),
      );

      if (!mounted) return;
      setState(() {
        _isSaved = true;
        _allowPop = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            uploadResult.failures.isNotEmpty
                ? AppLocalizations.of(context)
                    .message('uiHarvestSavedButThePhotoCouldNotBeUploaded')
                : old == null
                    ? AppLocalizations.of(context)
                        .message('uiHarvestSavedSuccessfully')
                    : AppLocalizations.of(context).message('uiHarvestUpdated'),
          ),
        ),
      );
      if (widget.returnSavedHarvest) {
        Navigator.of(context).pop(record);
      } else {
        Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute<void>(
            builder: (_) => HarvestDetailPage(harvestId: record.id),
          ),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .message('uiUnableToSaveHarvest', {'value0': error}),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: _allowPop || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestClose();
      },
      child: Scaffold(
        backgroundColor: HarvestUi.backgroundTop,
        body: HarvestPageBackground(
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                HarvestAppHeader(
                  title: AppLocalizations.of(context).message('logHarvest'),
                  subtitle: AppLocalizations.of(context)
                      .message('uiRecordTodaySCollection'),
                  onBack: _requestClose,
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                      children: [
                        _banner(),
                        const SizedBox(height: 20),
                        _cropSection(),
                        const SizedBox(height: 20),
                        _formCard(),
                        const SizedBox(height: 20),
                        _qualitySection(),
                        const SizedBox(height: 20),
                        _photoSection(),
                        const SizedBox(height: 20),
                        _yieldCard(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                _bottomActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  HarvestForecast? get _pendingForecast {
    final old = widget.harvest;
    final now = DateTime.now();
    final date = DateTime(
      _harvestDate.year,
      _harvestDate.month,
      _harvestDate.day,
      _harvestTime.hour,
      _harvestTime.minute,
    );
    final pending = Harvest(
      id: old?.id ?? '__pending__',
      userId: _repository.userId,
      cropType: _selectedCrop,
      cropId: _selectedCropId,
      cropEmoji: _selectedCropEmoji,
      plotName: _selectedGreenhouse,
      plotId: _selectedPlotId,
      dateTime: date,
      weightKg: double.tryParse(_weightController.text) ?? 0,
      crates: int.tryParse(_crateController.text) ?? 0,
      quality: _quality,
      grade: '',
      notes: '',
      photoUrls: const [],
      status: 'Collected',
      buyerId: null,
      pricePerKg: 0,
      totalValue: 0,
      paymentStatus: 'Pending',
      paymentMethod: '',
      cycleNumber: 0,
      avgPerPlantGrams: 0,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    return HarvestPredictionEngine.forecast([
      ..._harvests.where((item) => item.id != old?.id),
      pending,
    ])
        .where(
          (item) => item.matches(pending),
        )
        .firstOrNull;
  }

  Widget _banner() {
    return HarvestHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HarvestSmallCaps(
            '${_harvestDate.year == DateTime.now().year && _harvestDate.month == DateTime.now().month && _harvestDate.day == DateTime.now().day ? AppLocalizations.of(context).message("uiTODAY") : AppLocalizations.of(context).message("uiHARVEST")} • ${_isoDate(_harvestDate)}',
            color: Colors.white,
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context).message('uiNewHarvestEntry'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context)
                .message('uiFillInTheDetailsBelowToSaveThisCollection'),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _cropSection() {
    final visible = _visibleCropCards;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HarvestSectionHeading(
          title: AppLocalizations.of(context).message('uiWhichCrop'),
        ),
        Row(
          children: [
            for (var index = 0; index < visible.length; index++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: _cropTile(visible[index]),
                ),
              ),
            Expanded(child: _moreCropTile()),
          ],
        ),
        if (_cropError != null) ...[
          const SizedBox(height: 5),
          Text(
            _cropError!,
            style: const TextStyle(color: Colors.red, fontSize: 11),
          ),
        ],
        if (_cropLoadError != null) ...[
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).message(
                    'uiCouldNotLoadCrops',
                    {'value0': _cropLoadError},
                  ),
                  style: const TextStyle(color: Colors.red, fontSize: 11),
                ),
              ),
              TextButton(
                onPressed: _reloadCrops,
                child: Text(AppLocalizations.of(context).message('retry')),
              ),
            ],
          ),
        ],
      ],
    );
  }

  List<CropLibraryCrop> get _cropChoices {
    final choices = [..._crops];
    for (final plot in _plots) {
      final name = plot.cropType.trim();
      if (name.isNotEmpty &&
          !choices.any(
            (crop) => crop.name.trim().toLowerCase() == name.toLowerCase(),
          )) {
        choices.add(
          CropLibraryCrop(
            id: '',
            userId: _repository.userId,
            name: name,
            emoji: '??',
          ),
        );
      }
    }
    return choices;
  }

  List<CropLibraryCrop> get _visibleCropCards {
    final visible = _cropChoices.take(3).toList();
    var selected = _findSelectedCrop(_cropChoices);
    if (selected == null && _selectedCrop.isNotEmpty) {
      selected = CropLibraryCrop(
        id: _selectedCropId ?? '',
        name: _selectedCrop,
        emoji: _selectedCropEmoji,
        userId: _repository.userId,
      );
    }
    if (selected != null && !visible.any((crop) => crop.id == selected!.id)) {
      if (visible.length == 3) {
        visible[2] = selected;
      } else {
        visible.add(selected);
      }
    }
    return visible;
  }

  Widget _cropTile(CropLibraryCrop crop) {
    final selected = crop.id == _selectedCropId ||
        (_findSelectedCrop(_crops) == null &&
            crop.name.toLowerCase() == _selectedCrop.toLowerCase());
    return GestureDetector(
      onTap: () => setState(() => _selectCrop(crop)),
      child: Container(
        height: 94,
        decoration: BoxDecoration(
          color: selected ? HarvestUi.green : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: selected ? null : const [HarvestUi.cardShadow],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(crop.emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 7),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                crop.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : HarvestUi.greenDark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _moreCropTile() => GestureDetector(
        onTap: _openCropPicker,
        child: CustomPaint(
          painter: _DashedRoundedBorderPainter(),
          child: Container(
            height: 94,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_rounded, color: HarvestUi.green, size: 25),
                const SizedBox(height: 5),
                Text(
                  AppLocalizations.of(context).message('uiMore'),
                  style: const TextStyle(
                    color: HarvestUi.green,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Future<void> _reloadCrops() async {
    try {
      final crops = await _repository.loadCropLibrary();
      if (!mounted) return;
      setState(() {
        _cropLoadError = null;
        _crops
          ..clear()
          ..addAll(crops);
      });
    } on Object catch (error) {
      if (mounted) setState(() => _cropLoadError = error.toString());
    }
  }

  Future<void> _openCropPicker() async {
    final choices = [..._cropChoices];
    final selected = _findSelectedCrop(choices);
    if (selected == null && _selectedCrop.isNotEmpty) {
      choices.add(
        CropLibraryCrop(
          id: _selectedCropId ?? '',
          name: _selectedCrop,
          emoji: _selectedCropEmoji,
          userId: _repository.userId,
        ),
      );
    }
    final crop = await showModalBottomSheet<CropLibraryCrop>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CropPickerSheet(
        crops: choices,
        selectedId: _selectedCropId,
        selectedName: _selectedCrop,
        onAddCustom: () async {
          Navigator.of(context).pop();
          await _addCustomCrop();
        },
      ),
    );
    if (crop != null && mounted) {
      setState(() => _selectCrop(crop));
    }
  }

  Future<void> _addCustomCrop() async {
    final crop = await showDialog<CropLibraryCrop>(
      context: context,
      builder: (context) => _CustomCropDialog(
        existingNames: _crops.map((item) => item.name).toList(),
        saveCrop: _repository.saveCustomCrop,
      ),
    );
    if (crop == null || !mounted) return;
    setState(() {
      if (!_crops.any((item) => item.id == crop.id)) _crops.add(crop);
      _selectCrop(crop);
    });
  }

  Widget _formCard() {
    return HarvestCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(AppLocalizations.of(context).message('uiGreenhousePlot')),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: HarvestUi.greenLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _availablePlots.any(
                        (plot) => plot.id == _selectedPlotId,
                      )
                          ? _selectedPlotId
                          : null,
                      hint: Text(
                        _selectedGreenhouse.isEmpty
                            ? AppLocalizations.of(context)
                                .message('uiSelectOrAddAPlot')
                            : _selectedGreenhouse,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: HarvestUi.green,
                      ),
                      style: const TextStyle(
                        color: HarvestUi.greenDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      items: [
                        ..._availablePlots.map(
                          (plot) => DropdownMenuItem(
                            value: plot.id,
                            child: Text(
                              plot.cropType.isEmpty
                                  ? plot.name
                                  : '${plot.name} • ${plot.cropType}',
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: '__add_new_plot__',
                          child: Text(
                            AppLocalizations.of(context)
                                .message('uiAddNewPlot'),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        if (value == '__add_new_plot__') {
                          _addPlot();
                          return;
                        }
                        final plot = _availablePlots.firstWhere(
                          (item) => item.id == value,
                        );
                        setState(() {
                          _selectedPlotId = plot.id;
                          _selectedGreenhouse = plot.name;
                          if (plot.cropType.isNotEmpty) {
                            final crop = _crops.where(
                              (item) =>
                                  item.name.toLowerCase() ==
                                  plot.cropType.toLowerCase(),
                            );
                            if (crop.isNotEmpty) _selectCrop(crop.first);
                          }
                        });
                      },
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: AppLocalizations.of(context)
                    .message('uiAddGreenhouseOrPlot'),
                onPressed: _addPlot,
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: HarvestUi.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _valueField(
                  label: AppLocalizations.of(context).message('date'),
                  value: _isoDate(_harvestDate),
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _valueField(
                  label: AppLocalizations.of(context).message('uiTime'),
                  value: _timeString(_harvestTime),
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _editableField(
                  label: AppLocalizations.of(context).message('uiWeight'),
                  controller: _weightController,
                  suffix: 'kg',
                  decimal: true,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _editableField(
                  label: AppLocalizations.of(context).message('uiCrates'),
                  controller: _crateController,
                  suffix: AppLocalizations.of(context).message('uiUnits'),
                  decimal: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qualitySection() {
    const qualities = ['Excellent', 'Good', 'Fair'];
    return Column(
      children: [
        HarvestSectionHeading(
          title: AppLocalizations.of(context).message('uiQualityCondition'),
        ),
        HarvestCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: qualities.map((quality) {
                  final selected = _quality == quality;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: quality == qualities.last ? 0 : 7,
                      ),
                      child: GestureDetector(
                        onTap: () => setState(() => _quality = quality),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected
                                ? HarvestUi.green
                                : HarvestUi.greenLight,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            quality,
                            style: TextStyle(
                              color:
                                  selected ? Colors.white : HarvestUi.greenDark,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              _fieldLabel(
                AppLocalizations.of(context)
                    .message('fertilizerInventoryNotes'),
              ),
              TextFormField(
                key: const Key('harvest-notes'),
                controller: _notesController,
                enabled: !_isSubmitting,
                maxLines: 3,
                style: const TextStyle(
                  color: HarvestUi.greenDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: HarvestUi.greenLight,
                  hintText: AppLocalizations.of(context)
                      .message('uiAddANoteAboutThisHarvest'),
                  hintStyle:
                      const TextStyle(color: HarvestUi.muted, fontSize: 11),
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _photoSection() {
    final photoCount = _retainedPhotoUrls.length + _pickedPhotos.length;
    final photoTiles = <Widget>[
      for (var index = 0; index < _retainedPhotoUrls.length; index++) ...[
        _savedPhotoTile(index),
        const SizedBox(width: 10),
      ],
      for (var index = 0; index < _pickedPhotos.length; index++) ...[
        _pickedPhotoTile(index),
        if (index != _pickedPhotos.length - 1) const SizedBox(width: 10),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HarvestSectionHeading(
          title: AppLocalizations.of(context).message('uiAddPhotos'),
        ),
        SizedBox(
          height: 104,
          child: photoCount == 0
              ? Row(
                  children: [
                    const Expanded(
                      child: _PhotoPlaceholder(
                        gradient: [Color(0xFFBDE9C4), Color(0xFF4CAF50)],
                        emoji: '🍅',
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: _PhotoPlaceholder(
                        gradient: [Color(0xFFE7F189), Color(0xFF55A64D)],
                        emoji: '🧺',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _addPhotoTile()),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: photoTiles,
                      ),
                    ),
                    if (photoCount < 3) const SizedBox(width: 10),
                    if (photoCount < 3)
                      SizedBox(width: 104, child: _addPhotoTile()),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _savedPhotoTile(int index) => SizedBox(
        width: 104,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                _retainedPhotoUrls[index],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _photoFallback(),
              ),
            ),
            Positioned(
              top: 5,
              right: 5,
              child: _photoRemoveButton(
                () => setState(() {
                  _retainedPhotoUrls.removeAt(index);
                  _retainedPhotoPublicIds.removeAt(index);
                }),
              ),
            ),
          ],
        ),
      );

  Widget _pickedPhotoTile(int index) => SizedBox(
        width: 104,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: photo_thumbnail.harvestPhotoThumbnail(
                _pickedPhotos[index],
              ),
            ),
            Positioned(
              top: 5,
              right: 5,
              child: _photoRemoveButton(
                () => setState(() => _pickedPhotos.removeAt(index)),
              ),
            ),
          ],
        ),
      );

  Widget _photoRemoveButton(VoidCallback onRemove) => Material(
        color: Colors.black54,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onRemove,
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.close, color: Colors.white, size: 16),
          ),
        ),
      );

  Widget _photoFallback() => ColoredBox(
        color: const Color(0xFFEAF1E7),
        child: Center(
          child: Text(
            AppLocalizations.of(context).inlineText('📷'),
            style: const TextStyle(fontSize: 24),
          ),
        ),
      );

  Widget _addPhotoTile() => GestureDetector(
        onTap: _pickPhoto,
        child: CustomPaint(
          painter: _DashedRoundedBorderPainter(),
          child: Container(
            height: 104,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_rounded,
                  color: HarvestUi.green,
                  size: 25,
                ),
                const SizedBox(height: 3),
                Text(
                  AppLocalizations.of(context).message('add'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: HarvestUi.green,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _yieldCard() {
    final forecast = _pendingForecast;
    return HarvestCard(
      color: HarvestUi.cream,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9B2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.bar_chart_rounded, color: HarvestUi.amber),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)
                      .message('uiYieldPredictionUpdate'),
                  style: const TextStyle(
                    color: Color(0xFF8A4B08),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      color: Color(0xFF9B6B2B),
                      fontSize: 11,
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(
                        text: forecast == null
                            ? AppLocalizations.of(context).message(
                                'uiRecordAnotherHarvestInThisPlotBeforeACycle',
                                {'value0': _selectedCrop},
                              )
                            : AppLocalizations.of(context).message(
                                'uiBasedOnHarvestSTheNextCollectionIsEstimated',
                                {
                                    'value0': forecast.sampleCount,
                                    'value1': _selectedCrop,
                                  }),
                      ),
                      if (forecast != null) ...[
                        TextSpan(
                          text: _isoDate(forecast.nextDate),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).message('uiWith'),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context)
                              .message('uiKgeea411', {
                            'value0':
                                forecast.averageYieldKg.toStringAsFixed(1),
                          }),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [HarvestUi.cardShadow],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: OutlinedButton(
                onPressed: _requestClose,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: HarvestUi.green,
                  side: const BorderSide(color: HarvestUi.green),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Icon(Icons.close_rounded),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HarvestPrimaryButton(
                label: _isSubmitting
                    ? AppLocalizations.of(context).message('uiSavingHarvest')
                    : AppLocalizations.of(context).message('uiSaveHarvest'),
                onPressed: _isSubmitting ? null : _saveHarvest,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          color: HarvestUi.muted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _valueField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 48,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: HarvestUi.greenLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              value,
              style: const TextStyle(
                color: HarvestUi.greenDark,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _editableField({
    required String label,
    required TextEditingController controller,
    required String suffix,
    required bool decimal,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        TextFormField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          validator: (value) {
            final parsed = decimal
                ? double.tryParse(value ?? '')
                : int.tryParse(value ?? '');
            return parsed == null || !parsed.isFinite || parsed <= 0
                ? AppLocalizations.of(context)
                    .message('uiEnterAValid', {'value0': label})
                : null;
          },
          style: const TextStyle(
            color: HarvestUi.greenDark,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: HarvestUi.greenLight,
            suffixText: suffix,
            suffixStyle: const TextStyle(
              color: HarvestUi.muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  String _isoDate(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  String _timeString(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({
    required this.gradient,
    required this.emoji,
  });

  final List<Color> gradient;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 30))),
    );
  }
}

class _DashedRoundedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(16),
        ),
      );
    final paint = Paint()
      ..color = HarvestUi.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 5).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedBorderPainter oldDelegate) =>
      false;
}

class _CropPickerSheet extends StatefulWidget {
  const _CropPickerSheet({
    required this.crops,
    required this.selectedId,
    required this.selectedName,
    required this.onAddCustom,
  });

  final List<CropLibraryCrop> crops;
  final String? selectedId;
  final String selectedName;
  final Future<void> Function() onAddCustom;

  @override
  State<_CropPickerSheet> createState() => _CropPickerSheetState();
}

class _CropPickerSheetState extends State<_CropPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final availableHeight =
        screenHeight - MediaQuery.viewInsetsOf(context).bottom;
    final filtered = widget.crops
        .where((crop) => crop.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return SafeArea(
      child: Container(
        height: availableHeight < screenHeight * 0.82
            ? availableHeight
            : screenHeight * 0.82,
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDDE5DD),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              AppLocalizations.of(context).message('uiBrowseAllCrops'),
              style: const TextStyle(
                color: HarvestUi.greenDark,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('cropLibrarySearch'),
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).message('uiSearchCrops'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
                filled: true,
                fillColor: HarvestUi.greenLight,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: widget.onAddCustom,
                icon: const Icon(Icons.add_circle_outline),
                label: Text(
                  AppLocalizations.of(context).message('uiAddCustomCrop'),
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppLocalizations.of(context)
                                .message('uiNoCropsFound'),
                            style: const TextStyle(color: HarvestUi.muted),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.tonal(
                            onPressed: widget.onAddCustom,
                            child: Text(
                              AppLocalizations.of(context)
                                  .message('uiAddCustomCrop'),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, color: HarvestUi.greenLight),
                      itemBuilder: (context, index) {
                        final crop = filtered[index];
                        final selected = crop.id == widget.selectedId ||
                            (widget.selectedId == null &&
                                crop.name.toLowerCase() ==
                                    widget.selectedName.toLowerCase());
                        return Material(
                          color: Colors.white,
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 6),
                            leading: Text(
                              crop.emoji,
                              style: const TextStyle(fontSize: 25),
                            ),
                            title: Text(
                              crop.name,
                              style: TextStyle(
                                color: selected
                                    ? HarvestUi.green
                                    : HarvestUi.greenDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            trailing: selected
                                ? const Icon(
                                    Icons.check_circle,
                                    color: HarvestUi.green,
                                  )
                                : null,
                            onTap: () => Navigator.pop(context, crop),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomCropDialog extends StatefulWidget {
  const _CustomCropDialog({
    required this.existingNames,
    required this.saveCrop,
  });

  final List<String> existingNames;
  final Future<CropLibraryCrop> Function({
    required String name,
    required String emoji,
  }) saveCrop;

  @override
  State<_CustomCropDialog> createState() => _CustomCropDialogState();
}

class _CustomCropDialogState extends State<_CustomCropDialog> {
  static const _emojis = [
    '🌱',
    '🍅',
    '🥒',
    '🫑',
    '🥬',
    '🌶️',
    '🍆',
    '🌿',
    '🍓',
    '🫚',
    '🌽',
    '🥕',
    '🫘',
  ];

  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _emoji = '🌱';
  String? _saveError;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.length < 2 || name.length > 30) {
      return AppLocalizations.of(context)
          .message('uiEnterACropNameBetweenAndCharacters');
    }
    if (widget.existingNames.any(
      (existing) => existing.trim().toLowerCase() == name.toLowerCase(),
    )) {
      return AppLocalizations.of(context)
          .message('uiACropWithThisNameAlreadyExists');
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final crop = await widget.saveCrop(
        name: _nameController.text.trim(),
        emoji: _emoji,
      );
      if (mounted) Navigator.pop(context, crop);
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _saveError = AppLocalizations.of(context)
              .message('uiCouldNotSaveCrop', {'value0': error}),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiAddCustomCrop')),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 360,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    key: const Key('customCropName'),
                    controller: _nameController,
                    autofocus: true,
                    maxLength: 30,
                    onChanged: (_) => setState(() => _saveError = null),
                    validator: _validateName,
                    decoration: InputDecoration(
                      labelText:
                          AppLocalizations.of(context).message('uiCropName'),
                      hintText:
                          AppLocalizations.of(context).message('uiEnterAName'),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    AppLocalizations.of(context)
                        .message('uiChooseAnEmojiOptional'),
                    style: const TextStyle(
                      color: HarvestUi.greenDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final emoji in _emojis)
                        ChoiceChip(
                          label: Text(emoji),
                          selected: _emoji == emoji,
                          onSelected: (_) => setState(() => _emoji = emoji),
                          showCheckmark: false,
                          selectedColor: HarvestUi.greenLight,
                        ),
                    ],
                  ),
                  if (_saveError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _saveError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    _saveError == null
                        ? AppLocalizations.of(context).message('uiSaveCrop')
                        : AppLocalizations.of(context).message('retry'),
                  ),
          ),
        ],
      );
}
