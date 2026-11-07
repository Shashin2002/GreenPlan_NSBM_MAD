import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';

/// Lets a first-time grower explicitly choose the interface language.
class LanguageSelectionPage extends StatelessWidget {
  const LanguageSelectionPage({super.key, this.onContinue});

  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context);
    final selected = settings.locale.languageCode;
    return GreenPlanAuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          const GreenPlanBrandHeader(),
          const SizedBox(height: 36),
          Text(
            l10n.language,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF111A14),
              fontSize: 29,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.languageDescription,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF43574B),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 30),
          _LanguageOption(
            label: l10n.languageEnglish,
            code: 'en',
            selected: selected == 'en',
            onTap: () => _select(context, 'en'),
          ),
          const SizedBox(height: 12),
          _LanguageOption(
            label: l10n.languageSinhala,
            code: 'si',
            selected: selected == 'si',
            onTap: () => _select(context, 'si'),
          ),
          const SizedBox(height: 12),
          _LanguageOption(
            label: l10n.languageTamil,
            code: 'ta',
            selected: selected == 'ta',
            onTap: () => _select(context, 'ta'),
          ),
          const SizedBox(height: 34),
          AuthGradientButton(
            label: l10n.text('continue'),
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              if (onContinue != null) {
                onContinue!();
                return;
              }
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const LoginPage()),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _select(BuildContext context, String code) =>
      context.read<AppSettings>().setLocale(
            code == 'si' ? const Locale('si', 'LK') : Locale(code),
          );
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: '$label language',
        child: Material(
          color: selected ? const Color(0xFFE5F9E8) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF00A52B)
                      : const Color(0xFFDCECE1),
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.language_rounded, color: Color(0xFF005C22)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF111A14),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected
                        ? const Color(0xFF00A52B)
                        : const Color(0xFF8CA396),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
