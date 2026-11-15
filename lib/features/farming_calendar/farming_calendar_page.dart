import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/widgets/green_plan_header.dart';
import '../../l10n/app_localizations.dart';
import '../farm_records/farm_records_page.dart';
import '../greenhouse_designer/presentation/greenhouse_designer_module.dart';
import '../harvest/data/harvest_models.dart';
import '../harvest/data/harvest_notification_service.dart';
import '../harvest/harvest_calendar_page.dart';
import '../harvest/harvest_detail_page.dart';
import '../harvest/log_harvest_page.dart';
import 'add_farming_activity_form.dart';
import 'farming_activity.dart';
import 'farming_calendar_gateway.dart';

const _green = Color(0xFF138C36);
Color farmingColor(FarmingCategory category) => switch (category) {
      FarmingCategory.growth => const Color(0xFF1CA313),
      FarmingCategory.watering => const Color(0xFF168BEE),
      FarmingCategory.fertilizer => const Color(0xFFFF9818),
      FarmingCategory.harvest => const Color(0xFFA016D4),
      FarmingCategory.reminder => _green
    };
IconData farmingIcon(FarmingCategory category) => switch (category) {
      FarmingCategory.growth => Icons.spa_outlined,
      FarmingCategory.watering => Icons.water_drop_outlined,
      FarmingCategory.fertilizer => Icons.compost_outlined,
      FarmingCategory.harvest => Icons.agriculture_outlined,
      FarmingCategory.reminder => Icons.notifications_none_rounded
    };

/// Content of the production Calendar destination. Navigation belongs to Home.
class FarmingCalendarPage extends StatefulWidget {
  const FarmingCalendarPage({
    required this.ownerUid,
    required this.displayName,
    super.key,
    this.gateway,
    this.now,
    this.onMenu,
    this.onProfile,
    this.onNotifications,
    this.onDesigner,
    this.onCategorySelected,
    this.unreadCount = 0,
  });
  final String? ownerUid;
  final String displayName;
  final FarmingCalendarGateway? gateway;
  final DateTime Function()? now;
  final VoidCallback? onMenu, onProfile, onNotifications, onDesigner;
  final int unreadCount;
  final ValueChanged<FarmingFilter>? onCategorySelected;
  @override
  State<FarmingCalendarPage> createState() => _FarmingCalendarPageState();
}

class _FarmingCalendarPageState extends State<FarmingCalendarPage> {
  late FarmingCalendarGateway _gateway;
  Stream<FarmingCalendarData>? _stream;
  late FarmingFilter _filter = FarmingFilter.all;
  late DateTime _month, _selected;
  bool _dayOnly = false, _all = false, _updating = false;
  int _reminderStatus = 0;
  AppLocalizations get l => AppLocalizations.of(context);
  DateTime get now => (widget.now ?? DateTime.now)().toLocal();
  @override
  void initState() {
    super.initState();
    _selected = calendarDay(now);
    _month = DateTime(now.year, now.month);
    _connect();
  }

  @override
  void didUpdateWidget(covariant FarmingCalendarPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ownerUid != widget.ownerUid ||
        oldWidget.gateway != widget.gateway) {
      _filter = FarmingFilter.all;
      _reminderStatus = 0;
      _dayOnly = false;
      _all = false;
      _connect();
    }
  }

  void _connect() {
    if (widget.ownerUid == null) {
      _stream = null;
      return;
    }
    try {
      _gateway = widget.gateway ?? FirestoreFarmingCalendarGateway();
      _stream = _gateway.watch(widget.ownerUid!);
    } on Object catch (error) {
      _stream = Stream.error(error);
    }
  }

  void _retry() => setState(_connect);
  void _changeMonth(int offset) => setState(() {
        _month = DateTime(_month.year, _month.month + offset);
        _selected = _month;
        _dayOnly = false;
      });
  void _select(DateTime date) => setState(() {
        _selected = date;
        _month = DateTime(date.year, date.month);
        _dayOnly = true;
        _all = false;
      });
  Future<void> _chooseMonth() async {
    final value = await showDatePicker(
      context: context,
      helpText: l.text('fcChooseMonth'),
      initialDate: _selected,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
    );
    if (value != null && mounted) _select(value);
  }

  String _dateText(FarmingActivity activity) {
    final fmt = DateFormat.yMMMd(l.locale.languageCode);
    if (activity.endDate != null &&
        calendarDay(activity.endDate!) != calendarDay(activity.date)) {
      return '${fmt.format(activity.date)} – ${fmt.format(activity.endDate!)}';
    }
    final day = calendarDay(activity.date) == calendarDay(now)
        ? l.text('fcToday')
        : fmt.format(activity.date);
    return activity.allDay
        ? day
        : '$day • ${TimeOfDay.fromDateTime(activity.date).format(context)}';
  }

  String _title(FarmingActivity item) => item.notes == 'calendarExpectedHarvest'
      ? l.text('calendarExpectedHarvest')
      : item.notes == 'calendarPlanting'
          ? l.text('calendarPlanting')
          : item.origin == FarmingOrigin.harvest
              ? l.text('calendarRecordedHarvest')
              : item.title;

  @override
  Widget build(BuildContext context) => StreamBuilder<FarmingCalendarData>(
        stream: _stream,
        builder: (context, snapshot) {
          final data = snapshot.data ??
              FarmingCalendarData(
                loading: widget.ownerUid != null && !snapshot.hasError,
              );
          return Scaffold(
            backgroundColor: const Color(0xFFF7F9F8),
            floatingActionButton: widget.ownerUid == null
                ? null
                : FloatingActionButton.extended(
                    key: const Key('calendar-add-activity'),
                    onPressed: data.loading ? null : () => _add(data),
                    backgroundColor: const Color(0xFF159B00),
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    icon: const Icon(Icons.add, size: 28),
                    label: Text(
                      l.text('fcAdd'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
            body: Column(
              children: [
                GreenPlanHeader(
                  displayName: widget.displayName,
                  onMenu: widget.onMenu ?? () {},
                  onProfile: widget.onProfile ?? () {},
                  onNotifications: widget.onNotifications ?? () {},
                  unreadCount: widget.unreadCount,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _hero(),
                        Container(
                          transform: Matrix4.translationValues(0, -12, 0),
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 95),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF7F9F8),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1440),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _filters(),
                                  const SizedBox(height: 14),
                                  if (snapshot.hasError ||
                                      data.errors.isNotEmpty)
                                    _error(),
                                  if (data.loading)
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 10),
                                      child: LinearProgressIndicator(
                                        key: Key('calendar-loading'),
                                        color: _green,
                                      ),
                                    ),
                                  if (widget.ownerUid == null)
                                    Padding(
                                      padding: const EdgeInsets.all(22),
                                      child: Text(
                                        l.text('fcSignedOut'),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  LayoutBuilder(
                                    builder: (context, constraints) =>
                                        constraints.maxWidth >= 950
                                            ? Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    flex: 6,
                                                    child: _calendar(data),
                                                  ),
                                                  const SizedBox(width: 20),
                                                  Expanded(
                                                    flex: 5,
                                                    child: _activities(data),
                                                  ),
                                                ],
                                              )
                                            : Column(
                                                children: [
                                                  _calendar(data),
                                                  const SizedBox(height: 18),
                                                  _activities(data),
                                                ],
                                              ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _hero() => ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).width > 700 ? 140 : 100,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(24)),
                child: Image.asset(
                  'assets/dashboard_greenhouse.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xEA075825),
                      Color(0x9A075825),
                      Color(0x00075825),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 25),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFF097719),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.event_available_outlined,
                      color: Colors.white,
                      size: 43,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.text('fcTitle'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            l.text('fcSubtitle'),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
  Widget _filters() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final filter in FarmingFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 9),
                child: ChoiceChip(
                  key: Key('calendar-filter-${filter.name}'),
                  showCheckmark: false,
                  selected: _filter == filter,
                  selectedColor: const Color(0xFF25B20A),
                  backgroundColor: const Color(0xFFF0F3F7),
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  avatar: Icon(
                    switch (filter) {
                      FarmingFilter.all => Icons.eco,
                      FarmingFilter.growth => Icons.spa_outlined,
                      FarmingFilter.fertilizer => Icons.compost_outlined,
                      FarmingFilter.harvest => Icons.agriculture_outlined,
                      FarmingFilter.reminders =>
                        Icons.notifications_none_outlined
                    },
                    color: _filter == filter ? Colors.white : _green,
                  ),
                  label: Text(
                    l.text(
                      switch (filter) {
                        FarmingFilter.all => 'fcAll',
                        FarmingFilter.growth => 'fcGrowth',
                        FarmingFilter.fertilizer => 'fcFertilizer',
                        FarmingFilter.harvest => 'fcHarvest',
                        FarmingFilter.reminders => 'fcReminders'
                      },
                    ),
                    style: TextStyle(
                      color: _filter == filter
                          ? Colors.white
                          : const Color(0xFF17223A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onSelected: (_) {
                    setState(() => _filter = filter);
                    widget.onCategorySelected?.call(filter);
                  },
                ),
              ),
          ],
        ),
      );
  Widget _error() => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(l.text('fcError')),
            TextButton(
              key: const Key('calendar-retry'),
              onPressed: _retry,
              child: Text(l.text('fcRetry')),
            ),
          ],
        ),
      );
  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0C234B38),
              blurRadius: 16,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: child,
      );

  Widget _calendar(FarmingCalendarData data) {
    final activities =
        data.activities.where((item) => item.matches(_filter)).toList();
    final days = calendarMonthDays(_month);
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return _card(
      Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('calendar-previous-month'),
                tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left, color: _green, size: 28),
              ),
              Expanded(
                child: TextButton(
                  key: const Key('calendar-choose-month'),
                  onPressed: _chooseMonth,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          DateFormat.yMMMM(l.locale.languageCode)
                              .format(_month),
                          key: const Key('calendar-month-label'),
                          style: const TextStyle(
                            color: Color(0xFF151B2B),
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_drop_down,
                          color: Color(0xFF151B2B),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                key: const Key('calendar-next-month'),
                tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right, color: _green, size: 28),
              ),
            ],
          ),
          Row(
            children: [
              for (var day = 0; day < 7; day++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.E(l.locale.languageCode)
                            .format(DateTime(2023, 1, 1 + day)),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: day == 0
                              ? Colors.red
                              : day == 6
                                  ? _green
                                  : const Color(0xFF626C7A),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: days.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 51 * scale,
            ),
            itemBuilder: (context, index) {
              final date = days[index];
              final selected = calendarDay(date) == calendarDay(_selected);
              final today = calendarDay(date) == calendarDay(now);
              final outside = date.month != _month.month;
              final categories = activities
                  .where((item) => item.occursOn(date))
                  .map((item) => item.category)
                  .toSet()
                  .take(3)
                  .toList();
              final key =
                  '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
              return Semantics(
                button: true,
                selected: selected,
                label:
                    '${DateFormat.yMMMMEEEEd(l.locale.languageCode).format(date)}, ${categories.length}',
                child: InkWell(
                  key: Key('calendar-day-$key'),
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => _select(date),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFF1F4F8)),
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 40 * scale,
                        height: 45 * scale,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: selected
                              ? const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFF49C800),
                                    Color(0xFF008C00),
                                  ],
                                )
                              : null,
                          color: !selected && today
                              ? const Color(0xFFDDF4FF)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: selected
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: selected
                                        ? Colors.white
                                        : outside
                                            ? const Color(
                                                0xFFBFC5CF,
                                              )
                                            : date.weekday == DateTime.sunday
                                                ? Colors.red
                                                : date.weekday ==
                                                        DateTime.saturday
                                                    ? _green
                                                    : const Color(
                                                        0xFF111B2A,
                                                      ),
                                  ),
                                ),
                              ),
                            ),
                            if (categories.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (final category in categories)
                                    Container(
                                      key: Key(
                                        'calendar-marker-$key-${category.name}',
                                      ),
                                      width: 5,
                                      height: 5,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 1,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: farmingColor(
                                          category,
                                        ),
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
              );
            },
          ),
          const SizedBox(height: 9),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF8ED),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 12,
              runSpacing: 8,
              children: [
                for (final category in [
                  FarmingCategory.growth,
                  FarmingCategory.watering,
                  FarmingCategory.fertilizer,
                  FarmingCategory.harvest,
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: farmingColor(category),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        l.text(categoryLabel(category)),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _activities(FarmingCalendarData data) {
    var items = data.activities
        .where((item) => item.matches(_filter))
        .where(
          (item) => _dayOnly
              ? item.occursOn(_selected)
              : _all || (!item.completed && !item.cancelled),
        )
        .toList();
    final reminders = _filter == FarmingFilter.reminders;
    if (reminders) {
      items = data.activities
          .where(
            (item) => item.matches(FarmingFilter.reminders) && !item.cancelled,
          )
          .where(
            (item) =>
                _reminderStatus == 0 ||
                (_reminderStatus == 2 ? item.completed : !item.completed),
          )
          .toList();
    } else if (!_dayOnly && !_all) {
      items = items.take(3).toList();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (reminders) ...[
          Row(
            children: [
              for (final (index, label) in [
                (0, l.text('fcAll')),
                (1, 'Pending'),
                (2, 'Completed'),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ChoiceChip(
                      key: Key('calendar-reminder-status-$index'),
                      label: Center(child: Text(label)),
                      selected: _reminderStatus == index,
                      showCheckmark: false,
                      selectedColor: _green,
                      backgroundColor: const Color(0xFFEDF1EF),
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      labelStyle: TextStyle(
                        color: _reminderStatus == index
                            ? Colors.white
                            : const Color(0xFF26382C),
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) =>
                          setState(() => _reminderStatus = index),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final title = Text(
              reminders
                  ? l.text('fcReminders')
                  : _dayOnly
                      ? l.text('fcDateActivities').replaceAll(
                            '{date}',
                            DateFormat.MMMd(l.locale.languageCode)
                                .format(_selected),
                          )
                      : l.text(_all ? 'fcAllActivities' : 'fcUpcoming'),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Color(0xFF121B2D),
              ),
            );
            final toggle = TextButton(
              key: const Key('calendar-view-all'),
              onPressed: () => setState(() {
                if (_dayOnly) {
                  _dayOnly = false;
                  _all = false;
                } else {
                  _all = !_all;
                }
              }),
              child: Text(
                l.text(_all || _dayOnly ? 'fcUpcoming' : 'fcViewAll'),
                style: const TextStyle(
                  color: _green,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
            if (constraints.maxWidth < 360) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.event_available_outlined,
                        color: _green,
                        size: 28,
                      ),
                      const SizedBox(width: 9),
                      Expanded(child: title),
                    ],
                  ),
                  Align(alignment: Alignment.centerRight, child: toggle),
                ],
              );
            }
            return Row(
              children: [
                const Icon(
                  Icons.event_available_outlined,
                  color: _green,
                  size: 28,
                ),
                const SizedBox(width: 9),
                Expanded(child: title),
                toggle,
              ],
            );
          },
        ),
        const SizedBox(height: 6),
        if (!data.loading && items.isEmpty)
          _card(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 25),
              child: Column(
                children: [
                  const Icon(
                    Icons.event_note_outlined,
                    color: _green,
                    size: 36,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.text(
                      data.activities.isEmpty
                          ? 'fcNoActivities'
                          : 'fcNoSelected',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _activityCard(item),
          ),
      ],
    );
  }

  Widget _activityCard(FarmingActivity item) {
    final color = farmingColor(item.category);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('calendar-activity-${item.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => _details(item),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border(left: BorderSide(color: color, width: 5)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08234B38),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _thumbnail(item),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _title(item),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subject,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF69768B),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _dateText(item),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            l.text(categoryLabel(item.category)),
                            style: TextStyle(
                              color: color,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          l.text(item.status(now)),
                          style: TextStyle(
                            color: item.status(now) == 'calendarOverdue'
                                ? Colors.deepOrange
                                : const Color(0xFF68758A),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _green, size: 22),
            ],
          ),
        ),
      ),
    );
  }

  Widget _thumbnail(FarmingActivity item) {
    final name = '${item.subject} ${item.title}'.toLowerCase();
    final asset = name.contains('tomato') ||
            name.contains('තක්කාලි') ||
            name.contains('தக்காளி')
        ? 'assets/dashboard_tomato.png'
        : name.contains('cucumber') ||
                name.contains('පිපිඤ්ඤා') ||
                name.contains('வெள்ளரி')
            ? 'assets/dashboard_cucumber.png'
            : name.contains('paddy') || name.contains('rice')
                ? 'assets/dashboard_crops.png'
                : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: asset == null
          ? Container(
              width: 66,
              height: 66,
              color: farmingColor(item.category).withValues(alpha: .1),
              child: Icon(
                farmingIcon(item.category),
                size: 34,
                color: farmingColor(item.category),
              ),
            )
          : Image.asset(asset, width: 66, height: 66, fit: BoxFit.cover),
    );
  }

  Future<void> _add(FarmingCalendarData data) async {
    final uid = widget.ownerUid;
    if (uid == null) return;
    if (data.subjects.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(l.text('fcNoSubjects')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.text('fcCancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (widget.onDesigner != null) {
                  widget.onDesigner!();
                } else {
                  _open(GreenhouseDesignerModule(ownerUid: uid));
                }
              },
              child: Text(l.text('fcCreatePlan')),
            ),
          ],
        ),
      );
      return;
    }
    final saved = await showModalBottomSheet<HarvestReminder>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: true,
      builder: (context) => AddFarmingActivityForm(
        uid: uid,
        subjects: data.subjects,
        initialDate: _selected,
        now: widget.now,
        onSave: (activity) => _gateway.save(uid, activity),
      ),
    );
    if (!mounted || widget.ownerUid != uid || saved == null) return;
    _select(calendarDay(saved.predictedDate));
    var message = l.text('fcSaved');
    try {
      if (saved.enabled && !kIsWeb) {
        await HarvestNotificationService.instance.schedule(saved);
      }
    } on Object {
      if (mounted) message = l.text('fcNotificationUnavailable');
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _complete(FarmingActivity item) async {
    final uid = widget.ownerUid;
    if (uid == null || _updating) return;
    setState(() => _updating = true);
    try {
      await _gateway.setCompleted(uid, item, completed: !item.completed);
      if (item.reminder != null && !item.completed) {
        await HarvestNotificationService.instance.cancel(item.reminder!.id);
      }
    } on Object {
      if (mounted && widget.ownerUid == uid) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.text('fcSaveError'))));
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) _retry();
  }

  Future<void> _details(FarmingActivity item) {
    if (item.origin == FarmingOrigin.harvest && item.sourceId != null) {
      return _open(HarvestDetailPage(harvestId: item.sourceId));
    }
    return _activityDialog(item);
  }

  Future<void> _activityDialog(FarmingActivity item) => showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l.text('fcDetails')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title(item),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(item.subject),
                const SizedBox(height: 8),
                Text(_dateText(item)),
                if (item.endDate != null) Text(l.text('fcWindow')),
                const SizedBox(height: 8),
                Text(l.text(item.status(now))),
                const SizedBox(height: 8),
                Text(
                  l.text(
                    switch (item.origin) {
                      FarmingOrigin.cropTask => 'fcSourceCropTask',
                      FarmingOrigin.greenhouse => 'fcSourceGreenhouse',
                      FarmingOrigin.harvest => 'fcSourceHarvest',
                      FarmingOrigin.record => 'fcSourceRecord',
                      FarmingOrigin.reminder => 'fcSourceReminder'
                    },
                  ),
                ),
                if (item.notes.isNotEmpty &&
                    !['calendarPlanting', 'calendarExpectedHarvest']
                        .contains(item.notes)) ...[
                  const SizedBox(height: 12),
                  Text(item.notes),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l.text('fcCancel')),
            ),
            if (item.canComplete)
              TextButton(
                key: const Key('calendar-complete-activity'),
                onPressed: _updating
                    ? null
                    : () {
                        Navigator.pop(dialogContext);
                        _complete(item);
                      },
                child: Text(l.text(item.completed ? 'fcReopen' : 'fcComplete')),
              ),
            if (item.category == FarmingCategory.harvest)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _open(const LogHarvestPage());
                },
                child: Text(l.text('fcLogHarvest')),
              ),
            if (item.origin == FarmingOrigin.harvest)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _open(const HarvestCalendarPage());
                },
                child: Text(l.text('fcOpenHarvest')),
              ),
            if (item.origin == FarmingOrigin.record)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _open(const FarmRecordsPage());
                },
                child: Text(l.text('fcOpenFarmRecords')),
              ),
            if (item.origin == FarmingOrigin.greenhouse &&
                item.sourceId != null)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _open(
                    GreenhouseDesignerModule(
                      ownerUid: widget.ownerUid,
                      initialPlanId: item.sourceId,
                    ),
                  );
                },
                child: Text(l.text('fcOpenGreenhouse')),
              ),
          ],
        ),
      );
}
