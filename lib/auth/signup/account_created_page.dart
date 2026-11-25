import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

/// Shown only after the existing email or phone verification flow completes.
class AccountCreatedPage extends StatelessWidget {
  const AccountCreatedPage({super.key, this.onContinue});

  final VoidCallback? onContinue;

  void _continue(BuildContext context) {
    if (onContinue != null) {
      onContinue!();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF5),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              top: MediaQuery.of(context).size.height * .54,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/auth/onboarding_greenhouse.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AuthBackButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                      const Spacer(),
                      _SuccessMark(),
                      const SizedBox(height: 28),
                      Text(
                        l10n.text('accountCreatedSuccessfully'),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF111A14),
                          fontSize: 29,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.text('accountCreatedDescription'),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF43574B),
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const Spacer(flex: 2),
                      AuthGradientButton(
                        label: l10n.text('continue'),
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => _continue(context),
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
}

class _SuccessMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 170,
            height: 170,
            decoration: const BoxDecoration(
              color: Color(0x3320C945),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 126,
            height: 126,
            decoration: const BoxDecoration(
              color: Color(0x5534D657),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: Color(0xFF008A18),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Color(0x44008A18), blurRadius: 16)],
            ),
            child:
                const Icon(Icons.check_rounded, size: 56, color: Colors.white),
          ),
          const Positioned(
            left: 0,
            top: 26,
            child: _Confetti(color: Color(0xFF2B8DFF)),
          ),
          const Positioned(
            right: 4,
            top: 18,
            child: _Confetti(color: Color(0xFFFFC400)),
          ),
          const Positioned(
            right: 4,
            bottom: 25,
            child: _Confetti(color: Color(0xFFAF4CFF)),
          ),
          const Positioned(
            left: 18,
            bottom: 18,
            child: _Confetti(color: Color(0xFF00A52B)),
          ),
        ],
      );
}

class _Confetti extends StatelessWidget {
  const _Confetti({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: .55,
        child: Container(
          height: 8,
          width: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      );
}
