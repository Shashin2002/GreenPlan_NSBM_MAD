import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

enum HomeFeatureDestination {
  newPlan,
  myGreenhouses,
  cropAdvisor,
  cropLibrary,
  fertilizerSchedule,
  mixCalculator,
  inventory,
  plantingLog,
  growthCalendar,
  harvestCalendar,
  logHarvest,
  incomeTracker,
  costAnalysis,
  reminders,
}

class HomeQuickAction {
  const HomeQuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

enum HomePrimaryDestination {
  createTask,
  scanDisease,
  weather,
  knowledge,
  aiDoctor,
  yieldPrediction,
  fieldMap,
}

/// The primary actions used by Home, shared with navigation regression tests.
List<HomeQuickAction> homePrimaryActions({
  required AppLocalizations l10n,
  required ValueChanged<HomePrimaryDestination> onOpen,
  bool includeCreateTask = true,
}) {
  return [
    if (includeCreateTask)
      HomeQuickAction(
        label: l10n.createTask,
        icon: Icons.add_circle_outline,
        color: const Color(0xFF4CAF50),
        onTap: () => onOpen(HomePrimaryDestination.createTask),
      ),
    HomeQuickAction(
      label: l10n.scanDisease,
      icon: Icons.document_scanner,
      color: const Color(0xFFE91E63),
      onTap: () => onOpen(HomePrimaryDestination.scanDisease),
    ),
    HomeQuickAction(
      label: l10n.weather,
      icon: Icons.cloud,
      color: const Color(0xFF0277BD),
      onTap: () => onOpen(HomePrimaryDestination.weather),
    ),
    HomeQuickAction(
      label: l10n.knowledge,
      icon: Icons.menu_book,
      color: const Color(0xFF00695C),
      onTap: () => onOpen(HomePrimaryDestination.knowledge),
    ),
    HomeQuickAction(
      label: l10n.aiDoctor,
      icon: Icons.medical_services,
      color: const Color(0xFF9C27B0),
      onTap: () => onOpen(HomePrimaryDestination.aiDoctor),
    ),
    HomeQuickAction(
      label: l10n.yieldPrediction,
      icon: Icons.auto_graph,
      color: const Color(0xFF3F51B5),
      onTap: () => onOpen(HomePrimaryDestination.yieldPrediction),
    ),
    HomeQuickAction(
      label: l10n.fieldMap,
      icon: Icons.map,
      color: const Color(0xFF795548),
      onTap: () => onOpen(HomePrimaryDestination.fieldMap),
    ),
  ];
}

class HomeFeatureEntry {
  const HomeFeatureEntry({
    required this.destination,
    required this.label,
    required this.icon,
    required this.color,
    this.disabledReason,
  });

  final HomeFeatureDestination destination;
  final String label;
  final IconData icon;
  final Color color;
  final String? disabledReason;

  bool get isEnabled => disabledReason == null;
}

const homeFeatureEntries = <HomeFeatureEntry>[
  HomeFeatureEntry(
    destination: HomeFeatureDestination.reminders,
    label: 'Reminders',
    icon: Icons.notifications_none_outlined,
    color: Color(0xFF17831E),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.newPlan,
    label: 'New Plan',
    icon: Icons.add_home_work_outlined,
    color: Color(0xFF388E3C),
    disabledReason: 'Greenhouse setup is not available yet.',
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.myGreenhouses,
    label: 'My Greenhouses',
    icon: Icons.roofing_outlined,
    color: Color(0xFF558B2F),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.cropAdvisor,
    label: 'Crop Advisor',
    icon: Icons.lightbulb_outline,
    color: Color(0xFFEF6C00),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.cropLibrary,
    label: 'Crop Library',
    icon: Icons.menu_book_outlined,
    color: Color(0xFF00897B),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.fertilizerSchedule,
    label: 'Fertilizer Schedule',
    icon: Icons.event_note,
    color: Color(0xFF689F38),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.mixCalculator,
    label: 'Mix Calculator',
    icon: Icons.science_outlined,
    color: Color(0xFF2E7D32),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.inventory,
    label: 'Inventory',
    icon: Icons.inventory_2_outlined,
    color: Color(0xFF5D4037),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.plantingLog,
    label: 'Planting Log',
    icon: Icons.grass_outlined,
    color: Color(0xFF7CB342),
    disabledReason: 'Planting history is not available yet.',
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.growthCalendar,
    label: 'Growth Calendar',
    icon: Icons.calendar_month_outlined,
    color: Color(0xFF039BE5),
    disabledReason: 'A crop care calendar is not available yet.',
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.harvestCalendar,
    label: 'Harvest Calendar',
    icon: Icons.event_available_outlined,
    color: Color(0xFFF9A825),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.logHarvest,
    label: 'Log Harvest',
    icon: Icons.agriculture_outlined,
    color: Color(0xFF8D6E63),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.incomeTracker,
    label: 'Income Tracker',
    icon: Icons.trending_up,
    color: Color(0xFF00897B),
  ),
  HomeFeatureEntry(
    destination: HomeFeatureDestination.costAnalysis,
    label: 'Cost Analysis',
    icon: Icons.analytics_outlined,
    color: Color(0xFF5E35B1),
  ),
];

String _featureLabel(AppLocalizations l, String key) =>
    AppLocalizations.keysFor(l.locale).contains(key)
        ? l.text(key)
        : l.catalogText(key);

class HomeQuickActions extends StatefulWidget {
  const HomeQuickActions({
    required this.existingActions,
    required this.onOpenFeature,
    super.key,
    this.referenceLayout = false,
  });

  final bool referenceLayout;
  final List<HomeQuickAction> existingActions;
  final ValueChanged<HomeFeatureDestination> onOpenFeature;

  @override
  State<HomeQuickActions> createState() => _HomeQuickActionsState();
}

class _HomeQuickActionsState extends State<HomeQuickActions> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
    final extraLabelHeight = l.locale.languageCode == 'si' ? 16.0 : 0.0;
    final available = homeFeatureEntries.where((entry) => entry.isEnabled);
    final unavailable = homeFeatureEntries.where((entry) => !entry.isEnabled);
    final visibleEntries = widget.referenceLayout
        ? available
        : available.where(
            (entry) =>
                _showAll ||
                entry.destination == HomeFeatureDestination.myGreenhouses,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.referenceLayout)
          Row(
            children: [
              Expanded(
                child: Text(
                  l.quickActions,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton.icon(
                key: const Key('quick-actions-toggle'),
                onPressed: () => setState(() => _showAll = !_showAll),
                icon: Icon(
                  _showAll ? Icons.expand_less : Icons.arrow_forward,
                  size: 16,
                ),
                label: Text(
                  _showAll
                      ? l.text('dashboardShowLess')
                      : l.text('dashboardViewAll'),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF17831E),
                  textStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns =
                widget.referenceLayout && constraints.maxWidth >= 1050
                    ? 8
                    : widget.referenceLayout && constraints.maxWidth >= 760
                        ? 6
                        : constraints.maxWidth < 340
                            ? 4
                            : 5;
            final cardWidth =
                (constraints.maxWidth - (columns - 1) * 8) / columns;
            final actions = <Widget>[
              for (final action in widget.existingActions)
                SizedBox(
                  width: cardWidth,
                  height: (82.0 +
                          extraLabelHeight +
                          (widget.referenceLayout || _showAll ? 36 : 10)) *
                      MediaQuery.textScalerOf(context).scale(1),
                  child: _QuickActionCard(
                    label: action.label,
                    icon: action.icon,
                    color: action.color,
                    onTap: action.onTap,
                  ),
                ),
              for (final entry in visibleEntries)
                SizedBox(
                  width: cardWidth,
                  height: (82.0 +
                          extraLabelHeight +
                          (widget.referenceLayout || _showAll ? 36 : 10)) *
                      MediaQuery.textScalerOf(context).scale(1),
                  child: _QuickActionCard(
                    label: _featureLabel(
                      l,
                      <String, String>{
                            'My Greenhouses': 'myGreenhouses',
                            'Crop Advisor': 'cropAdvisor',
                            'Crop Library': 'cropLibrary',
                            'Mix Calculator': 'mixCalculator',
                            'Harvest Calendar': 'harvestCalendar',
                            'Log Harvest': 'logHarvest',
                            'Income Tracker': 'incomeTracker',
                            'Cost Analysis': 'costAnalysis',
                            'Inventory': 'fertilizerInventoryTitle',
                            'Fertilizer Schedule': 'fcFertilizer',
                            'Reminders': 'fcReminders',
                            'Planting Log': 'plantingLog',
                            'Growth Calendar': 'growthCalendar',
                          }[entry.label] ??
                          entry.label,
                    ),
                    icon: entry.icon,
                    color: entry.color,
                    cardKey: Key('quick-action-${entry.destination.name}'),
                    onTap: () => widget.onOpenFeature(entry.destination),
                  ),
                ),
              if (_showAll && !widget.referenceLayout)
                for (final entry in unavailable)
                  SizedBox(
                    width: cardWidth,
                    height: (82.0 +
                            extraLabelHeight +
                            (widget.referenceLayout || _showAll ? 36 : 10)) *
                        MediaQuery.textScalerOf(context).scale(1),
                    child: _QuickActionCard(
                      label: _featureLabel(
                        l,
                        <String, String>{
                              'My Greenhouses': 'myGreenhouses',
                              'Crop Advisor': 'cropAdvisor',
                              'Crop Library': 'cropLibrary',
                              'Mix Calculator': 'mixCalculator',
                              'Harvest Calendar': 'harvestCalendar',
                              'Log Harvest': 'logHarvest',
                              'Income Tracker': 'incomeTracker',
                              'Cost Analysis': 'costAnalysis',
                              'Inventory': 'fertilizerInventoryTitle',
                              'Fertilizer Schedule': 'fcFertilizer',
                              'Reminders': 'fcReminders',
                              'Planting Log': 'plantingLog',
                              'Growth Calendar': 'growthCalendar',
                            }[entry.label] ??
                            entry.label,
                      ),
                      icon: entry.icon,
                      color: entry.color,
                      cardKey: Key('quick-action-${entry.destination.name}'),
                      disabledReason: entry.disabledReason,
                    ),
                  ),
            ];
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: actions,
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.label,
    required this.icon,
    required this.color,
    this.cardKey,
    this.onTap,
    this.disabledReason,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Key? cardKey;
  final VoidCallback? onTap;
  final String? disabledReason;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final semanticLabel = enabled
        ? label
        : AppLocalizations.of(context)
            .message('homeUnavailableActionSemantics', {
            'label': label,
            'reason':
                AppLocalizations.of(context).catalogText(disabledReason ?? ''),
          });
    return Semantics(
      key: cardKey,
      button: true,
      enabled: enabled,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: enabled
            ? label
            : AppLocalizations.of(context).message('uiComingSoon63e356', {
                'value0': AppLocalizations.of(context)
                    .catalogText(disabledReason ?? ''),
              }),
        child: Material(
          color: Colors.white,
          elevation: 2,
          shadowColor: color.withValues(alpha: .15),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor:
                        color.withValues(alpha: enabled ? .04 : .02),
                    child: Icon(
                      icon,
                      size: 27,
                      color: enabled ? color : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: enabled ? Colors.grey[700] : Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                    maxLines:
                        Localizations.localeOf(context).languageCode == 'si'
                            ? 4
                            : 2,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!enabled)
                    Text(
                      AppLocalizations.of(context).message('uiComingSoon'),
                      style: const TextStyle(fontSize: 8, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
