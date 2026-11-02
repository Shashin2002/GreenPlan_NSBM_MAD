import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../task_management/descrition.dart';
import '../data/firestore_fertilizer_recipe_repository.dart';
import '../domain/fertilizer_feeding_entry.dart';
import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';
import '../domain/fertilizer_schedule_repository.dart';
import 'fertilizer_mix_calculator_page.dart';

const _green = Color(0xFF2E7D32);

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
    super.key,
  });
  final FertilizerScheduleRepository repository;
  final FertilizerRecipeRepository? recipeRepository;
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

  Future<void> _edit(
    List<FeedingCrop> crops, {
    FertilizerFeedingEntry? entry,
  }) async {
    if (!_valid || _opening) return;
    _opening = true;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _FeedingForm(
          repository: widget.repository,
          crops: crops,
          cropId: entry?.cropId ?? _cropId,
          entry: entry,
        ),
      ),
    );
    _opening = false;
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
          title: Text('$verb?'),
          content: Text(
              '${entry.product.displayName}\n${DateFormat.yMMMd().add_jm().format(entry.scheduledAt.toLocal())}\n'
              'This is an explicit schedule status change. It does not change inventory or crop task progress.'),
          actions: [
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Go back'),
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
              content: const Text(
                'Change was not confirmed. Check your connection and retry.',
              ),
              action: SnackBarAction(
                label: 'Retry',
                onPressed: () => _transition(entry, status),
              ),
            ),
          );
        }
      }
    }
    if (mounted) setState(() => _busy.remove(entry.id));
  }

  @override
  Widget build(BuildContext context) => Theme(
        data: _scheduleTheme(context),
        child: Scaffold(
          backgroundColor: const Color(0xFFF1F8E9),
          appBar: AppBar(
            title: const Text('Fertilizer Schedule', maxLines: 2),
            toolbarHeight: 56 * MediaQuery.textScalerOf(context).scale(1),
            backgroundColor: _green,
            foregroundColor: Colors.white,
          ),
          body: !_active
              ? const Center(
                  child: Text(
                    'Your account changed. Return Home to reopen your schedule.',
                  ),
                )
              : FutureBuilder<List<FeedingCrop>>(
                  future: _crops,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return _error(
                        'Crop plans could not be loaded. A connection is required.',
                        () => setState(_reload),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final crops = snapshot.data!;
                    if (crops.isEmpty) {
                      return _error(
                        'No saved crop plans yet. Create and save a plan in Designer first.',
                        () {
                          Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => const AgriculturePage(),
                            ),
                          );
                        },
                        action: 'Open Designer',
                      );
                    }
                    final selected =
                        crops.any((c) => c.id == _cropId) ? _cropId : null;
                    return StreamBuilder<FeedingListing>(
                      stream: _entries,
                      builder: (context, data) {
                        final entries = data.data?.entries
                                .where(
                                  (e) =>
                                      selected == null || e.cropId == selected,
                                )
                                .toList() ??
                            [];
                        return ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Text(
                              'Plan your next feeding',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: const Color(0xFF1B5E20),
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Enter quantities from your own plan or product label. Mixing and saving recipes never complete a feeding.',
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              initialValue: selected,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Crop plan',
                                border: OutlineInputBorder(),
                              ),
                              items: [
                                const DropdownMenuItem<String>(
                                  child: Text('All crop plans'),
                                ),
                                ...crops.map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.name),
                                  ),
                                ),
                              ],
                              onChanged: (id) => setState(() => _cropId = id),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: () => _edit(crops),
                              icon: const Icon(Icons.add),
                              label: const Text('Add feeding'),
                            ),
                            TextButton.icon(
                              onPressed: () => setState(_reload),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh plans and entries'),
                            ),
                            if (data.hasError)
                              _error(
                                'Schedule could not be loaded.',
                                () => setState(_reload),
                              )
                            else if (!data.hasData)
                              const Center(child: CircularProgressIndicator())
                            else ...[
                              if (data.data!.fromCache)
                                const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Text(
                                    'Cached schedule — may not reflect current cloud data. Changes require a connection.',
                                  ),
                                ),
                              if (entries.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Text(
                                    'No feeding entries for this selection.',
                                  ),
                                ),
                              if (data.data!.hasPendingWrites)
                                const Text(
                                  'Pending changes — not yet confirmed by the server.',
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
      );

  Widget _error(
    String message,
    VoidCallback retry, {
    String action = 'Retry',
  }) =>
      SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 12),
            TextButton(onPressed: retry, child: Text(action)),
          ],
        ),
      ));

  Widget _card(
    FertilizerFeedingEntry entry,
    List<FeedingCrop> crops, {
    bool pending = false,
  }) {
    final matches = crops.where((c) => c.id == entry.cropId);
    final available = matches.isNotEmpty;
    final busy = _busy.contains(entry.id) || pending;
    final calc = entry.calculation;
    final p = entry.parameters;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              entry.labelAt(DateTime.now()),
              style: const TextStyle(
                color: Color(0xFF1B5E20),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              entry.product.displayName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(available ? matches.first.name : 'Crop plan unavailable'),
            Text(
              '${DateFormat.yMMMd().add_jm().format(entry.scheduledAt.toLocal())} · device local time',
            ),
            Text('Selected UTC offset: ${entry.utcOffsetMinutes} minutes'),
            const Divider(),
            Text(
              '${p.plantCount} plants · ${p.waterPerPlantMl} ml/plant · ${p.concentrationGramsPerLitre} g/L · ${p.tankCapacityLitres} L tank',
            ),
            Text(
              '${calc.waterLitres} L water · ${calc.fertilizerGrams} g fertilizer\n${calc.totalBatches} batches · ${calc.additionalRefills} additional refills',
            ),
            for (var i = 0; i < calc.batches.length; i++)
              Text(
                'Batch ${i + 1}: ${calc.batches[i].waterLitres} L water, ${calc.batches[i].fertilizerGrams} g fertilizer',
              ),
            if (entry.notes.isNotEmpty) Text(entry.notes),
            const SizedBox(height: 8),
            if (busy)
              Semantics(
                label: 'Waiting for confirmation or server acknowledgement',
                child: const LinearProgressIndicator(),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: busy || !available
                      ? null
                      : () {
                          if (!_valid) return;
                          Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => FertilizerMixCalculatorPage(
                                initialValues: p,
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
                  label: const Text('Open mix calculator'),
                ),
                if (entry.status == FeedingStatus.scheduled) ...[
                  TextButton(
                    onPressed: busy || !available
                        ? null
                        : () => _edit(crops, entry: entry),
                    child: const Text('Edit feeding'),
                  ),
                  TextButton(
                    onPressed: busy || !available
                        ? null
                        : () => _transition(entry, FeedingStatus.cancelled),
                    child: const Text('Cancel feeding'),
                  ),
                  FilledButton(
                    onPressed: busy || !available
                        ? null
                        : () => _transition(entry, FeedingStatus.completed),
                    child: const Text('Mark completed'),
                  ),
                ],
              ],
            ),
          ],
        ),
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
  late final List<TextEditingController> _fields;
  late String _crop;
  late FertilizerProduct _product;
  DateTime? _date;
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
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date ?? now),
    );
    if (time == null || !mounted) return;
    setState(
      () => _date =
          DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  Future<void> _save() async {
    if (_saving ||
        _confirming ||
        !widget.repository.isCurrentOwner ||
        !_form.currentState!.validate()) {
      return;
    }
    if (_date == null) {
      setState(() => _error = 'Choose a scheduled date and time.');
      return;
    }
    _confirming = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: _scheduleTheme(context),
        child: AlertDialog(
          title: const Text('Confirm scheduled time'),
          content: Text('${DateFormat.yMMMd().add_jm().format(_date!)}\n'
              'Device local time, UTC offset ${_date!.timeZoneOffset.inMinutes} minutes.\n'
              'UTC instant: ${_date!.toUtc().toIso8601String()}\n'
              'Check the offset, especially around daylight-saving clock changes.'),
          actions: [
            TextButton(
                autofocus: true,
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Go back')),
            FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Confirm date and save')),
          ],
        ),
      ),
    );
    _confirming = false;
    if (!mounted || !widget.repository.isCurrentOwner || confirmed != true)
      return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository.save(
        FertilizerFeedingEntry(
          id: _id,
          cropId: _crop,
          product: _product,
          parameters: FertilizerMixParameters(
            plantCount: int.parse(_fields[0].text.trim()),
            waterPerPlantMl: double.parse(_fields[1].text.trim()),
            concentrationGramsPerLitre: double.parse(_fields[2].text.trim()),
            tankCapacityLitres: double.parse(_fields[3].text.trim()),
          ),
          scheduledAt: _date!.toUtc(),
          utcOffsetMinutes: _date!.timeZoneOffset.inMinutes,
          notes: _fields[4].text.trim(),
        ),
        create: widget.entry == null,
      );
      if (mounted && widget.repository.isCurrentOwner) Navigator.pop(context);
    } on Object {
      if (mounted && widget.repository.isCurrentOwner) {
        setState(
          () => _error =
              'Save was not confirmed. Check your connection or refresh the plan, then retry.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
        data: _scheduleTheme(context),
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.entry == null ? 'Add feeding' : 'Edit feeding'),
            backgroundColor: _green,
            foregroundColor: Colors.white,
          ),
          backgroundColor: const Color(0xFFF1F8E9),
          body: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Use quantities from your approved plan or product label. No dose is recommended here.',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _crop,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Crop plan'),
                  items: widget.crops
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: _saving || widget.entry != null
                      ? null
                      : (v) => setState(() => _crop = v!),
                ),
                DropdownButtonFormField<FertilizerProduct>(
                  initialValue: _product,
                  isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Fertilizer product'),
                  items: FertilizerProduct.values
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(p.displayName),
                        ),
                      )
                      .toList(),
                  onChanged:
                      _saving ? null : (v) => setState(() => _product = v!),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _date == null
                        ? 'Choose date and time'
                        : DateFormat.yMMMd().add_jm().format(_date!),
                  ),
                ),
                if (_date != null)
                  Text(
                    'Device local time · UTC offset ${_date!.timeZoneOffset.inMinutes} minutes\nStored instant: ${_date!.toUtc().toIso8601String()}',
                  ),
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextFormField(
                      controller: _fields[i],
                      enabled: !_saving,
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: i != 0),
                      decoration: InputDecoration(
                        labelText: [
                          'Plant count',
                          'Water per plant (ml)',
                          'Concentration (g/L)',
                          'Tank capacity (L)',
                        ][i],
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (i == 0) {
                          return FertilizerMixValidator.plantCount(value);
                        }
                        final error = FertilizerMixValidator.positiveDecimal(
                          value,
                          fieldName: 'quantity',
                        );
                        if (error != null) return error;
                        final v = double.parse(value!.trim());
                        return i == 2 && (v < 0.5 || v > 4)
                            ? 'Enter a concentration from 0.5 to 4 g/L.'
                            : null;
                      },
                    ),
                  ),
                TextFormField(
                  controller: _fields[4],
                  enabled: !_saving,
                  maxLength: 2000,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_error != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(_error!,
                        style: const TextStyle(color: Colors.red)),
                  ),
                if (_saving)
                  const LinearProgressIndicator(
                    semanticsLabel: 'Waiting for server acknowledgement',
                  ),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(
                    _saving
                        ? 'Waiting for cloud confirmation…'
                        : _error == null
                            ? 'Save feeding'
                            : 'Retry save',
                  ),
                ),
                const Text(
                  'A connection is required to validate the crop and confirm changes. Saving does not record application or change inventory.',
                ),
              ],
            ),
          ),
        ),
      );
}
