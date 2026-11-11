import 'package:flutter/material.dart';

import '../../core/widgets/green_plan_bottom_navigation_bar.dart';

/// Carries the existing Home destinations through the calendar's pushed routes.
class HarvestModuleScope extends InheritedWidget {
  const HarvestModuleScope({
    required this.onDestinationSelected,
    required super.child,
    this.displayName = 'GreenPlan',
    this.onMenu,
    this.onProfile,
    this.onNotifications,
    this.unreadCount = 0,
    super.key,
  });

  final ValueChanged<int> onDestinationSelected;
  final String displayName;
  final VoidCallback? onMenu, onProfile, onNotifications;
  final int unreadCount;

  static HarvestModuleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HarvestModuleScope>();

  Widget wrap(Widget child) => HarvestModuleScope(
        onDestinationSelected: onDestinationSelected,
        displayName: displayName,
        onMenu: onMenu,
        onProfile: onProfile,
        onNotifications: onNotifications,
        unreadCount: unreadCount,
        child: child,
      );

  @override
  bool updateShouldNotify(HarvestModuleScope oldWidget) =>
      oldWidget.displayName != displayName ||
      oldWidget.unreadCount != unreadCount ||
      oldWidget.onDestinationSelected != onDestinationSelected;
}

class HarvestModuleRoute<T> extends MaterialPageRoute<T> {
  HarvestModuleRoute({
    required BuildContext context,
    required WidgetBuilder builder,
    super.settings,
  }) : super(builder: _scopedBuilder(context, builder));

  static WidgetBuilder _scopedBuilder(
    BuildContext context,
    WidgetBuilder builder,
  ) {
    final scope = HarvestModuleScope.maybeOf(context);
    return (context) {
      final page = builder(context);
      return scope?.wrap(page) ?? page;
    };
  }
}

class HarvestBottomNavigation extends StatelessWidget {
  const HarvestBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = HarvestModuleScope.maybeOf(context);
    if (scope == null) return const SizedBox.shrink();
    return GreenPlanBottomNavigationBar(
      currentIndex: 3,
      onDestinationSelected: scope.onDestinationSelected,
    );
  }
}
