import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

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
    required this.language,
    required this.onLanguage,
    required this.onPrompt,
    required this.onTool,
    super.key,
  });
  final String language;
  final ValueChanged<String> onLanguage, onPrompt;
  final ValueChanged<AdvisorTool> onTool;
  @override
  State<AdvisorWelcome> createState() => _AdvisorWelcomeState();
}

class _AdvisorWelcomeState extends State<AdvisorWelcome> {
  bool _showNotice = true;
  static const _tools = [
    (AdvisorTool.cropHealth, Icons.spa_outlined, 'Crop Health\nDiagnosis'),
    (AdvisorTool.greenhouse, Icons.house_outlined, 'Greenhouse\nPlanning'),
    (
      AdvisorTool.irrigation,
      Icons.water_drop_outlined,
      'Irrigation &\nFertilization'
    ),
    (AdvisorTool.disease, Icons.healing_outlined, 'Plant Disease\nGuidance'),
    (
      AdvisorTool.yieldAdvice,
      Icons.bar_chart_rounded,
      'Crop Care &\nYield Advice'
    ),
  ];
  static const _prompts = [
    (Icons.spa_outlined, 'Is my tomato plant showing a disease?'),
    (Icons.layers_outlined, 'Help me plan crops for a 12 m × 6 m greenhouse.'),
    (
      Icons.water_drop_outlined,
      'Suggest an irrigation schedule for cucumbers.'
    ),
    (Icons.shield_outlined, 'How can I prevent and manage leaf spot disease?'),
  ];
  static const _examples = [
    (Icons.eco, 'My tomato leaves have brown spots. What could be the cause?'),
    (
      Icons.house_outlined,
      'What are the best greenhouse size and crop plan for 500 tomato plants?'
    ),
    (Icons.compost, 'How much fertilizer do I need for cucumbers?'),
    (
      Icons.water_drop_outlined,
      'Compare drip irrigation and sprinkler systems for greenhouse crops.'
    ),
  ];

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
                            AppLocalizations.of(context)
                                .message('uiHelloIMYour'),
                            style: TextStyle(
                              fontSize: compact ? 19 : 27,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF121B16),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            AppLocalizations.of(context)
                                .message('uiGreenPlanGreenhouseAdvisor'),
                            style: TextStyle(
                              fontSize: compact ? 20 : 27,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: advisorInk,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(context)
                                .message('uiAskInEnglishOrILlHelpYouWith'),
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
                const SizedBox(height: 13),
                Row(
                  children: [
                    for (final entry in const [
                      ('en', 'English', '文'),
                      ('si', 'සිංහල', 'සි'),
                      ('ta', 'தமிழ்', 'அ'),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _surface(
                            selected: widget.language == entry.$1,
                            child: InkWell(
                              key: Key('advisor-language-${entry.$1}'),
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => widget.onLanguage(entry.$1),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 11,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      entry.$3,
                                      style: const TextStyle(
                                        color: advisorGreen,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        entry.$2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final tool in _tools)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _surface(
                            child: InkWell(
                              key: Key('advisor-tool-${tool.$1.name}'),
                              onTap: () => widget.onTool(tool.$1),
                              borderRadius: BorderRadius.circular(18),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                  vertical: 12,
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      tool.$2,
                                      size: compact ? 28 : 37,
                                      color: tool.$1 == AdvisorTool.irrigation
                                          ? const Color(0xFF079EF5)
                                          : advisorGreen,
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      tool.$3,
                                      maxLines: 3,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: compact ? 9 : 13,
                                        height: 1.25,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (_showNotice) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F6DE),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info, color: Color(0xFF40BD38)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).message(
                              'uiICanHelpYouDiagnoseCropProblemsPlanGreenhouse',
                            ),
                            style: const TextStyle(fontSize: 12, height: 1.4),
                          ),
                        ),
                        IconButton(
                          key: const Key('advisor-dismiss-intro'),
                          tooltip: AppLocalizations.of(context)
                              .message('uiDismissIntroduction'),
                          onPressed: () => setState(() => _showNotice = false),
                          icon: const Icon(
                            Icons.close,
                            size: 20,
                            color: advisorGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Text(
                  AppLocalizations.of(context).message('uiHowCanIHelpToday'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: advisorInk,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: advisorGreen,
                      size: 22,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      AppLocalizations.of(context).message('uiTryAsking'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 9,
                  children: [
                    for (final prompt in _prompts)
                      SizedBox(
                        width: compact
                            ? box.maxWidth - 36
                            : (box.maxWidth - 64) / 2,
                        child: _prompt(prompt.$1, prompt.$2),
                      ),
                  ],
                ),
                const SizedBox(height: 17),
                _surface(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline,
                              color: advisorGreen,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                AppLocalizations.of(context)
                                    .message('uiExampleQuestions'),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final example in _examples)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: _prompt(
                              example.$1,
                              example.$2,
                              small: true,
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
  Widget _prompt(IconData icon, String question, {bool small = false}) =>
      _surface(
        child: InkWell(
          onTap: () => widget.onPrompt(question),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: small ? 9 : 13,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: icon == Icons.water_drop_outlined
                      ? const Color(0xFF039EF6)
                      : advisorGreen,
                  size: small ? 25 : 29,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    question,
                    style: TextStyle(
                      fontSize: small ? 12 : 13,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.chevron_right,
                  color: advisorGreen,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      );
  Widget _surface({required Widget child, bool selected = false}) => Material(
        color: Colors.transparent,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: selected
                  ? const [Color(0xFFF1FFE1), Color(0xFFDFFCCF)]
                  : const [Colors.white, Color(0xFFF4FCFA)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? Colors.white : const Color(0xFFE3EFED),
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1222784D),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: child,
        ),
      );
}
