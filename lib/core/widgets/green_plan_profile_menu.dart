import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

/// The shared account menu used by GreenPlan's Home and Designer headers.
class GreenPlanProfileMenu extends StatelessWidget {
  const GreenPlanProfileMenu({
    required this.child,
    required this.onProfile,
    super.key,
    this.onGreenhouses,
    this.onOpenSettings,
    this.onLogout,
  });

  final Widget child;
  final VoidCallback onProfile;
  final VoidCallback? onGreenhouses, onOpenSettings, onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
            AppLocalizations(const Locale('en'));
    return PopupMenuButton<String>(
      tooltip: l10n.profileNav,
      onSelected: (choice) {
        if (choice == 'profile') {
          onProfile();
        } else if (choice == 'greenhouses') {
          onGreenhouses?.call();
        } else if (choice == 'settings') {
          onOpenSettings?.call();
        } else if (choice == 'logout') {
          onLogout?.call();
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        PopupMenuItem<String>(
          value: 'profile',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person_outline, size: 19),
              const SizedBox(width: 12),
              Text(l10n.profileNav),
            ],
          ),
        ),
        if (onGreenhouses != null)
          PopupMenuItem<String>(
            value: 'greenhouses',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warehouse_outlined, size: 19),
                const SizedBox(width: 12),
                Text(l10n.myGreenhouses),
              ],
            ),
          ),
        if (onOpenSettings != null)
          PopupMenuItem<String>(
            value: 'settings',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.settings_outlined, size: 19),
                const SizedBox(width: 12),
                Text(l10n.settings),
              ],
            ),
          ),
        if (onLogout != null)
          PopupMenuItem<String>(
            value: 'logout',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFC62828),
                  size: 19,
                ),
                const SizedBox(width: 12),
                Text(l10n.logout),
              ],
            ),
          ),
      ],
      child: Padding(padding: const EdgeInsets.all(6), child: child),
    );
  }
}
