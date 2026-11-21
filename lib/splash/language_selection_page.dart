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
      stretchToViewport: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Center(child: GreenPlanBrandRow()),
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
                icon: Icons.language_rounded,
                selected: selected == 'en',
                onTap: () => _select(context, 'en'),
              ),
              const SizedBox(height: 12),
              _LanguageOption(
                label: l10n.languageSinhala,
                icon: Icons.chat_bubble_outline_rounded,
                selected: selected == 'si',
                onTap: () => _select(context, 'si'),
              ),
              const SizedBox(height: 12),
              _LanguageOption(
                label: l10n.languageTamil,
                icon: Icons.chat_outlined,
                selected: selected == 'ta',
                onTap: () => _select(context, 'ta'),
              ),
            ],
          ),
          AuthGradientButton(
            label: l10n.text('continue'),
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
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: AppLocalizations.of(context)
            .message('uiLanguage', {'value0': label}),
        child: Material(
          color: selected ? const Color(0xFFF0FFF1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF00A52B)
                      : const Color(0xFFE6EFE8),
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, color: const Color(0xFF101A14), size: 28),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF111A14),
                        fontSize: 18,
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
                        : const Color(0xFFB6C5BC),
                    size: 30,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
