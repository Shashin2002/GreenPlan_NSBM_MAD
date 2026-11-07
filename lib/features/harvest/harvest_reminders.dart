import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'data/harvest_models.dart';
import 'data/harvest_notification_service.dart';
import 'data/harvest_repository.dart';

Future<void> showHarvestReminders(
  BuildContext context, {
  Harvest? harvest,
  DateTime? predictedDate,
}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _HarvestRemindersDialog(
        harvest: harvest,
        predictedDate: predictedDate,
      ),
    );

class _HarvestRemindersDialog extends StatefulWidget {
  const _HarvestRemindersDialog({this.harvest, this.predictedDate});

  final Harvest? harvest;
  final DateTime? predictedDate;

  @override
  State<_HarvestRemindersDialog> createState() =>
      _HarvestRemindersDialogState();
}

class _HarvestRemindersDialogState extends State<_HarvestRemindersDialog> {
  final HarvestRepository _repository = HarvestRepository.instance;
  String? _error;
  bool _saving = false;

  Future<void> _addReminder() async {
    final now = DateTime.now();
    final suggestedDate = widget.predictedDate ??
        widget.harvest?.dateTime ??
        now.add(const Duration(days: 7));
    final predictedDate = await showDatePicker(
      context: context,
      initialDate: suggestedDate.isBefore(now) ? now : suggestedDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (predictedDate == null || !mounted) return;
    final leadTime = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Reminder lead time'),
        children: [
          for (final days in [0, 1, 2, 3])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, days),
              child: Text(days == 0 ? 'On harvest day' : '$days day(s) before'),
            ),
        ],
      ),
    );
    if (leadTime == null || !mounted) return;
    final date = DateTime(
      predictedDate.year,
      predictedDate.month,
      predictedDate.day,
      6,
      30,
    );
    final remindAt = date.subtract(Duration(days: leadTime));
    if (!remindAt.isAfter(DateTime.now())) {
      setState(() => _error = 'Choose a future reminder time.');
      return;
    }
    final id = const Uuid().v4();
    final reminder = HarvestReminder(
      id: id,
      userId: _repository.userId,
      harvestId: widget.harvest?.id,
      predictedDate: date,
      remindAt: remindAt,
      leadTimeDays: leadTime,
      enabled: true,
      cropType: widget.harvest?.cropType ?? 'Harvest',
      plotName: widget.harvest?.plotName ?? '',
    );
    await _save(reminder);
  }

  Future<void> _save(HarvestReminder reminder) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repository.saveReminder(reminder);
      try {
        if (reminder.enabled) {
          await HarvestNotificationService.instance.schedule(reminder);
        } else {
          await HarvestNotificationService.instance.cancel(reminder.id);
        }
      } on Object catch (error) {
        if (mounted) {
          setState(
            () => _error =
                'Reminder saved, but its device notification could not be updated: $error',
          );
        }
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = 'Unable to save reminder: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Harvest reminders'),
        content: SizedBox(
          width: 420,
          child: StreamBuilder<List<HarvestReminder>>(
            stream: _repository.watchReminders(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('Could not load reminders: ${snapshot.error}');
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final reminders = snapshot.data!
                ..sort((a, b) => a.remindAt.compareTo(b.remindAt));
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (reminders.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text('No reminders have been scheduled.'),
                    ),
                  for (final reminder in reminders)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${reminder.cropType} • ${reminder.plotName}',
                      ),
                      subtitle: Text(
                        '${reminder.remindAt.toLocal()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: reminder.enabled,
                            onChanged: _saving
                                ? null
                                : (enabled) => _save(
                                      reminder.copyWith(enabled: enabled),
                                    ),
                          ),
                          IconButton(
                            tooltip: 'Delete reminder',
                            onPressed: _saving
                                ? null
                                : () async {
                                    try {
                                      await _repository
                                          .deleteReminder(reminder.id);
                                      await HarvestNotificationService.instance
                                          .cancel(reminder.id);
                                    } on Object catch (error) {
                                      if (mounted) {
                                        setState(() {
                                          _error =
                                              'Unable to delete reminder: $error';
                                        });
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ),
                  if (_error != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (kIsWeb ||
                      Theme.of(context).platform == TargetPlatform.linux ||
                      Theme.of(context).platform == TargetPlatform.windows ||
                      Theme.of(context).platform == TargetPlatform.macOS)
                    const Text(
                      'Device notifications are available on Android and iOS.',
                      style: TextStyle(fontSize: 12),
                    ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: _saving ? null : _addReminder,
            icon: const Icon(Icons.add_alarm),
            label: const Text('Add reminder'),
          ),
        ],
      );
}
