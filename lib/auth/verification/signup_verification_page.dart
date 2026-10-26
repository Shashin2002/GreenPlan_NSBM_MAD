import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/auth/phone_verification/verify_otp_page.dart';
import 'package:smart_gebere/auth/signup/registration_readiness.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';

abstract interface class SignupVerificationGateway {
  Future<void> sendEmailVerification();
  Future<bool> reloadAndCheckEmailVerified();
  Future<void> signOut();
}

class FirebaseSignupVerificationGateway implements SignupVerificationGateway {
  FirebaseSignupVerificationGateway({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  User get _user =>
      _auth.currentUser ??
      (throw StateError('The temporary signup session has ended.'));

  @override
  Future<void> sendEmailVerification() => _user.sendEmailVerification();

  @override
  Future<bool> reloadAndCheckEmailVerified() async {
    await _user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

class SignupVerificationPage extends StatefulWidget {
  const SignupVerificationPage({
    required this.email,
    required this.phoneNumber,
    super.key,
    this.gateway,
    this.phonePageBuilder,
  });

  final String email;
  final String phoneNumber;
  final SignupVerificationGateway? gateway;
  final Widget Function(VoidCallback onVerified)? phonePageBuilder;

  @override
  State<SignupVerificationPage> createState() => _SignupVerificationPageState();
}

class _SignupVerificationPageState extends State<SignupVerificationPage> {
  late final SignupVerificationGateway _gateway =
      widget.gateway ?? FirebaseSignupVerificationGateway();
  bool _loading = false;
  bool _emailSent = false;
  bool _finished = false;
  String? _message;

  String get _maskedEmail {
    final parts = widget.email.split('@');
    if (parts.length != 2 || parts.first.isEmpty) return 'your email address';
    return '${parts.first.substring(0, 1)}***@${parts.last}';
  }

  String get _maskedPhone {
    final value = widget.phoneNumber;
    if (value.length < 7) return 'your mobile number';
    return '${value.substring(0, 3)}••••${value.substring(value.length - 3)}';
  }

  Future<void> _sendEmail() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await _gateway.sendEmailVerification();
      if (mounted) setState(() => _emailSent = true);
    } on Object {
      if (mounted) {
        setState(() => _message =
            'Verification email could not be sent. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmEmail() async {
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final verified = await _gateway.reloadAndCheckEmailVerified();
      if (!verified) {
        if (mounted)
          setState(() => _message =
              'Email verification is not complete yet. Open the Firebase link, then try again.');
        return;
      }
      await _finish();
    } on Object {
      if (mounted) {
        setState(() => _message = 'Unable to confirm verification. Try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openPhoneVerification() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            widget.phonePageBuilder?.call(_finish) ??
            VerifyOtpPage(phoneNumber: widget.phoneNumber, onVerified: _finish),
      ),
    );
    if (result == true && mounted) await _finish();
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    // The Firebase provider is the authority. No Firestore flag is written.
    await _gateway.signOut();
    registrationReadiness.cancel();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        (route) => route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) => GreenPlanAuthScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),
            const Icon(Icons.verified_user_outlined,
                size: 52, color: Color(0xFF1F5D3B)),
            const SizedBox(height: 16),
            Text('Choose verification method',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('Verify your account before signing in.',
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _loading ? null : _sendEmail,
              icon: const Icon(Icons.email_outlined),
              label: Text('Email verification\n$_maskedEmail'),
            ),
            if (_emailSent) ...[
              const SizedBox(height: 12),
              const Text(
                  'Open the verification link in your email, then return here.'),
              TextButton(
                onPressed: _loading ? null : _confirmEmail,
                child: const Text('I verified my email'),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loading ? null : _openPhoneVerification,
              icon: const Icon(Icons.sms_outlined),
              label: Text('Phone SMS verification\n$_maskedPhone'),
            ),
            if (_message != null) ...[
              const SizedBox(height: 16),
              Text(_message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red)),
            ],
            if (_loading)
              const Center(
                  child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator())),
          ],
        ),
      );
}
