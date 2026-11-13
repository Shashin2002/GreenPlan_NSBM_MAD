import 'package:flutter/material.dart';
import 'package:smart_gebere/features/personal_profile/profile_photo.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

const dashboardGreen = Color(0xFF17831E);
// Keep the dashboard and bottom navigation aligned on large displays while
// letting the dashboard use the full browser width at common desktop sizes.
const homeDashboardMaxWidth = 1920.0;

class ReferenceDashboard extends StatelessWidget {
  const ReferenceDashboard({
    required this.displayName,
    required this.greeting,
    required this.temperature,
    required this.condition,
    required this.weatherData,
    required this.onSettings,
    required this.onWeather,
    required this.onCrops,
    required this.statCards,
    required this.actions,
    required this.createdTasks,
    required this.expectedEvents,
    super.key,
    this.error,
    this.onNotifications,
    this.unreadCount = 0,
    this.weatherLoading = false,
    this.onRetryWeather,
    this.onLogout,
    this.onGreenhouses,
    this.onOpenSettings,
    this.onEvents,
    this.profilePhotoPath,
    this.profilePhotoUrl,
  });
  final String displayName, greeting, temperature, condition;
  final Map<String, dynamic>? weatherData;
  final VoidCallback onSettings, onWeather, onCrops;
  final List<Widget> statCards;
  final Widget actions, createdTasks, expectedEvents;
  final Widget? error;
  final VoidCallback? onNotifications;
  final int unreadCount;
  final bool weatherLoading;
  final VoidCallback? onRetryWeather, onLogout;
  final VoidCallback? onGreenhouses, onOpenSettings, onEvents;
  final String? profilePhotoPath, profilePhotoUrl;

  AppLocalizations _l(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizations(const Locale('en'));

  @override
  Widget build(BuildContext context) {
    final l = _l(context);
    return ColoredBox(
      color: const Color(0xFFF4F8FB),
      child: LayoutBuilder(
        builder: (context, viewport) {
          final contentWidth = viewport.maxWidth < homeDashboardMaxWidth
              ? viewport.maxWidth
              : homeDashboardMaxWidth;
          final desktop = contentWidth >= 1024;
          final heroHeight = desktop
              ? 220.0
              : contentWidth >= 600
                  ? 160.0
                  : contentWidth < 340
                      ? 160.0
                      : 145.0;
          final tasksSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _section(
                l.createdTasks,
                l.text('trackCropProgress'),
                Icons.spa_outlined,
                dashboardGreen,
                onCrops,
                l,
              ),
              createdTasks,
            ],
          );
          final eventsSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _section(
                l.expectedEvents,
                l.text('dashboardEvents'),
                Icons.event_available_outlined,
                const Color(0xFFFF9415),
                onEvents ?? onCrops,
                l,
              ),
              expectedEvents,
            ],
          );

          return SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                key: const Key('home-dashboard-surface'),
                constraints:
                    const BoxConstraints(maxWidth: homeDashboardMaxWidth),
                child: Column(
                  children: [
                    _mobileHeader(context),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        desktop ? 32 : 16,
                        desktop ? 28 : 20,
                        desktop ? 32 : 16,
                        desktop ? 96 : 110,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: SizedBox(
                              height: heroHeight *
                                  MediaQuery.textScalerOf(context).scale(1),
                              child: _banner(context, l),
                            ),
                          ),
                          const SizedBox(height: 14),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              const cardGap = 10.0;

                              // Three equal cards remain readable from tablet
                              // widths upwards. On phones, keep the two stats
                              // together and place Weather below rather than
                              // forcing all three into narrow columns.
                              if (constraints.maxWidth < 600) {
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _mobileStatsRow(),
                                    const SizedBox(height: cardGap),
                                    _weatherPanel(context),
                                  ],
                                );
                              }

                              final cardWidth =
                                  (constraints.maxWidth - (cardGap * 2)) / 3;

                              // The stat cards and Weather use the same width
                              // and stretched parent height.
                              return IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(
                                      width: cardWidth,
                                      child: statCards[0],
                                    ),
                                    const SizedBox(width: cardGap),
                                    SizedBox(
                                      width: cardWidth,
                                      child: statCards[1],
                                    ),
                                    const SizedBox(width: cardGap),
                                    SizedBox(
                                      width: cardWidth,
                                      child: _weatherPanel(context),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          if (error != null) ...[
                            const SizedBox(height: 12),
                            error!,
                          ],
                          const SizedBox(height: 18),
                          actions,
                          const SizedBox(height: 18),
                          if (desktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: tasksSection),
                                const SizedBox(width: 22),
                                Expanded(child: eventsSection),
                              ],
                            )
                          else ...[
                            tasksSection,
                            const SizedBox(height: 18),
                            eventsSection,
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // The account menu delegates profile and sign-out actions to Home.
  Widget _mobileStatsRow() => Row(
        children: [
          Expanded(child: statCards[0]),
          const SizedBox(width: 10),
          Expanded(child: statCards[1]),
        ],
      );

  Widget _accountMenu(BuildContext context) => PopupMenuButton<String>(
        tooltip: _l(context).profileNav,
        onSelected: (choice) {
          if (choice == 'profile') {
            onSettings();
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
                Text(_l(context).profileNav),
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
                  Text(_l(context).myGreenhouses),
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
                  Text(_l(context).settings),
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
                  Text(_l(context).logout),
                ],
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: _avatar(),
        ),
      );

  Widget _mobileHeader(BuildContext context) => ColoredBox(
        color: const Color(0xFF005B21),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
            child: Row(
              children: [
                IconButton(
                  tooltip:
                      MaterialLocalizations.of(context).openAppDrawerTooltip,
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  icon: const Icon(
                    Icons.menu,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const Icon(Icons.eco, color: Color(0xFF91DE18), size: 37),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Green',
                              style: TextStyle(color: Colors.white),
                            ),
                            TextSpan(
                              text: 'Plan',
                              style: TextStyle(
                                color: Color(0xFFB1E629),
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        _l(context).text('dashboardSubtitle'),
                        style:
                            const TextStyle(fontSize: 8, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: _l(context).text('notifications'),
                  onPressed: onNotifications ??
                      () => showModalBottomSheet<void>(
                            context: context,
                            showDragHandle: true,
                            builder: (context) => SafeArea(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _l(context).expectedEvents,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      height: 130,
                                      child: expectedEvents,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  icon: Badge(
                    isLabelVisible: unreadCount > 0,
                    label: unreadCount > 0
                        ? Text(unreadCount > 99 ? '99+' : '$unreadCount')
                        : null,
                    backgroundColor: const Color(0xFFFF3B30),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
                _accountMenu(context),
              ],
            ),
          ),
        ),
      );

  Widget _avatar() {
    final initials = displayName.isEmpty ? 'G' : displayName.substring(0, 1);
    if (profilePhotoPath != null || profilePhotoUrl != null) {
      return ProfilePhotoAvatar(
        photoPath: profilePhotoPath,
        photoUrl: profilePhotoUrl,
        initials: initials,
        radius: 19,
      );
    }
    return CircleAvatar(
      radius: 19,
      backgroundColor: const Color(0xFF619A64),
      child: Text(
        initials.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _banner(BuildContext context, AppLocalizations l) => Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedGreenhousePhoto(),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xB000481A), Color(0x0000481A)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$greeting, 👋',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l.text('dashboardWelcome'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _section(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
    AppLocalizations l,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: .75)],
                ),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: Colors.white, size: 23),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF717779),
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: onTap,
              child: Text(
                l.text('dashboardViewAll'),
                style: const TextStyle(
                  color: dashboardGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _weatherPanel(BuildContext context) => Semantics(
        button: true,
        label: '${_l(context).currentWeather}, $temperature, $condition',
        child: Material(
          borderRadius: BorderRadius.circular(14),
          color: const Color(0xFF187D2B),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onWeather,
            child: Container(
              key: const Key('home-weather-card'),
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFAC35), Color(0xFFE97A09)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x25218B2C),
                    blurRadius: 9,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _l(context).currentWeather,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (weatherLoading)
                    const SizedBox(
                      height: 28,
                      width: 28,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  else if (weatherData == null || temperature.startsWith('--'))
                    Row(
                      children: [
                        const Icon(Icons.cloud_off, color: Colors.white),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            _l(context).text('dashboardWeatherUnavailable'),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        if (onRetryWeather != null)
                          IconButton(
                            tooltip: _l(context).text('retry'),
                            visualDensity: VisualDensity.compact,
                            onPressed: onRetryWeather,
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            temperature,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.cloud_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ],
                    ),
                  Text(
                    condition,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Slow pan and zoom keep the photograph alive without moving dashboard text.
class AnimatedGreenhousePhoto extends StatefulWidget {
  const AnimatedGreenhousePhoto({super.key});

  @override
  State<AnimatedGreenhousePhoto> createState() =>
      _AnimatedGreenhousePhotoState();
}

class _AnimatedGreenhousePhotoState extends State<AnimatedGreenhousePhoto>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.stop();
      _motion.value = 0;
    } else if (!_motion.isAnimating) {
      _motion.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(_motion.value);
            return Transform.scale(
              scale: 1.04 + t * .07,
              child: Transform.translate(
                offset: Offset(t * 12 - 6, t * 4 - 2),
                child: child,
              ),
            );
          },
          child: Image.asset(
            'assets/dashboard_greenhouse_photo.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0, .15),
            excludeFromSemantics: true,
            errorBuilder: (context, error, stackTrace) =>
                const ColoredBox(color: Color(0xFF12692B)),
          ),
        ),
      );
}
