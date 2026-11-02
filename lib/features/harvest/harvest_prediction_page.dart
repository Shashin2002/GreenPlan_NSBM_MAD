import 'package:flutter/material.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';
import 'package:smart_gebere/features/harvest/harvest_calendar_page.dart';
import 'package:smart_gebere/features/harvest/harvest_ui.dart';
import 'package:smart_gebere/features/harvest/log_harvest_page.dart';

class HarvestPredictionPage extends StatelessWidget {
  const HarvestPredictionPage({super.key});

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
              const HarvestAppHeader(
                title: 'Harvest Prediction',
                subtitle: 'AI forecast from your history',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _predictionHero(),
                    const SizedBox(height: 20),
                    _whySection(),
                    const SizedBox(height: 20),
                    _timelineSection(),
                    const SizedBox(height: 20),
                    _accuracySection(),
                    const SizedBox(height: 20),
                    _reminderCard(context),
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

  Widget _predictionHero() {
    return const HarvestHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HarvestSmallCaps(
            'NEXT HARVEST PREDICTED',
            color: Colors.white,
          ),
          SizedBox(height: 10),
          Text(
            '7 days',
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Sunday, Oct 11',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Confidence 87% • based on 5 past harvests',
            style: TextStyle(color: Colors.white, fontSize: 11),
          ),
          SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              _HeroPill(label: '🍅 North Plot'),
              _HeroPill(label: 'Est. 22 kg'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _whySection() {
    return const Column(
      children: [
        HarvestSectionHeading(title: 'Why this date?'),
        HarvestCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'The AI looked at your last 5 tomato harvests. Intervals averaged 7.2 days. Current growth signals (flowering stage, weather) suggest this cycle will be similar.',
                style: TextStyle(
                  color: Color(0xFF526C54),
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
              SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: HarvestStatTile(
                      label: 'INTERVAL',
                      value: '7.2 d',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: HarvestStatTile(
                      label: 'AVG YIELD',
                      value: '17 kg',
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: HarvestStatTile(
                      label: 'SAMPLES',
                      value: '5',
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

  Widget _timelineSection() {
    const entries = [
      (date: 'Oct 11', estimate: 'Est. 22 kg', current: true),
      (date: 'Oct 18', estimate: 'Est. 24 kg', current: false),
      (date: 'Oct 25', estimate: 'Est. 26 kg', current: false),
      (date: 'Nov 1', estimate: 'Est. 22 kg', current: false),
    ];
    return Column(
      children: [
        const HarvestSectionHeading(
          title: 'Prediction timeline',
          subtitle: 'Next 4 harvests',
        ),
        HarvestCard(
          child: Column(
            children: List.generate(entries.length, (index) {
              final entry = entries[index];
              return Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: entry.current
                              ? HarvestUi.green
                              : HarvestUi.greenLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: entry.current
                                ? Colors.white
                                : HarvestUi.greenDark,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.date,
                              style: const TextStyle(
                                color: HarvestUi.greenDark,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'North Plot • Tomato',
                              style: TextStyle(
                                color: HarvestUi.muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      HarvestBadge(
                        label: entry.estimate,
                        color: entry.current
                            ? Colors.white
                            : const Color(0xFF68796A),
                        backgroundColor: entry.current
                            ? HarvestUi.green
                            : const Color(0xFFECEFEA),
                      ),
                    ],
                  ),
                  if (index != entries.length - 1)
                    Row(
                      children: [
                        Container(
                          width: 36,
                          alignment: Alignment.center,
                          child: Container(
                            width: 2,
                            height: 17,
                            color: HarvestUi.greenLighter,
                          ),
                        ),
                      ],
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _accuracySection() {
    const predicted = [0.7, 0.88, 0.76, 0.62];
    const actual = [0.62, 0.8, 0.68, 0.55];
    const labels = ['Sep', 'Oct', 'Aug', 'Jul'];

    return Column(
      children: [
        const HarvestSectionHeading(title: 'Historical accuracy'),
        HarvestCard(
          child: Column(
            children: [
              SizedBox(
                height: 138,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(labels.length, (index) {
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 108,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    width: 18,
                                    height: predicted[index] * 100,
                                    decoration: const BoxDecoration(
                                      color: HarvestUi.greenLighter,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(7),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Container(
                                    width: 18,
                                    height: actual[index] * 100,
                                    decoration: const BoxDecoration(
                                      color: HarvestUi.greenMedium,
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(7),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            labels[index],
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
              const SizedBox(height: 14),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ChartLegend(
                    color: HarvestUi.greenLighter,
                    label: 'Predicted',
                  ),
                  _ChartLegend(color: HarvestUi.green, label: 'Actual'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reminderCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HarvestUi.green,
        borderRadius: BorderRadius.circular(HarvestUi.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.notifications_active_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reminder scheduled',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "We'll remind you 1 day before each predicted harvest so you can prepare crates and buyers.",
                      style: TextStyle(
                        color: Color(0xD9FFFFFF),
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          HarvestPrimaryButton(
            label: 'Manage reminders',
            backgroundColor: Colors.white,
            foregroundColor: HarvestUi.green,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Reminder settings opened.')),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: HarvestUi.muted, fontSize: 10),
        ),
      ],
    );
  }
}
