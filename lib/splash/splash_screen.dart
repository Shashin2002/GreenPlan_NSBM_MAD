// GreenPlan's canonical splash screen.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/auth/signup/sign_up.dart';

import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_benefit_card.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_logo.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_primary_button.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    this.onGetStarted,
    this.onLogIn,
  });

  final VoidCallback? onGetStarted;
  final VoidCallback? onLogIn;

  @override
  Widget build(BuildContext context) {
    AppSettings? settings;
    try { settings = context.watch<AppSettings>(); } catch (_) {}
    final isTamil = (settings?.locale.languageCode ?? Localizations.localeOf(context).languageCode) == 'ta';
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
            isTamil ? 'உங்கள் பசுமைக்குடில் துணை' : 'Your greenhouse companion',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF607568),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            isTamil ? 'நம்பிக்கையுடன் திட்டமிட்டு, வளர்த்து, அறுவடை செய்யுங்கள் \u{1F331}' : 'Plan, grow and harvest with confidence \u{1F331}',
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
            isTamil ? 'இலங்கை விவசாயிகளுக்கான பசுமைக்குடில் திட்டமிடல், பயிர் பராமரிப்பு மற்றும் அறுவடை முடிவுகளில் GreenPlan உதவுகிறது.' : 'GreenPlan supports greenhouse planning, crop care and harvest decisions for Sri Lankan growers.',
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
            title: isTamil ? 'பொருட்கள் பட்டியல் மற்றும் அமைப்பு' : 'BOM & Layout',
            subtitle: isTamil ? 'பொருட்கள் பட்டியல் மற்றும் பசுமைக்குடில் திட்டமிடல்.' : 'Materials list and greenhouse planning in seconds.',
          ),
          const SizedBox(height: 12),
          GreenPlanBenefitCard(
            icon: Icons.document_scanner_outlined,
            title: isTamil ? 'நோய் கண்டறிதல்' : 'Disease Scan',
            subtitle: isTamil ? 'இலையின் புகைப்படத்தை எடுத்து வழிகாட்டுதலைப் பெறுங்கள்.' : 'Capture a leaf photo and receive guidance.',
          ),
          const SizedBox(height: 12),
          GreenPlanBenefitCard(
            icon: Icons.language_rounded,
            title: isTamil ? 'உங்கள் மொழி' : 'Your Language',
            subtitle: isTamil ? 'உள்ளூர் விவசாயிகளுக்கான விவசாய ஆதரவு.' : 'Agricultural support designed for local growers.',
          ),
          const SizedBox(height: 28),
          Semantics(
            label: 'Language selection. English and Tamil are available.',
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _LanguagePill(
                  label: 'English',
                  selected: _currentCode(context) == 'en',
                  onTap: () => _setLanguage(context, 'en'),
                ),
                _LanguagePill(
                  label: '\u{0BA4}\u{0BAE}\u{0BBF}\u{0BB4}\u{0BCD}',
                  selected: _currentCode(context) == 'ta',
                  onTap: () => _setLanguage(context, 'ta'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          GreenPlanPrimaryButton(
              label: isTamil ? 'தொடங்குங்கள்' : 'Get Started', onPressed: () => _openSignup(context)),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(isTamil ? 'ஏற்கனவே கணக்கு உள்ளதா? ' : 'Already have an account? ',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: const Color(0xFF607568))),
              TextButton(
                onPressed: () => _openLogin(context),
                child: Text(isTamil ? 'உள்நுழைக' : 'Log In',
                    style: GoogleFonts.poppins(
                        color: const Color(0xFF1F5D3B),
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Settings may be absent (e.g. in isolated widget tests); default to English.
  AppSettings? _settingsOf(BuildContext context) {
    try {
      return Provider.of<AppSettings>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  String _currentCode(BuildContext context) =>
      _settingsOf(context)?.locale.languageCode ?? 'en';

  void _setLanguage(BuildContext context, String code) {
    final settings = _settingsOf(context);
    if (settings != null) settings.setLocale(Locale(code));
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
      label: '$label language',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1F5D3B) : const Color(0xFFE2F1E7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: selected
                    ? const Color(0xFF1F5D3B)
                    : const Color(0xFFB8D5C0)),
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
