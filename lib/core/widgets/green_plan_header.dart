import 'package:flutter/material.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class GreenPlanHeader extends StatelessWidget {
  const GreenPlanHeader({
    required this.displayName,
    required this.onMenu,
    required this.onProfile,
    required this.onNotifications,
    super.key,
    this.unreadCount = 0,
  });
  final String displayName;
  final VoidCallback onMenu, onProfile, onNotifications;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF003D22),
            Color(0xFF005B2E),
            Color(0xFF208522),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
          child: Row(
            children: [
              IconButton(
                onPressed: onMenu,
                tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const Icon(Icons.eco, color: Color(0xFF98E611), size: 35),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: AppLocalizations.of(context)
                                  .message('uiGreen'),
                              style: const TextStyle(color: Colors.white),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context)
                                  .message('uiPlan'),
                              style: const TextStyle(
                                color: Color(0xFFA9E600),
                              ),
                            ),
                          ],
                        ),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context).message('dashboardSubtitle'),
                      maxLines: 1,
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ],
                ),
              ),
              Semantics(
                label:
                    '${l.text('notifications')}: $unreadCount ${l.text('noticeUnread')}',
                child: Stack(
                  children: [
                    IconButton(
                      key: const Key('notification-bell'),
                      onPressed: onNotifications,
                      tooltip: l.text('notifications'),
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    if (unreadCount > 0)
                      const Positioned(
                        right: 10,
                        top: 9,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0xFFFF392A),
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox(width: 9, height: 9),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onProfile,
                tooltip: l.text('profileNav'),
                icon: CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFD3FFAD),
                  child: Text(
                    displayName.isEmpty
                        ? 'G'
                        : displayName.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF004224),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
