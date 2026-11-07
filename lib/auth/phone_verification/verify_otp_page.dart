import 'dart:async';
import 'package:flutter/material.dart';
import 'package:smart_gebere/auth/phone_verification/phone_verification.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_primary_button.dart';
import 'package:smart_gebere/l10n/localized_text.dart';

class VerifyOtpPage extends StatefulWidget {
  const VerifyOtpPage({
    required this.phoneNumber,
    super.key,
    this.gateway,
    this.onVerified,
  });
  final String phoneNumber;
  final PhoneVerificationGateway? gateway;
  final VoidCallback? onVerified;
  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  late final PhoneVerificationGateway _gateway =
      widget.gateway ?? FirebasePhoneVerificationGateway();
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focus = List.generate(6, (_) => FocusNode());
  Timer? _cooldown;
  int _remaining = 0;
  bool _sent = false, _verifying = false;
  bool _completed = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _cooldown?.cancel();
    _gateway.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();
  String get _masked {
    final value = widget.phoneNumber.trim();
    if (value.length < 7) {
      return AppLocalizations.of(context).phoneNumber;
    }
    return '${value.substring(0, 3)}••••${value.substring(value.length - 3)}';
  }

  Future<void> _start() async {
    setState(() {
      _error = null;
      _sent = false;
    });
    try {
      await _gateway.start(
        // Signup/Profile now pass an already validated E.164 value. Keep
        // legacy Sri Lankan local input support for the existing profile UI.
        phoneNumber: widget.phoneNumber.trim().startsWith('+')
            ? widget.phoneNumber.trim()
            : normalizeSriLankanPhone(widget.phoneNumber),
        onCodeSent: () {
          if (mounted) {
            setState(() {
              _sent = true;
              _beginCooldown();
            });
          }
        },
        onFailure: (error) {
          if (mounted) setState(() => _error = _localizedError(error));
        },
        onVerified: _complete,
      );
    } on PhoneVerificationException catch (e) {
      if (mounted) setState(() => _error = _localizedError(e));
    }
  }

  void _beginCooldown() {
    _cooldown?.cancel();
    _remaining = 30;
    _cooldown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _remaining <= 1) {
        timer.cancel();
        if (mounted) setState(() => _remaining = 0);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  Future<void> _verify() async {
    if (_code.length != 6 || _verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await _gateway.verifyCode(_code);
      _complete();
    } on PhoneVerificationException catch (e) {
      if (mounted) setState(() => _error = _localizedError(e));
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  void _complete() {
    if (!mounted || _completed) return;
    _completed = true;
    widget.onVerified?.call();
    Navigator.of(context).pop(true);
  }

  String _localizedError(PhoneVerificationException error) {
    final key = switch (error.failure) {
      PhoneVerificationFailure.invalidPhone => 'validSriLankanMobile',
      PhoneVerificationFailure.invalidCode => 'otpInvalidCode',
      PhoneVerificationFailure.expired => 'otpExpired',
      PhoneVerificationFailure.rateLimited => 'otpRateLimited',
      PhoneVerificationFailure.network => 'otpNetworkFailure',
      PhoneVerificationFailure.alreadyInUse => 'otpAlreadyInUse',
      PhoneVerificationFailure.alreadyLinked => 'otpAlreadyLinked',
      PhoneVerificationFailure.unavailable => 'otpUnavailable',
      PhoneVerificationFailure.cancelled => 'otpCancelled',
      PhoneVerificationFailure.unknown => 'otpGenericFailure',
    };
    return AppLocalizations.of(context).text(key);
  }

  @override
  Widget build(BuildContext context) => GreenPlanAuthScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: AppLocalizations.of(context).text('back'),
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            const SizedBox(height: 16),
            const Icon(Icons.sms_outlined, size: 48, color: Color(0xFF1F5D3B)),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).text('verifyYourPhone'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF163625),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context).text('verificationCodeSent'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _masked,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 28),
            Semantics(
              label: AppLocalizations.of(context).text('sixDigitCode'),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  6,
                  (i) => SizedBox(
                    width: 42,
                    child: TextField(
                      controller: _controllers[i],
                      focusNode: _focus[i],
                      maxLength: 1,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(counterText: ''),
                      onChanged: (value) {
                        if (value.length == 1 && i < 5) {
                          _focus[i + 1].requestFocus();
                        }
                        if (value.isEmpty && i > 0) {
                          _focus[i - 1].requestFocus();
                        }
                        setState(() {});
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_error != null)
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            GreenPlanPrimaryButton(
              label: _verifying
                  ? AppLocalizations.of(context).text('verifying')
                  : AppLocalizations.of(context).text('verify'),
              onPressed:
                  _sent && _code.length == 6 && !_verifying ? _verify : null,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _remaining == 0 && !_verifying ? _start : null,
              child: Text(
                _remaining == 0
                    ? AppLocalizations.of(context).text('resendCode')
                    : AppLocalizations.of(context)
                        .text('resendCodeIn')
                        .replaceFirst('{seconds}', '$_remaining'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context).text('otpSecurityNotice'),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}
