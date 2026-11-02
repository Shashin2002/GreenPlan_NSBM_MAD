import 'package:flutter/material.dart';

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
    GreenPlanNavigationDestination('Designer', Icons.agriculture_rounded),
    GreenPlanNavigationDestination('AI Bot', Icons.smart_toy_outlined),
    GreenPlanNavigationDestination('Calendar', Icons.calendar_month_rounded),
    GreenPlanNavigationDestination('Analytics', Icons.analytics_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black26,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: List.generate(destinations.length, (index) {
              final destination = destinations[index];
              final selected = currentIndex == index;
              final color = selected ? green : inactive;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: '${destination.label}${selected ? ', selected' : ''}',
                  child: InkWell(
                    key: Key('greenPlanNav$index'),
                    onTap: () => onDestinationSelected(index),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            height: 3,
                            width: selected ? 22 : 0,
                            decoration: BoxDecoration(
                              color: green,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          Icon(destination.icon, color: color, size: 25),
                          Text(
                            destination.label,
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
