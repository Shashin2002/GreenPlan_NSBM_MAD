import 'package:flutter/material.dart';
import 'package:smart_gebere/core/models/farm_record.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';
import 'package:smart_gebere/features/harvest/harvest_detail_page.dart';
import 'package:smart_gebere/features/harvest/harvest_prediction_page.dart';
import 'package:smart_gebere/features/harvest/harvest_ui.dart';
import 'package:smart_gebere/features/harvest/log_harvest_page.dart';

class HarvestCalendarPage extends StatefulWidget {
  const HarvestCalendarPage({super.key});

  @override
  State<HarvestCalendarPage> createState() => _HarvestCalendarPageState();
}

class _HarvestCalendarPageState extends State<HarvestCalendarPage> {
  DateTime _month = DateTime(2026, 10);
  int _selectedDay = 4;

  static const _weekdayNames = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  static const _cropIcons = ['🍅', '🥒', '🫑'];
  static const _collectionItems = [
    (
      crop: 'Tomato',
      place: 'North Plot',
      subtitle: 'Sep 27 • 17 kg • 2 crates',
      status: 'Sold',
      emoji: '🍅',
      quantity: 17.0,
      day: 27,
    ),
    (
      crop: 'Cucumber',
      place: 'Home Garden',
      subtitle: 'Sep 22 • 7 kg • 1 crate',
      status: 'Sold',
      emoji: '🥒',
      quantity: 7.0,
      day: 22,
    ),
    (
      crop: 'Bell Pepper',
      place: 'Home Garden',
      subtitle: 'Sep 18 • 8 kg • 1 crate',
      status: 'Stored',
      emoji: '🫑',
      quantity: 8.0,
      day: 18,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HarvestUi.backgroundTop,
      body: HarvestPageBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              HarvestAppHeader(
                title: 'Harvest Calendar',
                subtitle: 'Plan your collection windows',
                trailing: HarvestCircleButton(
                  icon: Icons.notifications_none_rounded,
                  badge: true,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Collection reminders are up to date.')),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _calendarCard(),
                    const SizedBox(height: 20),
                    _todayCard(),
                    const SizedBox(height: 20),
                    _upcomingSection(),
                    const SizedBox(height: 20),
                    _forecastSection(),
                    const SizedBox(height: 20),
                    _checklistCard(),
                    const SizedBox(height: 20),
                    _recentSection(),
                    const SizedBox(height: 20),
                    _reminderCard(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: GreenPlanBottomNavigationBar(
        currentIndex: 3,
        onDestinationSelected: (index) {
          if (index == 2) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LogHarvestPage(),
              ),
            );
          } else if (index != 3) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
      ),
    );
  }

  Widget _calendarCard() {
    final firstOfMonth = DateTime(_month.year, _month.month);
    final mondayBefore = firstOfMonth.subtract(
      Duration(days: (firstOfMonth.weekday + 6) % 7),
    );
    final monthName = _month.month == 10 && _month.year == 2026
        ? 'October 2026'
        : '${_month.month}/${_month.year}';

    return HarvestCard(
      child: Column(
        children: [
          Row(
            children: [
              _calendarArrow(
                Icons.chevron_left_rounded,
                () => setState(() {
                  _month = DateTime(_month.year, _month.month - 1);
                }),
              ),
              Expanded(
                child: Column(
                  children: [
                    const HarvestSmallCaps('HARVEST WINDOW'),
                    const SizedBox(height: 3),
                    Text(
                      monthName,
                      style: const TextStyle(
                        color: HarvestUi.greenDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              _calendarArrow(
                Icons.chevron_right_rounded,
                () => setState(() {
                  _month = DateTime(_month.year, _month.month + 1);
                }),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(7, (index) {
              final date = mondayBefore.add(Duration(days: index));
              final selected = date.day == _selectedDay &&
                  date.month == _month.month &&
                  date.year == _month.year;
              final previousMonth = date.month != _month.month;
              final marked = date.day == 1 || date.day == 3;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDay = date.day),
                    child: Container(
                      height: 66,
                      decoration: BoxDecoration(
                        color: selected ? HarvestUi.green : HarvestUi.greenLight,
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: marked ? HarvestUi.green : Colors.transparent,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _weekdayNames[index],
                            style: TextStyle(
                              color: selected
                                  ? Colors.white70
                                  : previousMonth
                                      ? const Color(0xFFB7C7B5)
                                      : HarvestUi.muted,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : previousMonth
                                      ? const Color(0xFFB7C7B5)
                                      : HarvestUi.greenDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: (marked || selected)
                                  ? (selected ? Colors.white : HarvestUi.green)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              _CalendarLegend(color: HarvestUi.green, label: 'Collection day'),
              _CalendarLegend(color: HarvestUi.greenLighter, label: 'Ripe window'),
              _CalendarLegend(color: HarvestUi.amber, label: 'Has crop'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _calendarArrow(IconData icon, VoidCallback onPressed) {
    return Material(
      color: HarvestUi.greenLight,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 20, color: HarvestUi.green),
        ),
      ),
    );
  }

  Widget _todayCard() {
    return HarvestHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: HarvestSmallCaps(
                  'TODAY • SUNDAY, OCT 4',
                  color: Colors.white,
                ),
              ),
              HarvestBadge(
                label: 'DAY 1',
                color: Colors.white,
                backgroundColor: Color(0x33FFFFFF),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Harvest Day\nNorth Plot 🍅',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Est. yield 18 kg • 2 crates • Ready 07:00',
            style: TextStyle(color: Colors.white, fontSize: 11),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: HarvestPrimaryButton(
                  label: 'Start collection',
                  backgroundColor: Colors.white,
                  foregroundColor: HarvestUi.green,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LogHarvestPage(),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Harvest report downloaded.')),
                  ),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(Icons.download_rounded, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _upcomingSection() {
    final items = [
      (
        title: 'North Plot • Tomato',
        subtitle: '18 kg • 2 crates • Dry house',
        date: 'Oct 4',
        emoji: _cropIcons[0],
        percent: 1.0,
        color: HarvestUi.green,
        badgeBg: HarvestUi.greenLight,
      ),
      (
        title: 'Home Garden • Cucumber',
        subtitle: '5 kg • 1 crate • Market house',
        date: 'Oct 9',
        emoji: _cropIcons[1],
        percent: 0.55,
        color: HarvestUi.amber,
        badgeBg: const Color(0xFFFFF0DC),
      ),
      (
        title: 'Home Garden • Bell Pepper',
        subtitle: '6 kg • 1 crate • Pack house',
        date: 'Oct 16',
        emoji: _cropIcons[2],
        percent: 0.3,
        color: const Color(0xFF9AA69A),
        badgeBg: const Color(0xFFECEFEA),
      ),
    ];
    return Column(
      children: [
        HarvestSectionHeading(
          title: 'Upcoming harvests',
          subtitle: 'Next 14 days',
          action: 'View all',
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const HarvestPredictionPage(),
            ),
          ),
        ),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: HarvestCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      _emojiTile(item.emoji, size: 44),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                color: HarvestUi.greenDark,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: HarvestUi.muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      HarvestBadge(
                        label: item.date,
                        color: item.color,
                        backgroundColor: item.badgeBg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  HarvestProgressBar(value: item.percent, color: item.color),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _forecastSection() {
    return const Column(
      children: [
        HarvestSectionHeading(title: 'Monthly yield forecast'),
        HarvestCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: HarvestStatTile(label: 'TOTAL', value: '33 kg')),
                  SizedBox(width: 8),
                  Expanded(child: HarvestStatTile(label: 'CROPS', value: '4')),
                  SizedBox(width: 8),
                  Expanded(
                    child: HarvestStatTile(
                      label: 'VALUE',
                      value: 'Rs. 24k',
                      strong: true,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              HarvestBarChart(
                values: [74, 46, 92, 35],
                labels: ['W1', 'W2', 'W3', 'W4'],
                colors: [
                  HarvestUi.greenMedium,
                  HarvestUi.greenMedium,
                  HarvestUi.green,
                  Color(0xFFF9D13A),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _checklistCard() {
    const tasks = [
      'Check harvest equipment',
      'Prepare clean crates',
      'Confirm collection location',
      'Notify the buyer',
    ];
    return HarvestCard(
      child: Column(
        children: [
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HarvestSmallCaps("TODAY'S CHECKLIST"),
                    SizedBox(height: 4),
                    Text(
                      'Before you start',
                      style: TextStyle(
                        color: HarvestUi.greenDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              HarvestBadge(label: '2/4 done'),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(
            tasks.length,
            (index) => Padding(
              padding: EdgeInsets.only(bottom: index == tasks.length - 1 ? 0 : 14),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: index < 2 ? HarvestUi.green : HarvestUi.greenLight,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: index < 2 ? HarvestUi.green : HarvestUi.greenLighter,
                      ),
                    ),
                    child: index < 2
                        ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tasks[index],
                      style: const TextStyle(
                        color: HarvestUi.greenDark,
                        fontSize: 12,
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
  }

  Widget _recentSection() {
    return Column(
      children: [
        HarvestSectionHeading(
          title: 'Recent collections',
          action: 'History',
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const HarvestDetailPage(),
            ),
          ),
        ),
        HarvestCard(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: List.generate(_collectionItems.length, (index) {
              final item = _collectionItems[index];
              return InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HarvestDetailPage(
                      record: FarmRecord(
                        id: 'calendar-${item.day}',
                        userId: 'local-user',
                        type: RecordType.harvest,
                        cropName: item.crop,
                        date: DateTime(2026, 9, item.day, 7, 30),
                        description: '${item.place} • ${item.crop}',
                        harvestQuantity: item.quantity,
                        harvestUnit: 'kg',
                        qualityRating: 4,
                        notes: 'Harvested from ${item.place}.',
                        createdAt: DateTime(2026, 9, item.day),
                        updatedAt: DateTime(2026, 9, item.day),
                      ),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      _emojiTile(item.emoji, size: 38),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.crop} • ${item.place}',
                              style: const TextStyle(
                                color: HarvestUi.greenDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.subtitle,
                              style: const TextStyle(
                                color: HarvestUi.muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      HarvestBadge(
                        label: item.status,
                        color: item.status == 'Stored'
                            ? const Color(0xFF8A6A00)
                            : HarvestUi.green,
                        backgroundColor: item.status == 'Stored'
                            ? const Color(0xFFFFF2B2)
                            : HarvestUi.greenLight,
                      ),
                    ],
                  ),
                ),
              );
            })
                .expand(
                  (row) => [
                    row,
                    const Divider(height: 1, color: Color(0xFFEAF1E7)),
                  ],
                )
                .take(_collectionItems.length * 2 - 1)
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _reminderCard() {
    return HarvestCard(
      color: HarvestUi.cream,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9B2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.alarm_rounded, color: Color(0xFFF5A623)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Collection reminder set',
                  style: TextStyle(
                    color: Color(0xFF8A4B08),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "We'll notify you at 06:30 AM tomorrow for the North Plot tomato harvest.",
                  style: TextStyle(
                    color: Color(0xFF9B6B2B),
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emojiTile(String emoji, {required double size}) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: HarvestUi.greenLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.48)),
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: HarvestUi.muted, fontSize: 9)),
      ],
    );
  }
}
