import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/services/private_cache_session.dart';
import '../../core/widgets/private_cache_boundary.dart';
import '../../l10n/app_localizations.dart';
import '../harvest/data/harvest_models.dart';
import '../harvest/data/harvest_notification_service.dart';
import '../harvest/harvest_module_navigation.dart';
import '../harvest/harvest_ui.dart';
import 'add_farming_activity_form.dart';
import 'farming_activity.dart';
import 'farming_activity_detail_page.dart';
import 'farming_calendar_gateway.dart';
import 'farming_calendar_page.dart';

export 'farming_activity_detail_page.dart' show FarmingActivityDetailPage;

enum FarmingAgenda { fertilizer, reminders }

/// Both destinations read the same saved activities as the main calendar.
class FarmingAgendaPage extends StatelessWidget {
  const FarmingAgendaPage({
    required this.agenda,
    this.session,
    this.gateway,
    this.onViewGrowthPlan,
    super.key,
  });
  final FarmingAgenda agenda;
  final PrivateCacheSession? session;
  final FarmingCalendarGateway? gateway;
  final VoidCallback? onViewGrowthPlan;

  @override
  Widget build(BuildContext context) => PrivateCacheBoundary(
        session: session ?? PrivateCacheSession.firebase,
        builder: (context, lease) => _AgendaContent(
          agenda: agenda,
          lease: lease,
          gateway: gateway ?? FirestoreFarmingCalendarGateway(),
          onViewGrowthPlan: onViewGrowthPlan,
        ),
      );
}

class _AgendaContent extends StatefulWidget {
  const _AgendaContent({
    required this.agenda,
    required this.lease,
    required this.gateway,
    this.onViewGrowthPlan,
  });
  final FarmingAgenda agenda;
  final PrivateCacheLease lease;
  final FarmingCalendarGateway gateway;
  final VoidCallback? onViewGrowthPlan;

  @override
  State<_AgendaContent> createState() => _AgendaContentState();
}

class _AgendaContentState extends State<_AgendaContent> {
  late Stream<FarmingCalendarData> _stream;
  String _filter = 'All';
  String? _subject;
  final Set<String> _updating = {};
  bool _showCompleted = true;

  bool get _fertilizer => widget.agenda == FarmingAgenda.fertilizer;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  void _connect() {
    try {
      widget.lease.check();
      _stream = widget.gateway.watch(widget.lease.uid);
    } on Object catch (error) {
      _stream = Stream.error(error);
    }
  }

  List<FarmingSubject> _subjects(FarmingCalendarData data) {
    final result = [...data.subjects];
    for (final item in data.activities) {
      if (item.category != FarmingCategory.fertilizer ||
          item.subject.isEmpty ||
          result.any((subject) => subject.name == item.subject)) {
        continue;
      }
      result.add(FarmingSubject('saved:${item.subject}', item.subject));
    }
    return result;
  }

  bool _matchesSubject(FarmingActivity item, FarmingSubject subject) {
    if (item.reminder?.subjectId == subject.id ||
        'crop:${item.cropId}' == subject.id ||
        'greenhouse:${item.sourceId}' == subject.id) {
      return true;
    }
    return item.subject == subject.name;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF7FAF9),
        bottomNavigationBar: const HarvestBottomNavigation(),
        body: SafeArea(
          child: StreamBuilder<FarmingCalendarData>(
            stream: _stream,
            builder: (context, snapshot) {
              final data = snapshot.data ?? const FarmingCalendarData();
              final loading =
                  data.loading || (snapshot.data == null && !snapshot.hasError);
              final now = DateTime.now();
              final today = calendarDay(now);
              final weekStart = today.subtract(Duration(days: now.weekday - 1));
              final weekEnd = weekStart.add(const Duration(days: 7));
              final subjects = _subjects(data);
              // Pick a real saved crop initially. An explicit empty value means
              // the user chose to see feedings across every crop and plan.
              final selectedId = _subject == ''
                  ? ''
                  : subjects.any((subject) => subject.id == _subject)
                      ? _subject!
                      : subjects.firstOrNull?.id ?? '';
              final selected = subjects
                  .where((subject) => subject.id == selectedId)
                  .firstOrNull;
              final activities = data.activities.where((item) {
                if (item.cancelled) return false;
                if (_fertilizer &&
                    item.category != FarmingCategory.fertilizer) {
                  return false;
                }
                if (!_fertilizer && !item.canComplete && !item.hasReminder) {
                  return false;
                }
                if (_fertilizer &&
                    selected != null &&
                    !_matchesSubject(item, selected)) {
                  return false;
                }
                return switch (_filter) {
                  'Pending' => !item.completed,
                  'Completed' => item.completed,
                  'This Week' => !item.completed &&
                      !calendarDay(item.endDate ?? item.date)
                          .isBefore(weekStart) &&
                      item.date.isBefore(weekEnd),
                  _ => true,
                };
              }).toList()
                ..sort((a, b) => a.date.compareTo(b.date));
              return ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  HarvestAppHeader(
                    title: _fertilizer
                        ? AppLocalizations.of(context)
                            .message('uiFertilizerSchedule')
                        : AppLocalizations.of(context).message('fcReminders'),
                    subtitle: _fertilizer
                        ? selected == null
                            ? AppLocalizations.of(context)
                                .message('uiPlanHealthyGrowthOneFeedingAtATime')
                            : _subjectLabel(selected)
                        : AppLocalizations.of(context)
                            .message('uiNeverMissAFarmActivity'),
                    onBack: () => Navigator.maybePop(context),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_fertilizer) ...[
                              _subjectPicker(subjects, selectedId),
                              const SizedBox(height: 12),
                              _growthStages(data, selected, now),
                              const SizedBox(height: 18),
                              Text(
                                AppLocalizations.of(context)
                                    .message('uiYourFeedingPlan'),
                                style: const TextStyle(
                                  color: HarvestUi.greenDark,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            _filters(),
                            const SizedBox(height: 14),
                            if (snapshot.hasError || data.errors.isNotEmpty)
                              _errorBanner(),
                            if (loading)
                              const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                            if (!loading && activities.isEmpty) _emptyState(),
                            for (final group in [
                              'Overdue',
                              'Today',
                              'This Week',
                              'Upcoming',
                              'Completed',
                            ])
                              if (activities.any(
                                (item) => _group(item, now, weekEnd) == group,
                              ))
                                _activityGroup(
                                  group,
                                  activities
                                      .where(
                                        (item) =>
                                            _group(item, now, weekEnd) == group,
                                      )
                                      .toList(),
                                  data,
                                  now,
                                ),
                            const SizedBox(height: 12),
                            if (_fertilizer &&
                                widget.onViewGrowthPlan != null) ...[
                              FilledButton.tonalIcon(
                                onPressed: widget.onViewGrowthPlan,
                                icon: const Icon(Icons.arrow_forward_rounded),
                                iconAlignment: IconAlignment.end,
                                style: FilledButton.styleFrom(
                                  backgroundColor: HarvestUi.greenLight,
                                  foregroundColor: HarvestUi.greenDark,
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                label: Text(
                                  AppLocalizations.of(context)
                                      .message('uiViewFullGrowthPlan'),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            HarvestPrimaryButton(
                              label:
                                  AppLocalizations.of(context).message('fcAdd'),
                              icon: Icons.add_rounded,
                              onPressed: loading ? null : () => _add(data),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      );

  String _subjectLabel(FarmingSubject subject) =>
      subject.cropName.isEmpty || subject.cropName == subject.name
          ? subject.name
          : '${subject.cropName} · ${subject.name}';

  Widget _subjectPicker(List<FarmingSubject> subjects, String selectedId) =>
      DropdownButtonFormField<String>(
        key: ValueKey('agenda-subject-$selectedId'),
        initialValue: selectedId,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).message('uiCropPlan'),
          prefixIcon: const Icon(Icons.eco_outlined, color: HarvestUi.green),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: HarvestUi.greenLighter),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: HarvestUi.greenLighter),
          ),
        ),
        items: [
          DropdownMenuItem(
            value: '',
            child: Text(
              AppLocalizations.of(context).message('uiAllCropsAndPlans'),
            ),
          ),
          for (final subject in subjects)
            DropdownMenuItem(
              value: subject.id,
              child: Text(
                _subjectLabel(subject),
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
        ],
        onChanged: (value) => setState(() => _subject = value ?? ''),
      );

  Widget _filters() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final filter in ['All', 'Pending', 'This Week', 'Completed'])
              Padding(
                padding: const EdgeInsets.only(right: 7),
                child: ChoiceChip(
                  key: Key('agenda-filter-$filter'),
                  label: Text(filter),
                  showCheckmark: false,
                  selected: filter == _filter,
                  selectedColor: HarvestUi.green,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: filter == _filter
                        ? Colors.white
                        : const Color(0xFF283444),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide(
                    color: filter == _filter
                        ? HarvestUi.green
                        : const Color(0xFFE1E8E7),
                  ),
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  onSelected: (_) => setState(() {
                    _filter = filter;
                    if (filter == 'Completed') _showCompleted = true;
                  }),
                ),
              ),
          ],
        ),
      );

  Widget _growthStages(
    FarmingCalendarData data,
    FarmingSubject? subject,
    DateTime now,
  ) {
    final stages = <_SavedStage>[];
    if (subject != null) {
      for (final item in data.activities.where(
        (item) =>
            _matchesSubject(item, subject) &&
            item.origin == FarmingOrigin.cropTask &&
            item.notes.trim().isNotEmpty,
      )) {
        final end = calendarDay(item.endDate ?? item.date);
        final start = calendarDay(item.date);
        final existing = stages.indexWhere(
          (stage) =>
              stage.label == item.notes.trim() &&
              stage.start == start &&
              stage.end == end,
        );
        if (existing < 0) {
          stages.add(_SavedStage(item.notes.trim(), start, end));
        }
      }
    }
    stages.sort((a, b) => a.start.compareTo(b.start));
    final today = calendarDay(now);
    final current = stages.where((stage) => stage.contains(today)).firstOrNull;
    final next =
        stages.where((stage) => stage.start.isAfter(today)).firstOrNull;
    final active = current ?? next ?? stages.lastOrNull;
    final firstDay = stages.firstOrNull?.start;
    final lastDay = stages.lastOrNull?.end;
    final totalDays = firstDay == null || lastDay == null
        ? 0
        : lastDay.difference(firstDay).inDays + 1;
    final elapsed =
        firstDay == null ? 0 : today.difference(firstDay).inDays + 1;
    final caption = current != null
        ? AppLocalizations.of(context).message('deepCurrentstage9f5c51')
        : next != null
            ? AppLocalizations.of(context).message('deepNextstage8d911e')
            : stages.isNotEmpty
                ? AppLocalizations.of(context)
                    .message('deepLastsavedstagedeb6f7')
                : AppLocalizations.of(context)
                    .message('deepGrowthstagesa68541');
    return HarvestCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      caption,
                      style: const TextStyle(
                        color: Color(0xFF65776B),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      active?.label ??
                          (subject == null
                              ? AppLocalizations.of(context)
                                  .message('uiChooseACropOrPlan')
                              : AppLocalizations.of(context)
                                  .message('uiNoGrowthStagesSaved')),
                      key: const Key('fertilizer-current-stage'),
                      style: const TextStyle(
                        color: HarvestUi.greenDark,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (active != null) ...[
                const SizedBox(width: 8),
                HarvestBadge(
                  label:
                      '${DateFormat('MMM d', Localizations.localeOf(context).languageCode).format(active.start)} – ${DateFormat('MMM d', Localizations.localeOf(context).languageCode).format(active.end)}',
                ),
              ],
            ],
          ),
          if (totalDays > 0) ...[
            const SizedBox(height: 12),
            HarvestProgressBar(
              value: elapsed / totalDays,
              color: HarvestUi.green,
            ),
            const SizedBox(height: 6),
            Text(
              elapsed < 1
                  ? AppLocalizations.of(context).message('uiStarts', {
                      'value0': DateFormat(
                        'MMM d',
                        Localizations.localeOf(context).languageCode,
                      ).format(firstDay!),
                    })
                  : elapsed > totalDays
                      ? AppLocalizations.of(context)
                          .message('uiSavedGrowthScheduleEnded', {
                          'value0': DateFormat(
                            'MMM d',
                            Localizations.localeOf(context).languageCode,
                          ).format(lastDay!),
                        })
                      : AppLocalizations.of(context).message(
                          'uiDayOfInTheSavedSchedule',
                          {'value0': elapsed, 'value1': totalDays},
                        ),
              style: const TextStyle(color: HarvestUi.muted, fontSize: 10),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < stages.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: identical(stages[i], active)
                              ? HarvestUi.greenLight
                              : const Color(0xFFF5F7F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          stages[i].label,
                          style: TextStyle(
                            color: identical(stages[i], active)
                                ? HarvestUi.greenDark
                                : HarvestUi.muted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)
                  .message('uiStagesAppearHereWhenYourCropGrowthPlanHas'),
              style: const TextStyle(color: HarvestUi.muted, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _activityGroup(
    String group,
    List<FarmingActivity> activities,
    FarmingCalendarData data,
    DateTime now,
  ) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: group == 'Completed'
                ? () => setState(() => _showCompleted = !_showCompleted)
                : null,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(1, 6, 1, 9),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$group (${activities.length})',
                      style: TextStyle(
                        color: group == 'Overdue'
                            ? const Color(0xFFB35619)
                            : HarvestUi.greenDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (group == 'Completed')
                    Icon(
                      _showCompleted ? Icons.expand_less : Icons.expand_more,
                      color: HarvestUi.muted,
                      size: 20,
                    ),
                ],
              ),
            ),
          ),
          if (group != 'Completed' || _showCompleted)
            for (final item in activities)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _fertilizer
                    ? _feedingCard(item, data, now)
                    : _reminderCard(item, data),
              ),
          const SizedBox(height: 5),
        ],
      );

  String _dueLabel(FarmingActivity item) {
    if (item.endDate != null &&
        calendarDay(item.date) != calendarDay(item.endDate!)) {
      return '${DateFormat('MMM d', Localizations.localeOf(context).languageCode).format(item.date)} – ${DateFormat('MMM d', Localizations.localeOf(context).languageCode).format(item.endDate!)}';
    }
    if (calendarDay(item.date) == calendarDay(DateTime.now())) {
      return item.allDay
          ? 'Today'
          : AppLocalizations.of(context).message('deepTodayvalue99951a', {
              'value0':
                  DateFormat.jm(Localizations.localeOf(context).languageCode)
                      .format(item.date),
            });
    }
    return DateFormat(
      item.allDay ? 'MMM d' : 'MMM d · h:mm a',
      Localizations.localeOf(context).languageCode,
    ).format(item.date);
  }

  Widget _feedingCard(
    FarmingActivity item,
    FarmingCalendarData data,
    DateTime now,
  ) {
    final lowerTitle = item.title.toLowerCase();
    final badge = lowerTitle.contains('npk')
        ? 'NPK'
        : lowerTitle.contains('calcium')
            ? 'Ca'
            : lowerTitle.contains('potassium')
                ? 'K'
                : lowerTitle.contains('nitrogen')
                    ? 'N'
                    : null;
    final note = item.notes.trim();
    final isStage = item.origin == FarmingOrigin.cropTask;
    return HarvestCard(
      key: Key('agenda-activity-${item.id}'),
      padding: const EdgeInsets.all(12),
      child: InkWell(
        onTap: () => _open(item, data),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 43,
                  height: 43,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: lowerTitle.contains('calcium')
                        ? const Color(0xFFFFF5DB)
                        : HarvestUi.greenLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: badge == null
                      ? const Icon(
                          Icons.compost_outlined,
                          color: HarvestUi.green,
                          size: 25,
                        )
                      : Text(
                          badge,
                          style: const TextStyle(
                            color: HarvestUi.greenDark,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: Color(0xFF18231B),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.subject,
                        style: const TextStyle(
                          color: HarvestUi.muted,
                          fontSize: 11,
                        ),
                      ),
                      if (isStage && note.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          note,
                          style: const TextStyle(
                            color: HarvestUi.green,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (item.canComplete) _completionButton(item),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                HarvestBadge(label: _dueLabel(item)),
                HarvestBadge(
                  label: item.completed
                      ? AppLocalizations.of(context).message('completed')
                      : item.status(now) == 'calendarOverdue'
                          ? AppLocalizations.of(context)
                              .message('dashboardOverdue')
                          : AppLocalizations.of(context)
                              .message('uiPlannedFeeding'),
                  color: item.completed ? HarvestUi.green : HarvestUi.amber,
                  backgroundColor: item.completed
                      ? HarvestUi.greenLight
                      : const Color(0xFFFFF5E5),
                ),
                if (item.hasReminder)
                  HarvestBadge(
                    label: AppLocalizations.of(context).message('uiReminderOn'),
                    color: const Color(0xFF3275AA),
                    backgroundColor: const Color(0xFFEDF5FC),
                  ),
              ],
            ),
            if (!isStage && note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: HarvestUi.greenLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  note,
                  style: const TextStyle(
                    color: HarvestUi.greenDark,
                    height: 1.4,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _reminderCard(FarmingActivity item, FarmingCalendarData data) =>
      HarvestCard(
        key: Key('agenda-activity-${item.id}'),
        radius: 15,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          minTileHeight: 60,
          minLeadingWidth: 34,
          horizontalTitleGap: 9,
          leading: Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: item.completed
                  ? HarvestUi.greenLight
                  : farmingColor(item.category).withValues(alpha: .10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              item.completed ? Icons.check_rounded : farmingIcon(item.category),
              color: item.completed
                  ? HarvestUi.green
                  : farmingColor(item.category),
              size: 22,
            ),
          ),
          title: Text(
            item.title,
            style: const TextStyle(
              color: Color(0xFF1F2922),
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              '${item.subject} · ${_dueLabel(item)}',
              style: const TextStyle(
                color: Color(0xFF607064),
                fontSize: 10,
                height: 1.4,
              ),
            ),
          ),
          trailing: item.canComplete
              ? _completionButton(item)
              : const Icon(Icons.chevron_right, color: HarvestUi.muted),
          onTap: () => _open(item, data),
        ),
      );

  Widget _completionButton(FarmingActivity item) => IconButton(
        key: Key('agenda-complete-${item.id}'),
        tooltip: item.completed
            ? AppLocalizations.of(context).message('fcReopen')
            : AppLocalizations.of(context).message('uiMarkAsCompleted'),
        onPressed: _updating.contains(item.id) ? null : () => _toggle(item),
        icon: _updating.contains(item.id)
            ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                item.completed
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color:
                    item.completed ? HarvestUi.green : const Color(0xFF9BA9A0),
                size: 23,
              ),
      );

  void _open(FarmingActivity item, FarmingCalendarData data) {
    if (!widget.lease.isCurrent) return;
    Navigator.push(
      context,
      HarvestModuleRoute<void>(
        context: context,
        builder: (_) => PrivateCacheOverlay(
          lease: widget.lease,
          child: FarmingActivityDetailPage(
            uid: widget.lease.uid,
            item: item,
            subjects: data.subjects,
            gateway: widget.gateway,
            isCurrent: () => widget.lease.isCurrent,
            onOpenSource: widget.onViewGrowthPlan,
          ),
        ),
      ),
    );
  }

  Widget _errorBanner() => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5E5),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              color: Color(0xFFAA6C1C),
              size: 20,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                AppLocalizations.of(context)
                    .message('uiSomeActivitiesCouldNotBeLoaded'),
                style: const TextStyle(
                  color: Color(0xFF82521B),
                  fontSize: 12,
                ),
              ),
            ),
            TextButton(
              onPressed: () => setState(_connect),
              child: Text(AppLocalizations.of(context).message('retry')),
            ),
          ],
        ),
      );

  Widget _emptyState() => HarvestCard(
        child: Column(
          children: [
            Icon(
              _fertilizer ? Icons.eco_outlined : Icons.notifications_none,
              color: HarvestUi.green,
              size: 35,
            ),
            const SizedBox(height: 8),
            Text(
              _fertilizer
                  ? AppLocalizations.of(context)
                      .message('uiNoFeedingsInThisView')
                  : AppLocalizations.of(context).message('uiYouAreAllCaughtUp'),
              style: const TextStyle(
                color: HarvestUi.greenDark,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)
                  .message('uiChooseAnotherFilterOrAddAnActivityToYour'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: HarvestUi.muted, fontSize: 12),
            ),
          ],
        ),
      );

  Future<void> _toggle(FarmingActivity item) async {
    if (_updating.contains(item.id) || !widget.lease.isCurrent) return;
    setState(() => _updating.add(item.id));
    try {
      widget.lease.check();
      await widget.gateway
          .setCompleted(widget.lease.uid, item, completed: !item.completed);
      widget.lease.check();
      if (item.reminder != null) {
        try {
          await refreshActivityNotification(
            item.reminder!.copyWith(
              activityStatus: item.completed ? 'scheduled' : 'completed',
            ),
          );
        } on Object {
          if (mounted && widget.lease.isCurrent) {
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
    } on Object {
      if (mounted && widget.lease.isCurrent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).text('fcSaveError')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _updating.remove(item.id));
    }
  }

  String _group(FarmingActivity item, DateTime now, DateTime weekEnd) {
    if (item.completed) return 'Completed';
    if (item.occursOn(now)) return 'Today';
    if (calendarDay(item.endDate ?? item.date).isBefore(calendarDay(now))) {
      return 'Overdue';
    }
    if (item.date.isBefore(weekEnd)) return 'This Week';
    return 'Upcoming';
  }

  Future<void> _add(FarmingCalendarData data) async {
    if (!widget.lease.isCurrent) return;
    if (data.subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiCreateACropOrGreenhousePlanFirst'),
          ),
        ),
      );
      return;
    }
    await showModalBottomSheet<HarvestReminder>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PrivateCacheOverlay(
        lease: widget.lease,
        child: AddFarmingActivityForm(
          uid: widget.lease.uid,
          initialCategory:
              _fertilizer ? FarmingCategory.fertilizer : FarmingCategory.growth,
          subjects: data.subjects,
          initialDate: DateTime.now(),
          onSave: (activity) async {
            widget.lease.check();
            await widget.gateway.save(widget.lease.uid, activity);
            widget.lease.check();
            try {
              await refreshActivityNotification(activity);
            } on Object {
              if (mounted && widget.lease.isCurrent) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context).message(
                        'uiActivitySavedDeviceNotificationCouldNotBeScheduled',
                      ),
                    ),
                  ),
                );
              }
            }
          },
        ),
      ),
    );
  }
}

class _SavedStage {
  const _SavedStage(this.label, this.start, this.end);
  final String label;
  final DateTime start, end;

  bool contains(DateTime day) => !day.isBefore(start) && !day.isAfter(end);
}

Future<void> refreshActivityNotification(HarvestReminder reminder) async {
  await HarvestNotificationService.instance.cancel(reminder.id);
  if (reminder.enabled &&
      reminder.remindAt.isAfter(DateTime.now()) &&
      reminder.activityStatus != 'completed' &&
      reminder.activityStatus != 'cancelled') {
    await HarvestNotificationService.instance.schedule(reminder);
  }
}
