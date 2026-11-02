import 'package:flutter/material.dart';
import 'package:smart_gebere/core/models/farm_record.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';
import 'package:smart_gebere/features/harvest/harvest_calendar_page.dart';
import 'package:smart_gebere/features/harvest/harvest_ui.dart';
import 'package:smart_gebere/features/harvest/log_harvest_page.dart';

class HarvestDetailPage extends StatelessWidget {
  const HarvestDetailPage({super.key, this.record});

  final FarmRecord? record;

  @override
  Widget build(BuildContext context) {
    final harvest = record ?? _sampleHarvest();
    final quantity = harvest.harvestQuantity ?? 18;
    return Scaffold(
      backgroundColor: HarvestUi.backgroundTop,
      body: HarvestPageBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              HarvestAppHeader(
                title: 'Harvest Detail',
                subtitle:
                    '${_dateLabel(harvest.date)} • ${_timeLabel(harvest.date)}',
                onBack: () => Navigator.of(context).maybePop(),
                trailing: HarvestCircleButton(
                  icon: Icons.open_in_new_rounded,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Harvest report opened.')),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _hero(harvest, quantity),
                    const SizedBox(height: 16),
                    _statsGrid(),
                    const SizedBox(height: 20),
                    _photosSection(),
                    const SizedBox(height: 20),
                    _notesSection(harvest),
                    const SizedBox(height: 20),
                    _comparisonSection(),
                    const SizedBox(height: 20),
                    _saleSection(),
                    const SizedBox(height: 16),
                    _actions(context),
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
              MaterialPageRoute<void>(builder: (_) => const LogHarvestPage()),
            );
          } else if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HarvestCalendarPage(),
              ),
            );
          } else {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
      ),
    );
  }

  Widget _hero(FarmRecord harvest, double quantity) {
    final grade = (harvest.qualityRating ?? 4) >= 4 ? 'A' : 'B';
    return HarvestHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HarvestSmallCaps(
            'NORTH PLOT • ${harvest.cropName.toUpperCase()}',
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _quantityLabel(quantity),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'kg harvested',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '2 crates • Grade $grade',
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          const SizedBox(height: 15),
          const Row(
            children: [
              Expanded(
                child: _HeroStat(label: 'VALUE', value: 'Rs. 12k'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _HeroStat(label: 'BUYER', value: 'Local'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _HeroStat(label: 'CYCLE', value: '#5'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statsGrid() {
    const stats = [
      (label: 'HARVEST WEIGHT', value: '18.0 kg'),
      (label: 'CRATES USED', value: '2 units'),
      (label: 'AVG PER PLANT', value: '62 g'),
      (label: 'QUALITY GRADE', value: 'A'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.72,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: stats
          .map(
            (stat) => HarvestCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HarvestSmallCaps(stat.label),
                  const SizedBox(height: 8),
                  Text(
                    stat.value,
                    style: const TextStyle(
                      color: HarvestUi.greenDark,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _photosSection() {
    const photos = [
      (emoji: '🍅', colors: [Color(0xFFFFB4B5), Color(0xFFE95D61)]),
      (emoji: '🧺', colors: [Color(0xFFBDE9C4), Color(0xFF4CAF50)]),
      (emoji: '📦', colors: [Color(0xFFE8F19A), Color(0xFF89B949)]),
    ];
    return Column(
      children: [
        const HarvestSectionHeading(title: 'Photos'),
        Row(
          children: List.generate(
            photos.length,
            (index) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 2 ? 0 : 10),
                child: Container(
                  height: 104,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: photos[index].colors,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    photos[index].emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _notesSection(FarmRecord harvest) {
    return Column(
      children: [
        const HarvestSectionHeading(title: 'Notes'),
        HarvestCard(
          child: Text(
            harvest.notes ??
                'Lower trusses ripened earlier than expected. First harvest of the cycle. Some cracking on 3 fruits — check calcium dosing in the next feed.',
            style: const TextStyle(
              color: Color(0xFF526C54),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _comparisonSection() {
    const values = [34.0, 49.0, 61.0, 76.0, 94.0];
    return Column(
      children: [
        const HarvestSectionHeading(title: 'Compare to last 5 harvests'),
        HarvestCard(
          child: Column(
            children: [
              SizedBox(
                height: 128,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(values.length, (index) {
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 25,
                            height: values[index],
                            decoration: BoxDecoration(
                              color: index == values.length - 1
                                  ? HarvestUi.green
                                  : HarvestUi.greenMedium,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '#${index + 1}',
                            style: const TextStyle(
                              color: HarvestUi.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: Color(0xFFEAF1E7)),
              ),
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Best cycle: #5 • 18 kg',
                      style: TextStyle(color: HarvestUi.muted, fontSize: 10),
                    ),
                  ),
                  Text(
                    '↑ 12% vs avg',
                    style: TextStyle(
                      color: HarvestUi.green,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _saleSection() {
    return const Column(
      children: [
        HarvestSectionHeading(title: 'Sale'),
        HarvestCard(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    _SaleIcon(icon: Icons.storefront_rounded),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kandy Central Market',
                            style: TextStyle(
                              color: HarvestUi.greenDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Oct 4 • 18 kg @ Rs. 670/kg',
                            style: TextStyle(
                              color: HarvestUi.muted,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Rs. 12,060',
                      style: TextStyle(
                        color: HarvestUi.greenDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: Color(0xFFEAF1E7)),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    _SaleIcon(icon: Icons.payments_outlined),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Payment received',
                            style: TextStyle(
                              color: HarvestUi.greenDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Cash • same day',
                            style: TextStyle(
                              color: HarvestUi.muted,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                    HarvestBadge(
                      label: 'PAID',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: HarvestOutlineButton(
            label: 'Add buyer',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Buyer workflow is not enabled in this build.'),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: HarvestPrimaryButton(
            label: 'Share report',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Report shared.')),
            ),
          ),
        ),
      ],
    );
  }

  FarmRecord _sampleHarvest() {
    final now = DateTime(2026, 10, 4, 7, 30);
    return FarmRecord(
      id: 'sample-harvest',
      userId: 'local-user',
      type: RecordType.harvest,
      cropName: 'Tomato',
      date: now,
      description: 'Tomato harvest from North Plot',
      harvestQuantity: 18,
      harvestUnit: 'kg',
      qualityRating: 4,
      notes:
          'Lower trusses ripened earlier than expected. First harvest of the cycle. Some cracking on 3 fruits — check calcium dosing in the next feed.',
      imageUrls: const [],
      createdAt: now,
      updatedAt: now,
    );
  }

  String _dateLabel(DateTime date) =>
      '${_monthName(date.month)} ${date.day}, ${date.year}';

  String _timeLabel(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _monthName(int month) => const [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ][month - 1];

  String _quantityLabel(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xCCFFFFFF),
              fontSize: 8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleIcon extends StatelessWidget {
  const _SaleIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: HarvestUi.greenLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 19, color: HarvestUi.green),
    );
  }
}
