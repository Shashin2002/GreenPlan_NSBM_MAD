// GreenPlan's startup surface for signed-out sessions.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/onboarding/onboarding_page.dart';

/// A short, functional startup screen. Firebase and locale setup are completed
/// before this widget is built; this screen only restores the onboarding flag.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.readOnboardingComplete,
    this.firstTimeBuilder,
    this.returningUserBuilder,
  });

  final Future<bool> Function()? readOnboardingComplete;
  final WidgetBuilder? firstTimeBuilder;
  final WidgetBuilder? returningUserBuilder;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Object? _error;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _openNextScreen();
  }

  Future<void> _openNextScreen() async {
    if (_started) return;
    _started = true;
    try {
      final completed = await (widget.readOnboardingComplete?.call() ??
          Future<bool>.value(
            OfflineStorage.getUserPref<bool>('onboarding_completed') ?? false,
          ));
      if (!mounted) return;
      // AuthSessionGate is the application root and must remain in the route
      // stack. Replacing this route disposes the gate, so an auth-state update
      // after LoginPage succeeds has nothing left to render Home.
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: completed
              ? (widget.returningUserBuilder ?? (_) => const LoginPage())
              : (widget.firstTimeBuilder ?? (_) => const OnboardingPage()),
        ),
      );
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF003D19), Color(0xFF005C22), Color(0xFF087A2D)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                right: -75,
                top: -70,
                child: Container(
                  height: 240,
                  width: 240,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0x3300C814),
                  ),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GreenPlanBrandHeader(dark: true),
                    const SizedBox(height: 10),
                    Text(
                      l10n.tagline,
                      style: GoogleFonts.poppins(color: Colors.white70),
                    ),
                    const SizedBox(height: 36),
                    if (_error == null)
                      const SizedBox(
                        height: 34,
                        width: 34,
                        child: CircularProgressIndicator(
                          color: Color(0xFF9AFB00),
                          strokeWidth: 3,
                        ),
                      )
                    else
                      IconButton.filled(
                        onPressed: () {
                          setState(() {
                            _error = null;
                            _started = false;
                          });
                          _openNextScreen();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                  ],
                ),
              ),
              const Positioned(
                left: 18,
                bottom: 18,
                child: Icon(
                  Icons.water_drop_outlined,
                  color: Color(0x889AFB00),
                  size: 34,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
