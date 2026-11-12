import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';
import 'package:smart_gebere/core/widgets/green_plan_header.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'notification_inbox.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    required this.inbox,
    required this.displayName,
    required this.onOpen,
    required this.onDestination,
    required this.onMenu,
    required this.onProfile,
    required this.onRetry,
    super.key,
  });
  final NotificationInbox inbox;
  final String displayName;
  final ValueChanged<NoticeDestination> onOpen;
  final ValueChanged<int> onDestination;
  final VoidCallback onMenu, onProfile, onRetry;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  int _filter = 0;
  bool _saving = false;
  AppLocalizations get l =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations(const Locale('en'));

  Future<bool> _mark(Iterable<FarmNotice> items) async {
    setState(() => _saving = true);
    try {
      await widget.inbox.markRead(items);
      return true;
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.text('noticeSaveError'))));
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: widget.inbox,
        builder: (context, _) {
          final inbox = widget.inbox;
          final filtered = inbox.items
              .where(
                (item) => switch (_filter) {
                  1 => !inbox.isRead(item),
                  2 => item.category == NoticeCategory.harvest,
                  3 => item.category == NoticeCategory.alerts,
                  4 => item.category == NoticeCategory.tips,
                  _ => true,
                },
              )
              .toList();
          final today = DateUtils.dateOnly(DateTime.now());
          final groups = <String, List<FarmNotice>>{};
          for (final item in filtered) {
            final day = DateUtils.dateOnly(item.date);
            final key = day == today
                ? 'noticeToday'
                : day == today.subtract(const Duration(days: 1))
                    ? 'noticeYesterday'
                    : !day.isBefore(
                        today.subtract(Duration(days: today.weekday - 1)),
                      )
                        ? 'noticeThisWeek'
                        : 'noticeEarlier';
            groups.putIfAbsent(key, () => []).add(item);
          }
          return Scaffold(
            backgroundColor: const Color(0xFFEFFAF0),
            bottomNavigationBar: GreenPlanBottomNavigationBar(
              currentIndex: 0,
              onDestinationSelected: widget.onDestination,
            ),
            body: Column(
              children: [
                GreenPlanHeader(
                  displayName: widget.displayName,
                  unreadCount: inbox.unreadCount,
                  onMenu: widget.onMenu,
                  onProfile: widget.onProfile,
                  onNotifications: () => setState(() => _filter = 0),
                ),
                Expanded(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF6FFF5), Color(0xFFE8F9EE)],
                      ),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(14, 16, 14, 20),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Material(
                              color: Colors.white,
                              elevation: 2,
                              shadowColor: const Color(0x22135625),
                              borderRadius: BorderRadius.circular(14),
                              child: IconButton(
                                tooltip: MaterialLocalizations.of(context)
                                    .backButtonTooltip,
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(
                                  Icons.arrow_back,
                                  color: Color(0xFF168400),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.text('notifications'),
                                    style: const TextStyle(
                                      color: Color(0xFF073E12),
                                      fontSize: 25,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    inbox.unreadCount == 0
                                        ? l.text('noticeCaughtUp')
                                        : '${inbox.unreadCount} ${l.text('noticeUnread')}',
                                    style: const TextStyle(
                                      color: Color(0xFF216C32),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.tonalIcon(
                            key: const Key('notifications-mark-all'),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFE1FFD0),
                              foregroundColor: const Color(0xFF125F0C),
                            ),
                            onPressed: inbox.unreadCount == 0 ||
                                    _saving ||
                                    inbox.loading
                                ? null
                                : () => _mark(inbox.items),
                            icon: const Icon(Icons.done_all, size: 19),
                            label: Text(l.text('noticeMarkAll')),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (var i = 0; i < 5; i++)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    key: Key('notification-filter-$i'),
                                    showCheckmark: false,
                                    selected: _filter == i,
                                    onSelected: (_) =>
                                        setState(() => _filter = i),
                                    selectedColor: const Color(0xFF079100),
                                    backgroundColor: Colors.white,
                                    side: BorderSide.none,
                                    shape: const StadiumBorder(),
                                    elevation: 2,
                                    shadowColor: const Color(0x22105222),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    labelStyle: TextStyle(
                                      color: _filter == i
                                          ? Colors.white
                                          : const Color(0xFF123F17),
                                      fontWeight: FontWeight.w700,
                                    ),
                                    label: Text(
                                      i == 1
                                          ? '${l.text('noticeUnreadFilter')} (${inbox.unreadCount})'
                                          : l.text(
                                              [
                                                'noticeAll',
                                                '',
                                                'noticeHarvest',
                                                'noticeAlerts',
                                                'noticeTips',
                                              ][i],
                                            ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (inbox.hasError)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              children: [
                                Text(l.text('noticeLoadError')),
                                TextButton(
                                  onPressed: widget.onRetry,
                                  child: Text(l.retry),
                                ),
                              ],
                            ),
                          ),
                        if (inbox.loading)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (!inbox.loading && filtered.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 50),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.notifications_none_rounded,
                                  size: 52,
                                  color: Color(0xFF49A634),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l.text('noticeEmpty'),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        for (final group in groups.entries) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: Color(0xFF2E6051),
                                ),
                                const SizedBox(width: 9),
                                Text(
                                  l.text(group.key).toUpperCase(),
                                  style: const TextStyle(
                                    color: Color(0xFF2E6051),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Divider(color: Color(0xFF9ABCAF)),
                                ),
                              ],
                            ),
                          ),
                          for (final item in group.value) _card(item),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _card(FarmNotice item) {
    final harvest = item.category == NoticeCategory.harvest;
    final unread = !widget.inbox.isRead(item);
    final accent = harvest ? const Color(0xFF49B926) : const Color(0xFFFFC32B);
    final locale = Localizations.localeOf(context).toString();
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border(
          left: BorderSide(
            color: unread ? accent : Colors.transparent,
            width: 4,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x191F6A27),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            bottom: 0,
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.only(bottomRight: Radius.circular(20)),
              child: Opacity(
                opacity: .12,
                child: Icon(
                  harvest ? Icons.eco : Icons.grass,
                  size: 85,
                  color: accent,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    harvest
                        ? Icons.shopping_basket_outlined
                        : Icons.alarm_rounded,
                    color: harvest
                        ? const Color(0xFF409A17)
                        : const Color(0xFFEE9820),
                    size: 29,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.text(item.titleKey),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF102F15),
                        ),
                      ),
                      Text(
                        item.detail,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF252C47),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat.MMMd(locale).add_jm().format(item.date),
                        style: const TextStyle(
                          color: Color(0xFF7A7E92),
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 5),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFE8FFD2),
                          foregroundColor: const Color(0xFF0C5E0D),
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(48, 32),
                        ),
                        onPressed: _saving
                            ? null
                            : () async {
                                await _mark([item]);
                                if (mounted) widget.onOpen(item.destination);
                              },
                        icon: const Icon(Icons.arrow_forward, size: 17),
                        iconAlignment: IconAlignment.end,
                        label: Text(
                          l.text(
                            harvest
                                ? 'noticeViewHarvest'
                                : 'noticeViewSchedule',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (unread)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 5),
                    child: Icon(Icons.circle, color: accent, size: 7),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
