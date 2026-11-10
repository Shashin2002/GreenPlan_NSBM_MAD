import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

/// The primary navigation used by authenticated GreenPlan screens.
///
/// Keeping destinations here gives every consumer the same labels, semantics,
/// spacing, and selected-state treatment.
class GreenPlanBottomNavigationBar extends StatelessWidget {
  const GreenPlanBottomNavigationBar({
    required this.currentIndex,
    required this.onDestinationSelected,
    super.key,
  }) : assert(currentIndex >= 0 && currentIndex < destinations.length);

  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  static const Color green = Color(0xFF2E7D32);
  static const Color inactive = Color(0xFF7A837C);

  static const List<GreenPlanNavigationDestination> destinations = [
    GreenPlanNavigationDestination('Home', Icons.home_rounded),
    GreenPlanNavigationDestination('Designer', Icons.eco_outlined),
    GreenPlanNavigationDestination('AI Bot', Icons.smart_toy_outlined),
    GreenPlanNavigationDestination('Calendar', Icons.calendar_month_outlined),
    GreenPlanNavigationDestination('Analytics', Icons.analytics_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
    final labels = [
      l.text('dashboardHome'),
      l.text('dashboardDesigner'),
      l.text('dashboardBot'),
      l.text('dashboardCalendar'),
      l.analytics,
    ];
    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: const Color(0x1A2E7D32),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: List.generate(destinations.length, (index) {
              final destination = destinations[index];
              final selected = currentIndex == index;
              final color = selected ? Colors.white : green;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: labels[index],
                  child: InkWell(
                    key: Key('greenPlanNav$index'),
                    onTap: () => onDestinationSelected(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF61D300), Color(0xFF008510)],
                              )
                            : null,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: selected
                            ? [
                                const BoxShadow(
                                  color: Color(0x303BA924),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      padding: const EdgeInsets.only(top: 4, bottom: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(destination.icon, color: color, size: 25),
                          const SizedBox(height: 4),
                          Text(
                            labels[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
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
        ),
      ),
    );
  }
}

class GreenPlanNavigationDestination {
  const GreenPlanNavigationDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}
