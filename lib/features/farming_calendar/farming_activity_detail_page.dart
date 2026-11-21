import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../harvest/data/harvest_models.dart';
import '../harvest/data/harvest_notification_service.dart';
import '../harvest/harvest_module_navigation.dart';
import '../harvest/harvest_ui.dart';
import 'add_farming_activity_form.dart';
import 'farming_activity.dart';
import 'farming_calendar_gateway.dart';

/// A saved activity and its real completion, editing and reminder actions.
class FarmingActivityDetailPage extends StatefulWidget {
  const FarmingActivityDetailPage({
    required this.uid,
    required this.item,
    required this.subjects,
    required this.gateway,
    required this.isCurrent,
    this.onOpenSource,
    super.key,
  });

  final String uid;
  final FarmingActivity item;
  final List<FarmingSubject> subjects;
  final FarmingCalendarGateway gateway;
  final bool Function() isCurrent;
  final VoidCallback? onOpenSource;

  @override
  State<FarmingActivityDetailPage> createState() =>
      _FarmingActivityDetailPageState();
}

class _FarmingActivityDetailPageState extends State<FarmingActivityDetailPage> {
  bool _busy = false;
  String? _error;
  AppLocalizations get l => AppLocalizations.of(context);

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || !widget.isCurrent()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (mounted && widget.isCurrent()) Navigator.pop(context);
    } on Object {
      if (mounted && widget.isCurrent()) {
        setState(() => _error = l.text('fcSaveError'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _notify(HarvestReminder reminder) async {
    try {
      await HarvestNotificationService.instance.cancel(reminder.id);
      if (reminder.enabled &&
          reminder.remindAt.isAfter(DateTime.now()) &&
          reminder.activityStatus != 'completed' &&
          reminder.activityStatus != 'cancelled') {
        await HarvestNotificationService.instance.schedule(reminder);
      }
    } on Object {
      if (mounted && widget.isCurrent()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).message(
                'uiActivitySavedDeviceNotificationCouldNotBeUpdated',
              ),
            ),
          ),
        );
      }
    }
  }

  Future<void> _edit() async {
    if (_busy || !widget.isCurrent()) return;
    final reminder = widget.item.reminder!;
    final subjects = [...widget.subjects];
    if (!subjects.any((subject) => subject.id == reminder.subjectId)) {
      subjects.add(
        FarmingSubject(
          reminder.subjectId!,
          reminder.plotName,
          cropName: reminder.cropType,
        ),
      );
    }
    final saved = await showModalBottomSheet<HarvestReminder>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddFarmingActivityForm(
        uid: widget.uid,
        subjects: subjects,
        initialDate: reminder.predictedDate,
        existing: reminder,
        onSave: (value) async {
          if (!widget.isCurrent()) throw StateError('Account changed');
          await widget.gateway.save(widget.uid, value);
          if (!widget.isCurrent()) throw StateError('Account changed');
          // A saved record stays successful if device notifications are denied.
          await _notify(value);
        },
      ),
    );
    if (saved != null && mounted && widget.isCurrent()) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (_busy || !widget.isCurrent()) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiDeleteActivity')),
        content: Text(
          AppLocalizations.of(context)
              .message('uiThisActivityWillBeRemovedFromYourCalendarAnd'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.text('fcCancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).message('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      await widget.gateway.save(
        widget.uid,
        widget.item.reminder!
            .copyWith(activityStatus: 'cancelled', enabled: false),
      );
      await _notify(widget.item.reminder!.copyWith(enabled: false));
    });
  }

  Future<void> _complete() => _run(() async {
        final item = widget.item;
        await widget.gateway.setCompleted(
          widget.uid,
          item,
          completed: !item.completed,
        );
        if (item.reminder != null && widget.isCurrent()) {
          await _notify(
            item.reminder!.copyWith(
              activityStatus: item.completed ? 'scheduled' : 'completed',
            ),
          );
        }
      });

  Color _color(FarmingCategory category) => switch (category) {
        FarmingCategory.growth => const Color(0xFF42A116),
        FarmingCategory.watering => const Color(0xFF00A5E8),
        FarmingCategory.fertilizer => const Color(0xFFDA841A),
        FarmingCategory.harvest => const Color(0xFFFF9F0D),
        FarmingCategory.reminder => HarvestUi.green,
      };

  IconData _icon(FarmingCategory category) => switch (category) {
        FarmingCategory.growth => Icons.spa_rounded,
        FarmingCategory.watering => Icons.water_drop_rounded,
        FarmingCategory.fertilizer => Icons.compost_rounded,
        FarmingCategory.harvest => Icons.agriculture_rounded,
        FarmingCategory.reminder => Icons.notifications_none_rounded,
      };

  String get _heroAsset {
    final crop =
        '${widget.item.reminder?.cropType ?? ''} ${widget.item.subject}'
            .toLowerCase();
    if (crop.contains('tomato')) return 'assets/dashboard_tomato.png';
    if (crop.contains('cucumber')) return 'assets/dashboard_cucumber.png';
    return 'assets/dashboard_crops.png';
  }

  String get _reminderText {
    final reminder = widget.item.reminder;
    if (!widget.item.hasReminder || reminder == null) return 'Off';
    final minutes =
        reminder.predictedDate.difference(reminder.remindAt).inMinutes;
    if (minutes == 0) return 'At activity time';
    if (minutes > 0 && minutes < 1440) return '$minutes minutes before';
    return DateFormat('MMM d · h:mm a', l.locale.languageCode)
        .format(reminder.remindAt);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final editable = item.origin == FarmingOrigin.reminder &&
        item.reminder?.activityTitle != null &&
        item.reminder?.subjectId != null;
    final categoryColor = _color(item.category);
    final status = item.status(DateTime.now());
    final statusColor = item.completed
        ? HarvestUi.green
        : status == 'calendarOverdue'
            ? const Color(0xFFC95E15)
            : const Color(0xFF8E3CC7);
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F5),
      bottomNavigationBar: const HarvestBottomNavigation(),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HarvestAppHeader(
              title: AppLocalizations.of(context).message('uiActivityDetail'),
              subtitle: item.subject,
              onBack: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(17),
                            child: Image.asset(
                              _heroAsset,
                              height: 148,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 148,
                                color: HarvestUi.greenLight,
                                child: Icon(
                                  _icon(item.category),
                                  size: 56,
                                  color: categoryColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(_icon(item.category), color: categoryColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 19,
                                    color: Color(0xFF17271A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 9),
                          Align(
                            alignment: Alignment.centerRight,
                            child: HarvestBadge(
                              label: l.text(categoryLabel(item.category)),
                              color: categoryColor,
                              backgroundColor:
                                  categoryColor.withValues(alpha: 0.11),
                            ),
                          ),
                          const SizedBox(height: 10),
                          HarvestCard(
                            radius: 16,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Column(
                              children: [
                                _row(
                                  Icons.eco_outlined,
                                  l.text('fcSubject'),
                                  Text(item.subject, style: _valueStyle),
                                ),
                                _row(
                                  Icons.calendar_month_outlined,
                                  '${l.text('fcDate')} / ${l.text('fcTime')}',
                                  Text(
                                    DateFormat(
                                      item.allDay
                                          ? 'MMM d, yyyy'
                                          : 'MMM d, yyyy · h:mm a',
                                      l.locale.languageCode,
                                    ).format(item.date),
                                    style: _valueStyle,
                                  ),
                                ),
                                _row(
                                  Icons.check_circle_outline_rounded,
                                  l.text('fcStatus'),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: HarvestBadge(
                                      label: l.text(status),
                                      color: statusColor,
                                      backgroundColor:
                                          statusColor.withValues(alpha: 0.12),
                                    ),
                                  ),
                                ),
                                _row(
                                  Icons.notifications_none_rounded,
                                  l.text('fcReminders'),
                                  Text(_reminderText, style: _valueStyle),
                                ),
                              ],
                            ),
                          ),
                          if (item.notes.isNotEmpty) ...[
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                const Icon(
                                  Icons.description_outlined,
                                  size: 19,
                                  color: HarvestUi.green,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l.text('fcNotes'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F3F6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE0E6E9),
                                ),
                              ),
                              child: Text(
                                l.text(item.notes),
                                style: const TextStyle(
                                  color: Color(0xFF25344B),
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                _error!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          const SizedBox(height: 28),
                          if (item.canComplete)
                            SizedBox(
                              height: 46,
                              child: FilledButton.icon(
                                key: const Key('calendar-complete-activity'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF008B09),
                                  foregroundColor: Colors.white,
                                  shape: const StadiumBorder(),
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                onPressed: _busy ? null : _complete,
                                icon: _busy
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        item.completed
                                            ? Icons.undo_rounded
                                            : Icons.check_rounded,
                                      ),
                                label: Text(
                                  l.text(
                                    item.completed ? 'fcReopen' : 'fcComplete',
                                  ),
                                ),
                              ),
                            ),
                          if (editable) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _action(
                                    icon: Icons.edit_outlined,
                                    label: l.text('fcEdit'),
                                    color: HarvestUi.green,
                                    onPressed: _edit,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _action(
                                    icon: Icons.delete_outline_rounded,
                                    label: AppLocalizations.of(context)
                                        .message('delete'),
                                    color: const Color(0xFFED4444),
                                    onPressed: _delete,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (widget.onOpenSource != null) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _busy ? null : widget.onOpenSource,
                              icon: const Icon(Icons.open_in_new, size: 18),
                              label: Text(
                                AppLocalizations.of(context)
                                    .message('uiViewFullGrowthPlan'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _valueStyle = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 12,
    color: Color(0xFF263549),
  );

  Widget _row(IconData icon, String label, Widget value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final title = Row(
              children: [
                Icon(icon, color: HarvestUi.green, size: 19),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style:
                        const TextStyle(fontSize: 12, color: Color(0xFF344253)),
                  ),
                ),
              ],
            );
            if (MediaQuery.textScalerOf(context).scale(1) > 1.4) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [title, const SizedBox(height: 5), value],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: title),
                const SizedBox(width: 8),
                Expanded(flex: 6, child: value),
              ],
            );
          },
        ),
      );

  Widget _action({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) =>
      OutlinedButton.icon(
        onPressed: _busy ? null : onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label, textAlign: TextAlign.center),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          backgroundColor: color.withValues(alpha: 0.04),
          side: BorderSide(color: color.withValues(alpha: 0.3)),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        ),
      );
}
