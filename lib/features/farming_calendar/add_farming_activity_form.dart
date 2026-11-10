import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../harvest/data/harvest_models.dart';
import 'farming_activity.dart';

class AddFarmingActivityForm extends StatefulWidget {
  const AddFarmingActivityForm({
    required this.uid,
    required this.subjects,
    required this.initialDate,
    required this.onSave,
    super.key,
    this.now,
    this.existing,
    this.initialCategory,
  });
  final HarvestReminder? existing;
  final FarmingCategory? initialCategory;
  final String uid;
  final List<FarmingSubject> subjects;
  final DateTime initialDate;
  final DateTime Function()? now;
  final Future<void> Function(HarvestReminder) onSave;
  @override
  State<AddFarmingActivityForm> createState() => _AddFarmingActivityFormState();
}

class _AddFarmingActivityFormState extends State<AddFarmingActivityForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController(), _notes = TextEditingController();
  late final String _id;
  FarmingCategory _category = FarmingCategory.growth;
  String? _subject;
  late DateTime _date;
  late TimeOfDay _time;
  bool _remind = false, _saving = false;
  String? _error;
  AppLocalizations get l => AppLocalizations.of(context);
  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _id = existing?.id ?? const Uuid().v4();
    _date = existing?.predictedDate ?? widget.initialDate;
    _time = TimeOfDay.fromDateTime(existing?.predictedDate ?? (widget.now ?? DateTime.now)());
    _title.text = existing?.activityTitle ?? '';
    _notes.text = existing?.notes ?? '';
    _subject = existing?.subjectId;
    _remind = existing?.enabled ?? false;
    _category = FarmingCategory.values.where((item) => item.name == existing?.activityCategory).firstOrNull ?? widget.initialCategory ?? FarmingCategory.growth;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final date =
        DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    if (_remind && !date.isAfter((widget.now ?? DateTime.now)())) {
      setState(() => _error = l.text('fcReminderFuture'));
      return;
    }
    final subject = widget.subjects.firstWhere((item) => item.id == _subject);
    final activity = HarvestReminder(
      id: _id,
      userId: widget.uid,
      harvestId: null,
      predictedDate: date,
      remindAt: date,
      leadTimeDays: 0,
      enabled: _remind,
      cropType: subject.cropName,
      plotName: subject.name,
      activityTitle: _title.text.trim(),
      activityCategory: _category.name,
      activityStatus: widget.existing?.activityStatus ?? 'scheduled',
      subjectId: subject.id,
      notes: _notes.text.trim(),
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(activity);
      if (mounted) Navigator.pop(context, activity);
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l.text('fcSaveError');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.viewInsetsOf(context).bottom + 20,
            ),
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.text('fcAdd'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<FarmingCategory>(
                    key: const Key('calendar-activity-type'),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l.text('fcType'),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final type in FarmingCategory.values)
                        DropdownMenuItem(
                          key: Key('calendar-type-${type.name}'),
                          value: type,
                          child: Text(l.text(categoryLabel(type))),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _category = value!),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    key: const Key('calendar-activity-subject'),
                    initialValue: _subject,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l.text('fcSubject'),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final subject in widget.subjects)
                        DropdownMenuItem(
                          value: subject.id,
                          child: Text(
                            subject.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    validator: (value) =>
                        value == null ? l.text('fcSubjectRequired') : null,
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _subject = value),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    key: const Key('calendar-activity-title'),
                    controller: _title,
                    enabled: !_saving,
                    maxLength: 160,
                    decoration: InputDecoration(
                      labelText: l.text('fcActivityTitle'),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? l.text('fcTitleRequired')
                        : null,
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('calendar-activity-date'),
                        onPressed: _saving
                            ? null
                            : () async {
                                final value = await showDatePicker(
                                  context: context,
                                  initialDate: _date,
                                  firstDate: DateTime(1900),
                                  lastDate: DateTime(2100, 12, 31),
                                );
                                if (value != null && mounted) {
                                  setState(() => _date = value);
                                }
                              },
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(
                          '${l.text('fcDate')}: ${DateFormat.yMMMd(l.locale.languageCode).format(_date)}',
                        ),
                      ),
                      OutlinedButton.icon(
                        key: const Key('calendar-activity-time'),
                        onPressed: _saving
                            ? null
                            : () async {
                                final value = await showTimePicker(
                                  context: context,
                                  initialTime: _time,
                                );
                                if (value != null && mounted) {
                                  setState(() => _time = value);
                                }
                              },
                        icon: const Icon(Icons.schedule),
                        label: Text(
                          '${l.text('fcTime')}: ${_time.format(context)}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _notes,
                    enabled: !_saving,
                    maxLines: 3,
                    maxLength: 1000,
                    decoration: InputDecoration(
                      labelText: l.text('fcNotes'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.text('fcReminderToggle')),
                    value: _remind,
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _remind = value),
                  ),
                  if (_remind && kIsWeb)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        l.text('fcWebReminder'),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                              _saving ? null : () => Navigator.pop(context),
                          child: Text(l.text('fcCancel')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          key: const Key('calendar-save-activity'),
                          onPressed: _saving ? null : _save,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF138C36),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(l.text('fcSave')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

String categoryLabel(FarmingCategory category) => switch (category) {
      FarmingCategory.growth => 'fcGrowth',
      FarmingCategory.watering => 'fcWatering',
      FarmingCategory.fertilizer => 'fcFertilizer',
      FarmingCategory.harvest => 'fcHarvest',
      FarmingCategory.reminder => 'fcReminders'
    };
