import 'package:flutter/material.dart';

class UnifiedDesignerDashboard extends StatelessWidget {
  const UnifiedDesignerDashboard({
    required this.onNewPlan,
    required this.onMyPlans,
    required this.onTemplates,
    required this.onMeasurement,
    super.key,
  });

  final VoidCallback onNewPlan;
  final VoidCallback onMyPlans;
  final VoidCallback onTemplates;
  final VoidCallback onMeasurement;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFEAF7EF),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 25),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF003D19), Color(0xFF087A2D)],
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.eco_rounded,
                          color: Color(0xFF9AFB00),
                          size: 34,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'GreenPlan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Spacer(),
                        Icon(
                          Icons.notifications_none,
                          color: Colors.white,
                        ),
                        SizedBox(width: 12),
                        CircleAvatar(
                          radius: 16,
                          child: Icon(Icons.person, size: 19),
                        ),
                      ],
                    ),
                    SizedBox(height: 30),
                    Text(
                      'Greenhouse Designer',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Plan, design and get a ready-to-use greenhouse plan with layout, plant count and cost estimation.',
                      style: TextStyle(
                        color: Color(0xFFD9F4DF),
                        height: 1.35,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Icon(
                        Icons.agriculture_rounded,
                        color: Color(0xAA9AFB00),
                        size: 76,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: GridView.count(
                  crossAxisCount:
                      MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: .8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _ActionCard(
                      Icons.add,
                      'New Greenhouse Plan',
                      'Create a custom plan step by step.',
                      onNewPlan,
                    ),
                    _ActionCard(
                      Icons.folder_open_outlined,
                      'My Plans',
                      'View, edit and manage your saved plans.',
                      onMyPlans,
                    ),
                    _ActionCard(
                      Icons.layers_outlined,
                      'Templates',
                      'Start with a ready-made crop layout.',
                      onTemplates,
                    ),
                    _ActionCard(
                      Icons.straighten,
                      'Plan from Measurement',
                      'Generate an editable plan from your land.',
                      onMeasurement,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard(this.icon, this.title, this.message, this.onTap);
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE1F7E4),
                  foregroundColor: const Color(0xFF00941F),
                  child: Icon(icon),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF526658)),
                ),
                const SizedBox(height: 8),
                const Icon(
                  Icons.arrow_circle_right_outlined,
                  color: Color(0xFF00941F),
                ),
              ],
            ),
          ),
        ),
      );
}
