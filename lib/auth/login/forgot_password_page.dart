import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    required this.sendResetEmail,
    this.initialEmail,
    super.key,
  });

  final Future<void> Function(String email) sendResetEmail;
  final String? initialEmail;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  var _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.initialEmail?.trim() ?? '');
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final email = value?.trim() ?? '';
    final l10n = AppLocalizations.of(context);
    if (email.isEmpty) return l10n.text('emailRequired');
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return l10n.text('enterValidEmail');
    }
    return null;
  }

  Future<void> _send() async {
    if (_sending || !_formKey.currentState!.validate()) return;

    final email = _email.text.trim();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.sendResetEmail(email);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => CheckYourEmailPage(
            email: email,
            resendResetEmail: () => widget.sendResetEmail(email),
          ),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _resetError(error.code));
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              AppLocalizations.of(context).text('unableToSendResetEmail'),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _resetError(String code) {
    final l10n = AppLocalizations.of(context);
    switch (code) {
      case 'too-many-requests':
        return l10n.text('tooManyAttempts');
      case 'network-request-failed':
        return l10n.text('resetNetworkError');
      case 'invalid-email':
        return l10n.text('enterValidEmail');
      default:
        return l10n.text('unableToSendResetEmail');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return GreenPlanAuthScaffold(
      showBottomArtwork: true,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AuthBackButton(
                key: const Key('forgot-password-back'),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(height: 10),
            const Center(child: GreenPlanBrandRow()),
            const SizedBox(height: 28),
            Text(
              l10n.text('forgotPasswordHeading'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 28,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF111A14),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.text('forgotPasswordDescription'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: const Color(0xFF35473B),
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: _email,
              validator: _validate,
              enabled: !_sending,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.send,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              decoration: InputDecoration(
                hintText: l10n.text('emailAddress'),
                hintStyle: GoogleFonts.poppins(
                  color: const Color(0xFF66776B),
                  fontSize: 15,
                ),
                prefixIcon: const Icon(
                  Icons.email_outlined,
                  color: Color(0xFF171D19),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Color(0xFFE7EFE9)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide:
                      const BorderSide(color: Color(0xFF22A93A), width: 1.5),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              ),
              onFieldSubmitted: (_) => _send(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: colorScheme.error),
                semanticsLabel: _error,
              ),
            ],
            const SizedBox(height: 30),
            SizedBox(
              height: 56,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF13D900), Color(0xFF006D17)],
                  ),
                ),
                child: ElevatedButton(
                  onPressed: _sending ? null : _send,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: _sending
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(l10n.text('sending')),
                          ],
                        )
                      : Text(
                          l10n.text('sendResetLink'),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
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

class CheckYourEmailPage extends StatefulWidget {
  const CheckYourEmailPage({
    required this.email,
    required this.resendResetEmail,
    super.key,
  });

  final String email;
  final Future<void> Function() resendResetEmail;

  @override
  State<CheckYourEmailPage> createState() => _CheckYourEmailPageState();
}

class _CheckYourEmailPageState extends State<CheckYourEmailPage> {
  static const _resendCooldown = Duration(seconds: 30);
  Timer? _timer;
  var _cooldownSeconds = 0;
  var _sending = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _cooldownSeconds = _resendCooldown.inSeconds;
    _scheduleCooldown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _resend() async {
    if (_sending || _cooldownSeconds > 0) return;
    setState(() {
      _sending = true;
      _error = null;
      _notice = null;
    });
    try {
      await widget.resendResetEmail();
      if (!mounted) return;
      setState(
        () =>
            _notice = AppLocalizations.of(context).text('resetEmailRequested'),
      );
      _startCooldown();
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _resetError(error.code));
    } on Exception {
      if (mounted) {
        setState(
          () => _error =
              AppLocalizations.of(context).text('unableToSendResetEmail'),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldownSeconds = _resendCooldown.inSeconds);
    _scheduleCooldown();
  }

  void _scheduleCooldown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  String _resetError(String code) {
    final l10n = AppLocalizations.of(context);
    switch (code) {
      case 'too-many-requests':
        return l10n.text('tooManyAttempts');
      case 'network-request-failed':
        return l10n.text('resetNetworkError');
      default:
        return l10n.text('unableToSendResetEmail');
    }
  }

  String _maskedEmail(String email) {
    final separator = email.lastIndexOf('@');
    if (separator <= 0) return email;
    final localPart = email.substring(0, separator);
    final visibleCharacters = localPart.length > 2 ? 2 : 1;
    return '${localPart.substring(0, visibleCharacters)}•••${email.substring(separator)}';
  }

  void _backToLogin() {
    // This page replaces ForgotPasswordPage above LoginPage. Popping once
    // returns to that existing LoginPage while preserving AuthSessionGate
    // underneath it. Popping to the first route would restart signed-out
    // Splash routing instead of returning to Login.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GreenPlanAuthScaffold(
      showBottomArtwork: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: AuthBackButton(onPressed: _backToLogin),
          ),
          const SizedBox(height: 26),
          const Center(child: _ResetEmailIllustration()),
          const SizedBox(height: 28),
          Text(
            l10n.text('resetLinkSent'),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF111A14),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.text('resetEmailPrivacyMessage'),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF35473B),
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _maskedEmail(widget.email),
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFF35473B),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          if (_error != null || _notice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _error ?? _notice!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _error == null
                      ? const Color(0xFF166534)
                      : Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          AuthGradientButton(
            label: l10n.text('backToLogin'),
            onPressed: _backToLogin,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _sending || _cooldownSeconds > 0 ? null : _resend,
            child: _sending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 10),
                      Text(l10n.text('sending')),
                    ],
                  )
                : Text(
                    _cooldownSeconds > 0
                        ? l10n.text('resendAvailableIn').replaceAll(
                              '{seconds}',
                              '$_cooldownSeconds',
                            )
                        : l10n.text('resendResetLink'),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ResetEmailIllustration extends StatelessWidget {
  const _ResetEmailIllustration();

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 160,
        height: 160,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 142,
              height: 142,
              decoration: BoxDecoration(
                color: const Color(0xFFBDF4B6),
                borderRadius: BorderRadius.circular(38),
              ),
            ),
            const Icon(
              Icons.mail_rounded,
              color: Colors.white,
              size: 86,
              shadows: [Shadow(color: Color(0x22003D19), blurRadius: 12)],
            ),
            Positioned(
              right: 3,
              top: 2,
              child: Container(
                width: 58,
                height: 58,
                decoration: const BoxDecoration(
                  color: Color(0xFF008A18),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0x33008A18), blurRadius: 12),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 36,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
}
