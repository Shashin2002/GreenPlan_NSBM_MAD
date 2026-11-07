import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
        Container(
          width: compact ? 48 : 68,
          height: compact ? 48 : 68,
          decoration: BoxDecoration(
            color: const Color(0xFF00C814),
            borderRadius: BorderRadius.circular(compact ? 15 : 22),
            boxShadow: const [
              BoxShadow(color: Color(0x5500C814), blurRadius: 18),
            ],
          ),
          child: Icon(
            Icons.eco_rounded,
            color: const Color(0xFF003D19),
            size: compact ? 29 : 42,
          ),
        ),
        const SizedBox(height: 9),
        RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              color: foreground,
              fontSize: compact ? 20 : 27,
              fontWeight: FontWeight.w800,
            ),
            children: const [
              TextSpan(text: 'Green'),
              TextSpan(
                text: 'Plan',
                style: TextStyle(color: Color(0xFF9AFB00)),
              ),
            ],
          ),
        ),
      ],
    );
  }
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
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF003D19), Color(0xFF006D17), Color(0xFF0B8D35)],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GreenPlanBrandHeader(dark: true),
                const SizedBox(height: 28),
                const SizedBox(
                  height: 64,
                  width: 64,
                  child: CircularProgressIndicator(
                    color: Color(0xFF9AFB00),
                    strokeWidth: 5,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  heading,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: GoogleFonts.poppins(color: const Color(0xFFD8F5DE)),
                ),
              ],
            ),
          ),
        ),
      );
}
