import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_logo.dart';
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
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F2),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: l10n.text('backToLogin'),
          color: const Color(0xFF14532D),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              color: Colors.white,
              surfaceTintColor: Colors.white,
              elevation: 4,
              shadowColor: const Color(0xFF14532D).withValues(alpha: .12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const GreenPlanLogo(size: 40),
                          const SizedBox(width: 10),
                          Text(
                            'GreenPlan',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF14532D),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Semantics(
                        label: l10n.text('passwordRecoveryIcon'),
                        child: Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFDDF3E1),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.lock_reset_rounded,
                            color: Color(0xFF166534),
                            size: 30,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.text('forgotPasswordHeading'),
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF14532D),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.text('forgotPasswordDescription'),
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF526359),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _email,
                        validator: _validate,
                        enabled: !_sending,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.send,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        decoration: InputDecoration(
                          labelText: l10n.text('emailAddress'),
                          hintText: 'name@example.com',
                          prefixIcon: const Icon(Icons.email_outlined),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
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
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _sending ? null : _send,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF166534),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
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
                            : Text(l10n.text('sendResetLink')),
                      ),
                      TextButton(
                        onPressed: _sending
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        child: Text(l10n.text('backToLogin')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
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
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F2),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              color: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const GreenPlanLogo(size: 40),
                        const SizedBox(width: 10),
                        Text(
                          'GreenPlan',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF14532D),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Icon(
                      Icons.mark_email_read_outlined,
                      color: Color(0xFF166534),
                      size: 54,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.text('checkYourEmail'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF14532D),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.text('resetEmailPrivacyMessage'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _maskedEmail(widget.email),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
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
                    OutlinedButton(
                      onPressed:
                          _sending || _cooldownSeconds > 0 ? null : _resend,
                      child: _sending
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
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
                    TextButton(
                      onPressed: _backToLogin,
                      child: Text(l10n.text('backToLogin')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
