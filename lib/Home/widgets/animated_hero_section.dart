import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/features/weather_advisor/weather_advisor_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/settings_page.dart';

/// Animated GreenPlan greenhouse hero with accessible dashboard actions.
class AnimatedHeroSection extends StatefulWidget {
  const AnimatedHeroSection({
    required this.weatherData,
    required this.displayName,
    required this.getGreeting,
    required this.getWeatherTemperature,
    required this.connectivity,
    required this.onProfileTap,
    required this.onNotificationsTap,
    super.key,
  });
  final Map<String, dynamic>? weatherData;
  final String? displayName;
  final String Function() getGreeting;
  final String Function() getWeatherTemperature;
  final ConnectivityService connectivity;
  final VoidCallback onProfileTap;
  final VoidCallback onNotificationsTap;

  @override
  State<AnimatedHeroSection> createState() => _AnimatedHeroSectionState();
}

class _AnimatedHeroSectionState extends State<AnimatedHeroSection>
    with TickerProviderStateMixin {
  final FocusNode _profileFocusNode = FocusNode();

  // Animation controllers
  late AnimationController _floatingController;
  late AnimationController _pulseController;
  late AnimationController _sunController;
  late AnimationController _particleController;

  @override
  void initState() {
    super.initState();

    // Floating animation
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // Pulse animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    // Sun rotation
    _sunController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // Particle animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _pulseController.dispose();
    _sunController.dispose();
    _particleController.dispose();
    _profileFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 254,
      pinned: true,
      backgroundColor: const Color(0xFF065D25),
      foregroundColor: Colors.white,
      titleSpacing: 5,
      leadingWidth: 43,
      leading: Builder(
        builder: (scaffoldContext) => IconButton(
          tooltip:
              MaterialLocalizations.of(scaffoldContext).openAppDrawerTooltip,
          icon: const Icon(Icons.menu, color: Colors.white),
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          padding: EdgeInsets.zero,
          onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
        ),
      ),
      title: Row(
        children: [
          const Icon(Icons.eco, color: Color(0xFF9CE52E), size: 28),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GreenPlan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  AppLocalizations.of(context).message('dashboardSubtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: _buildActions(),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF064D22),
                    Color(0xFF348F35),
                    Color(0xFFB8DC70),
                  ],
                ),
              ),
            ),
            Opacity(opacity: 0.38, child: _buildAnimatedClouds()),
            _buildAnimatedSun(),
            Positioned(
              right: -20,
              bottom: 0,
              width: 350,
              height: 160,
              child: AnimatedBuilder(
                animation: _floatingController,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, (_floatingController.value - 0.5) * 5),
                  child: child,
                ),
                child: CustomPaint(painter: _GreenhousePainter()),
              ),
            ),
            AnimatedBuilder(
              animation: _particleController,
              builder: (context, child) => CustomPaint(
                painter: _ParticlePainter(progress: _particleController.value),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 62,
              child: Opacity(
                opacity: 0.32,
                child: AnimatedBuilder(
                  animation: _floatingController,
                  builder: (context, child) => CustomPaint(
                    painter: _PlantsPainter(
                      swayOffset: _floatingController.value * 6 - 3,
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF004D20).withValues(alpha: 0.94),
                      const Color(0xFF004D20).withValues(alpha: 0.40),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            _buildUserContent(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActions() {
    final l10n = AppLocalizations.of(context);
    final profileLabel = l10n.text('openProfile');
    final displayName = widget.displayName?.trim();

    return [
      if (!widget.connectivity.isOnline)
        Tooltip(
          message: l10n.text('offline'),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 3),
            child:
                Icon(Icons.cloud_off_outlined, color: Colors.white70, size: 18),
          ),
        ),
      IconButton(
        tooltip:
            AppLocalizations.of(context).message('uiNotificationsUnavailable'),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.notifications_outlined, color: Colors.white),
        onPressed: widget.onNotificationsTap,
      ),
      IconButton(
        tooltip: l10n.text('settings'),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        padding: EdgeInsets.zero,
        icon: const Icon(Icons.settings_outlined, color: Colors.white),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Tooltip(
          message: profileLabel,
          child: Semantics(
            key: const Key('home-profile-avatar'),
            container: true,
            button: true,
            label: profileLabel,
            excludeSemantics: true,
            onTap: widget.onProfileTap,
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                focusNode: _profileFocusNode,
                mouseCursor: SystemMouseCursors.click,
                focusColor: Colors.white24,
                onTap: widget.onProfileTap,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) => Transform.scale(
                    scale: 0.98 + _pulseController.value * 0.04,
                    child: child,
                  ),
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white24,
                    foregroundColor: Colors.white,
                    child: Text(
                      displayName != null && displayName.isNotEmpty
                          ? displayName.substring(0, 1).toUpperCase()
                          : '🌾',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildAnimatedSun() {
    return Positioned(
      right: 25,
      top: 55,
      child: Opacity(
        opacity: 0.42,
        child: AnimatedBuilder(
          animation: Listenable.merge([_sunController, _pulseController]),
          builder: (context, child) {
            final glowIntensity = 0.3 + (_pulseController.value * 0.3);
            return Transform.rotate(
              angle: _sunController.value * 2 * math.pi,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.amber.withAlpha((255 * glowIntensity).toInt()),
                          Colors.amber.withAlpha((80 * glowIntensity).toInt()),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  ...List.generate(8, (i) {
                    final angle = i * 45 * math.pi / 180;
                    return Transform.rotate(
                      angle: angle,
                      child: Container(
                        width: 2.5,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.amber.withAlpha(180),
                              Colors.amber.withAlpha(30),
                              Colors.transparent,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                  Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [
                          Color(0xFFFFEB3B),
                          Color(0xFFFFC107),
                          Color(0xFFFF9800),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withAlpha(150),
                          blurRadius: 15,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAnimatedClouds() {
    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        final offset = _floatingController.value * 20;

        return Stack(
          children: [
            Positioned(
              left: 20 + offset,
              top: 50,
              child: _buildCloud(70, 0.12),
            ),
            Positioned(
              left: 150 - offset * 0.5,
              top: 80,
              child: _buildCloud(50, 0.08),
            ),
            Positioned(
              right: 100 + offset * 0.7,
              top: 110,
              child: _buildCloud(40, 0.06),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCloud(double size, double opacity) {
    return Opacity(
      opacity: opacity,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size * 0.5,
            height: size * 0.35,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(size),
            ),
          ),
          Transform.translate(
            offset: Offset(-size * 0.15, -size * 0.1),
            child: Container(
              width: size * 0.7,
              height: size * 0.5,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(-size * 0.3, 0),
            child: Container(
              width: size * 0.4,
              height: size * 0.3,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserContent() {
    final name = widget.displayName?.trim();
    final displayName = name != null && name.isNotEmpty ? name : 'Farmer';

    return Positioned(
      left: 20,
      right: 14,
      bottom: 19,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: AnimatedBuilder(
              animation: _floatingController,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, (_floatingController.value - 0.5) * 3),
                child: child,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.getGreeting(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context).message(
                      'uiManageYourGreenhouseMonitorCropsAndGrowSmarterWith',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          _buildWeatherCard(),
        ],
      ),
    );
  }

  Widget _buildWeatherCard() {
    final condition = widget.weatherData?['condition']?.toString().trim();
    final iconText = widget.weatherData?['icon']?.toString();

    return Tooltip(
      message: AppLocalizations.of(context).text('weather'),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const WeatherAdvisorPage(),
            ),
          ),
          child: Container(
            constraints: const BoxConstraints(minWidth: 67, maxWidth: 90),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              border: Border.all(color: Colors.white30),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  iconText == null || iconText.isEmpty ? '☀' : iconText,
                  style: const TextStyle(fontSize: 23),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.getWeatherTemperature(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (condition != null && condition.isNotEmpty)
                  Text(
                    AppLocalizations.of(context).locale.languageCode == 'si'
                        ? AppLocalizations.of(context).catalogText(condition)
                        : condition.split(' ').first,
                    maxLines:
                        AppLocalizations.of(context).locale.languageCode == 'si'
                            ? 3
                            : 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9,
                      color: Colors.white70,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// Custom Painters
// ═══════════════════════════════════════════════════════════════════════════════

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({required this.progress});
  final double progress;
  static final List<_Particle> _particles = _generateParticles();

  static List<_Particle> _generateParticles() {
    final random = math.Random(42);
    return List.generate(
      20,
      (i) => _Particle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble() * 3 + 1.5,
        speed: random.nextDouble() * 0.15 + 0.05,
        opacity: random.nextDouble() * 0.4 + 0.2,
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final y = ((p.y + progress * p.speed * 5) % 1.2) * size.height -
          size.height * 0.1;
      final x =
          p.x * size.width + math.sin(progress * math.pi * 2 + p.y * 10) * 15;

      final paint = Paint()
        ..color = Colors.white.withAlpha(
          (255 * p.opacity * (1 - (y / size.height).clamp(0, 1) * 0.5)).toInt(),
        );

      canvas.drawCircle(Offset(x, y), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
  final double x, y, size, speed, opacity;
}

class _PlantsPainter extends CustomPainter {
  _PlantsPainter({required this.swayOffset});
  final double swayOffset;

  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = const Color(0xFF558B2F)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final leafPaint = Paint()
      ..color = const Color(0xFF7CB342).withAlpha(200)
      ..style = PaintingStyle.fill;

    // Draw several plants
    for (var i = 0; i < 7; i++) {
      final x = size.width * (0.08 + i * 0.14);
      final height = 35.0 + (i % 3) * 15;
      final sway = swayOffset * (0.5 + (i % 3) * 0.3);

      _drawPlant(canvas, x, size.height, height, sway, stemPaint, leafPaint, i);
    }
  }

  void _drawPlant(
    Canvas canvas,
    double x,
    double baseY,
    double height,
    double sway,
    Paint stemPaint,
    Paint leafPaint,
    int type,
  ) {
    // Stem
    final stemPath = Path()
      ..moveTo(x, baseY)
      ..quadraticBezierTo(
        x + sway * 0.5,
        baseY - height * 0.5,
        x + sway,
        baseY - height,
      );
    canvas.drawPath(stemPath, stemPaint);

    // Leaves
    const leafSize = 10.0;

    // Left leaf
    if (height > 25) {
      final ly = baseY - height * 0.4;
      final lx = x + sway * 0.3;
      final leftLeaf = Path()
        ..moveTo(lx, ly)
        ..quadraticBezierTo(
          lx - leafSize,
          ly - leafSize * 0.3,
          lx - leafSize * 0.7,
          ly + leafSize * 0.2,
        );
      canvas.drawPath(leftLeaf, leafPaint);
    }

    // Right leaf
    if (height > 35) {
      final ry = baseY - height * 0.65;
      final rx = x + sway * 0.65;
      final rightLeaf = Path()
        ..moveTo(rx, ry)
        ..quadraticBezierTo(
          rx + leafSize,
          ry - leafSize * 0.3,
          rx + leafSize * 0.7,
          ry + leafSize * 0.2,
        );
      canvas.drawPath(rightLeaf, leafPaint);
    }

    // Top (grain/flower based on type)
    final topX = x + sway;
    final topY = baseY - height;

    if (type % 3 == 0) {
      // Wheat grain
      final grainPaint = Paint()..color = const Color(0xFFFFD54F);
      for (var j = 0; j < 4; j++) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(topX + (j - 1.5) * 3, topY - j * 3),
            width: 3,
            height: 6,
          ),
          grainPaint,
        );
      }
    } else if (type % 3 == 1) {
      // Decorative flower head
      final flowerPaint = Paint()
        ..color = const Color(0xFFBCAAA4)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      for (var j = 0; j < 5; j++) {
        final angle = (j * 72 - 90) * math.pi / 180;
        canvas.drawLine(
          Offset(topX, topY),
          Offset(topX + math.cos(angle) * 8, topY + math.sin(angle) * 8),
          flowerPaint,
        );
      }
    } else {
      // Simple dot
      canvas.drawCircle(
        Offset(topX, topY - 3),
        4,
        Paint()..color = const Color(0xFFA5D6A7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PlantsPainter oldDelegate) =>
      oldDelegate.swayOffset != swayOffset;
}

class _GreenhousePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = const Color(0xFFA7DEF0).withValues(alpha: .65);
    final line = Paint()
      ..color = const Color(0xFF245D40)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final house = Path()
      ..moveTo(55, 145)
      ..lineTo(55, 65)
      ..lineTo(120, 15)
      ..lineTo(290, 40)
      ..lineTo(335, 80)
      ..lineTo(335, 145)
      ..close();
    canvas
      ..drawPath(house, fill)
      ..drawPath(house, line)
      ..drawPath(
        Path()
          ..moveTo(55, 65)
          ..lineTo(185, 80)
          ..lineTo(335, 80)
          ..moveTo(120, 15)
          ..lineTo(185, 80)
          ..lineTo(185, 145),
        line,
      );
    for (var i = 0; i < 6; i++) {
      final x = 65.0 + i * 47;
      canvas
        ..drawLine(Offset(x, 80), Offset(x, 145), line)
        ..drawOval(
          Rect.fromLTWH(x, 120, 33, 24),
          Paint()..color = const Color(0xFF52A526),
        );
    }
    canvas
      ..drawLine(const Offset(55, 106), const Offset(335, 106), line)
      ..drawOval(
        const Rect.fromLTWH(5, 140, 360, 35),
        Paint()..color = const Color(0xFF58A32B),
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
