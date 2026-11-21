import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

/// Shared visual primitives for the mobile-first GreenPlan entry flow.
class AuthGradientButton extends StatelessWidget {
  const AuthGradientButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 54,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF13D900), Color(0xFF006D17)],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33006D17),
                blurRadius: 14,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            onPressed: onPressed,
            icon: icon == null ? const SizedBox.shrink() : Icon(icon),
            label: Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white70,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      );
}

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF005C22)),
        ),
      );
}

class GreenPlanBrandHeader extends StatelessWidget {
  const GreenPlanBrandHeader({
    super.key,
    this.dark = false,
    this.compact = false,
  });

  final bool dark;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : const Color(0xFF003D19);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.eco_rounded,
          color: const Color(0xFF51E000),
          size: compact ? 54 : 86,
          shadows: const [
            Shadow(color: Color(0x8800C814), blurRadius: 20),
          ],
        ),
        SizedBox(height: compact ? 5 : 10),
        RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              color: foreground,
              fontSize: compact ? 20 : 27,
              fontWeight: FontWeight.w800,
            ),
            children: [
              TextSpan(text: AppLocalizations.of(context).message('uiGreen')),
              TextSpan(
                text: AppLocalizations.of(context).message('uiPlan'),
                style: const TextStyle(color: Color(0xFF9AFB00)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class GreenPlanBrandRow extends StatelessWidget {
  const GreenPlanBrandRow({super.key, this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context) => Semantics(
        label: AppLocalizations.of(context).message('appName'),
        image: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.eco_rounded,
                size: 52,
                color: Color(0xFF00A52B),
              ),
              const SizedBox(width: 8),
              RichText(
                text: TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: dark ? Colors.white : const Color(0xFF008A18),
                  ),
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).message('uiGreen'),
                    ),
                    TextSpan(
                      text: AppLocalizations.of(context).message('uiPlan'),
                      style: TextStyle(
                        color: dark ? const Color(0xFF9AFB00) : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// Full-screen state used only while a real sign-in request is in flight.
class AuthLoadingScreen extends StatelessWidget {
  const AuthLoadingScreen({
    required this.heading,
    required this.description,
    super.key,
  });

  final String heading;
  final String description;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            color: Color(0xFF003D19),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Image.asset(
                  'assets/auth/onboarding_greenhouse.png',
                  fit: BoxFit.cover,
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x99002F22),
                      Color(0xBB004719),
                      Color(0xEE003D19),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 190,
                          height: 190,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const SizedBox.expand(
                                child: CircularProgressIndicator(
                                  color: Color(0xFF9AFB00),
                                  strokeWidth: 8,
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              Container(
                                width: 146,
                                height: 146,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .16),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: .28),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.eco_rounded,
                                  color: Color(0xFF9AFB00),
                                  size: 70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          heading,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: const Color(0xFFD8F5DE),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
