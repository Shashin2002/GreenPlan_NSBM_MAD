import 'package:flutter/material.dart';

const advisorInk = Color(0xFF103B23);
const advisorGreen = Color(0xFF16A313);

enum AdvisorTool {
  cropHealth,
  greenhouse,
  irrigation,
  disease,
  yieldAdvice,
  weather,
  crops,
  prices,
  knowledge,
  fieldMap,
  harvestCalendar,
  logHarvest,
  income,
  costs,
  farmProfile,
  cropAdvisor,
  myGreenhouses,
  farmRecords
}

class AdvisorWelcome extends StatefulWidget {
  const AdvisorWelcome({
    required this.onPrompt,
    required this.onTool,
    super.key,
  });
  final ValueChanged<String> onPrompt;
  final ValueChanged<AdvisorTool> onTool;
  @override
  State<AdvisorWelcome> createState() => _AdvisorWelcomeState();
}

class _AdvisorWelcomeState extends State<AdvisorWelcome> {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxWidth < 500;
          return Container(
            key: const Key('advisor-welcome'),
            padding: EdgeInsets.all(compact ? 15 : 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF8FFFC),
                  Color(0xFFF2FBFF),
                  Color(0xFFE1F8EC),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: compact ? 94 : 190,
                      height: compact ? 130 : 190,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFFC2EF8C),
                                  Color(0xFFE8FAE6),
                                ],
                              ),
                            ),
                          ),
                          Image.asset(
                            'assets/advisor_robot.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stack) => const Icon(
                              Icons.smart_toy_outlined,
                              color: advisorGreen,
                              size: 78,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello! I’m your',
                            style: TextStyle(
                              fontSize: compact ? 19 : 27,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF121B16),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'GreenPlan Greenhouse Advisor. 🌱',
                            style: TextStyle(
                              fontSize: compact ? 20 : 27,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: advisorInk,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ask in English, සිංහල or தமிழ் — I’ll help you with your greenhouse and crop needs.',
                            style: TextStyle(
                              fontSize: compact ? 12 : 16,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
}
