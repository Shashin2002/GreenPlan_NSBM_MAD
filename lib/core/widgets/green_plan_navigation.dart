import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'green_plan_bottom_navigation_bar.dart';

/// Desktop counterpart to the shared five destination mobile navigation.
class GreenPlanNavigation extends StatelessWidget {
  const GreenPlanNavigation({
    required this.currentIndex,
    required this.onDestinationSelected,
    this.compact = false,
    super.key,
  });
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool compact;
  @override
  Widget build(BuildContext context) => _build(
        context,
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
            AppLocalizations(const Locale('en')),
      );
  Widget _build(BuildContext context, AppLocalizations l) => Material(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(compact ? 6 : 16),
            child: ListView(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: compact ? 18 : 28),
                  child: Row(
                    mainAxisAlignment: compact
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: [
                      const Icon(Icons.eco, color: Color(0xFF35C900), size: 34),
                      if (!compact) ...[
                        const SizedBox(width: 8),
                        const Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'GreenPlan',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 25,
                                color: Color(0xFF064D29),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                for (var i = 0; i < 5; i++)
                  Padding(
                    padding: EdgeInsets.only(bottom: compact ? 6 : 10),
                    child: ListTile(
                      key: Key('dashboard-sidebar-$i'),
                      selected: currentIndex == i,
                      selectedTileColor: const Color(0xFF35C900),
                      selectedColor: const Color(0xFF064D29),
                      shape: const StadiumBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: compact ? 0 : 16,
                      ),
                      minLeadingWidth: 0,
                      leading: compact
                          ? Tooltip(
                              message: [
                                l.text('dashboardHome'),
                                l.text('dashboardDesigner'),
                                l.text('dashboardBot'),
                                l.text('dashboardCalendar'),
                                l.analytics,
                              ][i],
                              child: GreenPlanBottomNavigationBar
                                  .destinations[i]
                                  .iconWidget(
                                color: currentIndex == i
                                    ? const Color(0xFF064D29)
                                    : const Color(0xFF49454F),
                                size: 24,
                              ),
                            )
                          : GreenPlanBottomNavigationBar.destinations[i]
                              .iconWidget(
                              color: currentIndex == i
                                  ? const Color(0xFF064D29)
                                  : const Color(0xFF49454F),
                              size: 24,
                            ),
                      title: compact
                          ? null
                          : Text(
                              [
                                l.text('dashboardHome'),
                                l.text('dashboardDesigner'),
                                l.text('dashboardBot'),
                                l.text('dashboardCalendar'),
                                l.analytics,
                              ][i],
                            ),
                      onTap: () => onDestinationSelected(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}
