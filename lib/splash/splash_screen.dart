// GreenPlan startup routing and optional welcome experience.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/auth/signup/sign_up.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_benefit_card.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_logo.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_primary_button.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/onboarding/onboarding_page.dart';
import 'package:smart_gebere/settings/app_settings.dart';

/// A short, functional startup screen. Firebase and locale setup are completed
/// before this widget is built; this screen starts the onboarding route.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.firstTimeBuilder,
    this.readOnboardingComplete,
    this.returningUserBuilder,
    this.onGetStarted,
    this.onLogIn,
    this.showWelcome = false,
  });

  final WidgetBuilder? firstTimeBuilder;
  final Future<bool> Function()? readOnboardingComplete;
  final WidgetBuilder? returningUserBuilder;

  /// Optional welcome-screen callbacks, retained for existing call sites.
  /// Providing either callback displays the welcome screen instead of routing.
  final VoidCallback? onGetStarted;
  final VoidCallback? onLogIn;

  /// Set to true to explicitly render the illustrated welcome screen.
  /// The default remains the safe onboarding/auth startup route.
  final bool showWelcome;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Object? _error;
  var _started = false;

  bool get _showsWelcome =>
      widget.showWelcome ||
      widget.onGetStarted != null ||
      widget.onLogIn != null;

  @override
  void initState() {
    super.initState();
    if (!_showsWelcome) _openNextScreen();
  }

  Future<void> _openNextScreen() async {
    if (_started) return;
    _started = true;

    try {
      await Future<void>.delayed(const Duration(milliseconds: 900));

      // Test callers may provide a persisted-onboarding reader and a custom
      // returning-user route. With no overrides, keep the existing production
      // Splash -> Onboarding -> Language Selection flow unchanged.
      final isReturningUser =
          await widget.readOnboardingComplete?.call() ?? false;
      if (!mounted) return;

      final WidgetBuilder nextPageBuilder;
      if (isReturningUser && widget.returningUserBuilder != null) {
        nextPageBuilder = widget.returningUserBuilder!;
      } else {
        nextPageBuilder =
            widget.firstTimeBuilder ?? (_) => const OnboardingPage();
      }

      // Keep Splash below the following route for browser/mobile Back.
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: nextPageBuilder),
      );
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showsWelcome) {
      return GreenPlanWelcomePage(
        onGetStarted: widget.onGetStarted,
        onLogIn: widget.onLogIn,
      );
    }
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/auth/onboarding_harvest.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFF003D19)),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99001D0A),
                  Color(0xCC003D19),
                  Color(0xF200210A),
                ],
              ),
            ),
          ),
          SafeArea(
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
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const GreenPlanBrandHeader(dark: true),
                          const SizedBox(height: 10),
                          Text(
                            AppLocalizations.of(context)
                                .message('dashboardSubtitle'),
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
        ],
      ),
    );
  }
}

/// Public welcome page that can be composed into a distinct onboarding route.
class GreenPlanWelcomePage extends StatelessWidget {
  const GreenPlanWelcomePage({
    super.key,
    this.onGetStarted,
    this.onLogIn,
  });

  final VoidCallback? onGetStarted;
  final VoidCallback? onLogIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedLanguage = context.watch<AppSettings>().locale.languageCode;
    return GreenPlanAuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: GreenPlanLogo(size: 68)),
          const SizedBox(height: 16),
          Text(
            'GreenPlan',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF1F5D3B),
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.text('yourGreenhouseCompanion'),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF607568),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.text('planGrowHarvest'),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF163625),
              fontSize: 24,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.text('greenPlanDescription'),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF607568),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          GreenPlanBenefitCard(
            icon: Icons.grid_view_rounded,
            title: l10n.text('bomLayout'),
            subtitle: l10n.text('materialsGreenhousePlanning'),
          ),
          const SizedBox(height: 12),
          GreenPlanBenefitCard(
            icon: Icons.document_scanner_outlined,
            title: l10n.text('diseaseScan'),
            subtitle: l10n.text('leafPhotoGuidance'),
          ),
          const SizedBox(height: 12),
          GreenPlanBenefitCard(
            icon: Icons.language_rounded,
            title: l10n.language,
            subtitle: l10n.text('localGrowerSupport'),
          ),
          const SizedBox(height: 28),
          Semantics(
            label:
                '${l10n.language}: ${l10n.languageEnglish}, ${l10n.languageSinhala}, ${l10n.languageTamil}',
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _LanguagePill(
                  label: l10n.languageEnglish,
                  selected: selectedLanguage == 'en',
                  onTap: () => _selectLanguage(context, 'en'),
                ),
                _LanguagePill(
                  label: l10n.languageSinhala,
                  selected: selectedLanguage == 'si',
                  onTap: () => _selectLanguage(context, 'si'),
                ),
                _LanguagePill(
                  label: l10n.languageTamil,
                  selected: selectedLanguage == 'ta',
                  onTap: () => _selectLanguage(context, 'ta'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          GreenPlanPrimaryButton(
            label: l10n.text('getStarted'),
            onPressed: () => _openSignup(context),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${l10n.alreadyHaveAccount} ',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF607568),
                ),
              ),
              TextButton(
                onPressed: () => _openLogin(context),
                child: Text(
                  l10n.text('logIn'),
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF1F5D3B),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectLanguage(BuildContext context, String code) {
    return context.read<AppSettings>().setLocale(
          code == 'si' ? const Locale('si', 'LK') : Locale(code),
        );
  }

  void _openSignup(BuildContext context) {
    if (onGetStarted != null) {
      onGetStarted!();
      return;
    }
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SignupPage()));
  }

  void _openLogin(BuildContext context) {
    if (onLogIn != null) {
      onLogIn!();
      return;
    }
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const LoginPage()));
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      selected: selected,
      label:
          AppLocalizations.of(context).message('uiLanguage', {'value0': label}),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1F5D3B) : const Color(0xFFE2F1E7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
                  selected ? const Color(0xFF1F5D3B) : const Color(0xFFB8D5C0),
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: selected ? Colors.white : const Color(0xFF607568),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
