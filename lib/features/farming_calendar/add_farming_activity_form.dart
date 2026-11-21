import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../l10n/app_localizations.dart';
import '../harvest/data/harvest_models.dart';
import '../harvest/harvest_ui.dart';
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
  int _leadMinutes = 15;
  AppLocalizations get l => AppLocalizations.of(context);
  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _id = existing?.id ?? const Uuid().v4();
    _date = existing?.predictedDate ?? widget.initialDate;
    _time = TimeOfDay.fromDateTime(
      existing?.predictedDate ?? (widget.now ?? DateTime.now)(),
    );
    _title.text = existing?.activityTitle ?? '';
    _notes.text = existing?.notes ?? '';
    _subject = existing?.subjectId;
    _remind = existing?.enabled ?? false;
    if (existing != null) {
      _leadMinutes =
          existing.predictedDate.difference(existing.remindAt).inMinutes;
    }
    _category = FarmingCategory.values
            .where((item) => item.name == existing?.activityCategory)
            .firstOrNull ??
        widget.initialCategory ??
        FarmingCategory.growth;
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
    if (_remind &&
        !date
            .subtract(Duration(minutes: _leadMinutes))
            .isAfter((widget.now ?? DateTime.now)())) {
      setState(() => _error = l.text('fcReminderFuture'));
      return;
    }
    final subject = widget.subjects.firstWhere((item) => item.id == _subject);
    final activity = HarvestReminder(
      id: _id,
      userId: widget.uid,
      harvestId: null,
      predictedDate: date,
      remindAt: date.subtract(Duration(minutes: _leadMinutes)),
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
  Widget build(BuildContext context) => Material(
        color: const Color(0xFFF7F9F8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context)
                .colorScheme
                .copyWith(primary: HarvestUi.green),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFFF1F5F2),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE1E8E2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: HarvestUi.green),
              ),
            ),
          ),
          child: SafeArea(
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
                        widget.existing == null
                            ? l.text('fcAdd')
                            : AppLocalizations.of(context).message('fcEdit'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _categoryTiles(),
                      const SizedBox(height: 14),
                      KeyedSubtree(
                        key: ValueKey(_category),
                        child: DropdownButtonFormField<FarmingCategory>(
                          key: const Key('calendar-activity-type'),
                          initialValue: _category,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l.text('fcType'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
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
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        key: const Key('calendar-activity-subject'),
                        initialValue: _subject,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l.text('fcSubject'),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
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
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                      if (_remind) ...[
                        DropdownButtonFormField<int>(
                          key: const Key('calendar-reminder-lead-time'),
                          initialValue: _leadMinutes,
                          decoration:
                              InputDecoration(labelText: l.text('fcReminders')),
                          items: [
                            for (final minutes
                                in ({0, 15, 30, 60, 1440, _leadMinutes}.toList()
                                  ..sort()))
                              DropdownMenuItem(
                                value: minutes,
                                child: Text(
                                  minutes == 0
                                      ? AppLocalizations.of(context)
                                          .message('uiAtActivityTime')
                                      : minutes == 1440
                                          ? AppLocalizations.of(context)
                                              .message('uiDayBefore')
                                          : AppLocalizations.of(context)
                                              .message(
                                              'uiMinutesBefore',
                                              {'value0': minutes},
                                            ),
                                ),
                              ),
                          ],
                          onChanged: _saving
                              ? null
                              : (value) =>
                                  setState(() => _leadMinutes = value!),
                        ),
                        const SizedBox(height: 12),
                      ],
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
                                backgroundColor: HarvestUi.green,
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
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
          ),
        ),
      );

  Widget _categoryTiles() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final type in FarmingCategory.values
              .where((type) => type != FarmingCategory.reminder))
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Semantics(
                  selected: _category == type,
                  child: Material(
                    color: _category == type ? HarvestUi.green : Colors.white,
                    borderRadius: BorderRadius.circular(13),
                    elevation: 2,
                    shadowColor: const Color(0x180D3C20),
                    child: InkWell(
                      key: Key('calendar-category-tile-${type.name}'),
                      borderRadius: BorderRadius.circular(13),
                      onTap: _saving
                          ? null
                          : () => setState(() => _category = type),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 14,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              switch (type) {
                                FarmingCategory.growth => Icons.spa_rounded,
                                FarmingCategory.watering =>
                                  Icons.water_drop_rounded,
                                FarmingCategory.fertilizer =>
                                  Icons.compost_rounded,
                                _ => Icons.agriculture_rounded,
                              },
                              color: _category == type
                                  ? Colors.white
                                  : switch (type) {
                                      FarmingCategory.watering =>
                                        const Color(0xFF00B6F0),
                                      FarmingCategory.fertilizer =>
                                        const Color(0xFFDC8A13),
                                      FarmingCategory.harvest =>
                                        const Color(0xFFFFAB10),
                                      _ => HarvestUi.green,
                                    },
                              size: 27,
                            ),
                            const SizedBox(height: 7),
                            Text(
                              l.text(categoryLabel(type)),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: _category == type
                                    ? Colors.white
                                    : const Color(0xFF223027),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
}

String categoryLabel(FarmingCategory category) => switch (category) {
      FarmingCategory.growth => 'fcGrowth',
      FarmingCategory.watering => 'fcWatering',
      FarmingCategory.fertilizer => 'fcFertilizer',
      FarmingCategory.harvest => 'fcHarvest',
      FarmingCategory.reminder => 'fcReminders'
    };
