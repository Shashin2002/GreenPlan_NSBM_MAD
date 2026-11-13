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
    GreenPlanNavigationDestination(
      'Designer',
      Icons.warehouse_outlined,
      isGreenhouse: true,
    ),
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
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: const Color(0x1A2E7D32),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const indicatorSize = 50.0;
              final indicatorLeft = constraints.maxWidth *
                      (currentIndex + .5) /
                      destinations.length -
                  indicatorSize / 2;
              return Stack(
                children: [
                  TweenAnimationBuilder<double>(
                    key: const Key('greenPlanNavIndicator'),
                    duration: reducedMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    tween: Tween(end: indicatorLeft),
                    builder: (context, left, child) => Positioned(
                      left: left,
                      top: 2,
                      child: child!,
                    ),
                    child: _ActiveNavigationIndicator(
                      destination: destinations[currentIndex],
                    ),
                  ),
                  Row(
                    children: List.generate(destinations.length, (index) {
                      final destination = destinations[index];
                      final selected = currentIndex == index;
                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: selected,
                          label: labels[index],
                          child: InkWell(
                            key: Key('greenPlanNav$index'),
                            onTap: () => onDestinationSelected(index),
                            borderRadius: BorderRadius.circular(18),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 50,
                                  child: selected
                                      ? null
                                      : Center(
                                          child: destination.iconWidget(
                                            color: green,
                                            size: 25,
                                          ),
                                        ),
                                ),
                                Text(
                                  labels[index],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textScaler: TextScaler.noScaling,
                                  style: TextStyle(
                                    color: selected ? green : inactive,
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class GreenPlanNavigationDestination {
  const GreenPlanNavigationDestination(
    this.label,
    this.icon, {
    this.isGreenhouse = false,
  });

  final String label;
  final IconData icon;
  final bool isGreenhouse;

  Widget iconWidget({required Color color, required double size}) =>
      isGreenhouse
          ? GreenhouseNavigationIcon(color: color, size: size)
          : Icon(icon, color: color, size: size);
}

class _ActiveNavigationIndicator extends StatelessWidget {
  const _ActiveNavigationIndicator({required this.destination});

  final GreenPlanNavigationDestination destination;

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('greenPlanNavActiveCircle'),
        width: 50,
        height: 50,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF61D300), Color(0xFF008510)],
          ),
          border: Border.fromBorderSide(BorderSide(color: Color(0x665FE900))),
          boxShadow: [
            BoxShadow(
              color: Color(0x403BA924),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Center(
          child: destination.iconWidget(color: Colors.white, size: 27),
        ),
      );
}

/// A compact outlined greenhouse with a peaked roof and framing ribs.
class GreenhouseNavigationIcon extends StatelessWidget {
  const GreenhouseNavigationIcon({
    required this.color,
    required this.size,
    super.key,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _GreenhouseNavigationIconPainter(color),
      );
}

class _GreenhouseNavigationIconPainter extends CustomPainter {
  const _GreenhouseNavigationIconPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final roofPeak = Offset(size.width / 2, size.height * .12);
    final left = Offset(size.width * .12, size.height * .44);
    final right = Offset(size.width * .88, size.height * .44);
    final baseLeft = Offset(size.width * .12, size.height * .88);
    final baseRight = Offset(size.width * .88, size.height * .88);
    final path = Path()
      ..moveTo(baseLeft.dx, baseLeft.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(roofPeak.dx, roofPeak.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(baseRight.dx, baseRight.dy)
      ..close();
    canvas
      ..drawPath(path, paint)
      ..drawLine(
        Offset(size.width * .28, size.height * .32),
        Offset(size.width * .28, size.height * .88),
        paint,
      )
      ..drawLine(
        Offset(size.width * .72, size.height * .32),
        Offset(size.width * .72, size.height * .88),
        paint,
      )
      ..drawLine(
        Offset(size.width * .12, size.height * .62),
        Offset(size.width * .88, size.height * .62),
        paint,
      );
  }

  @override
  bool shouldRepaint(_GreenhouseNavigationIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
