import 'package:flutter/widgets.dart';

/// Handles system back for the app's primary, in-place tab navigation.
///
/// Routes pushed above this scope (including dialogs) receive the pop before
/// it does. At the shell itself, Back returns from a secondary tab to Home;
/// Home is left poppable so Android retains its normal exit behavior.
class PrimaryNavigationPopScope extends StatelessWidget {
  const PrimaryNavigationPopScope({
    required this.selectedIndex,
    required this.onReturnToHome,
    required this.child,
    this.onSecondaryTabBack,
    super.key,
  });

  final int selectedIndex;
  final VoidCallback onReturnToHome;
  final Widget child;
  final bool Function()? onSecondaryTabBack;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
        canPop: selectedIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && selectedIndex != 0) {
            if (onSecondaryTabBack?.call() ?? false) return;
            onReturnToHome();
          }
        },
        child: child,
      );
}
