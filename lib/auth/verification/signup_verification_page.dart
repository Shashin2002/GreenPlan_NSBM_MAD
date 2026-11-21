import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/auth/phone_verification/verify_otp_page.dart';
import 'package:smart_gebere/auth/signup/account_created_page.dart';
import 'package:smart_gebere/auth/signup/registration_readiness.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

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
    if (parts.length != 2 || parts.first.isEmpty) {
      return AppLocalizations.of(context).message('deepYouremailaddress13b99c');
    }
    return '${parts.first.substring(0, 1)}***@${parts.last}';
  }

  String get _maskedPhone {
    final value = widget.phoneNumber;
    if (value.length < 7) {
      return AppLocalizations.of(context).message('deepYourmobilenumber70ac1b');
    }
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
        setState(
          () => _message =
              'Verification email could not be sent. Check your connection and try again.',
        );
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
        if (mounted) {
          setState(
            () => _message =
                'Email verification is not complete yet. Open the Firebase link, then try again.',
          );
        }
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
    if ((result ?? false) && mounted) await _finish();
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    // The Firebase provider is the authority. Reaching this point means an
    // existing email or OTP verification callback has completed.
    registrationReadiness.complete();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const AccountCreatedPage()),
        (route) => route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) => GreenPlanAuthScaffold(
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F2E8),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFC5DEC9)),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        size: 38,
                        color: Color(0xFF1F5D3B),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    AppLocalizations.of(context)
                        .message('uiSTEPOFACCOUNTVERIFICATION'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF527762),
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppLocalizations.of(context).message('uiVerifyYourAccount'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF17452D),
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    AppLocalizations.of(context)
                        .message('uiChooseHowYouDLikeToVerifyYourIdentity'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF66776B),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _VerificationCard(
                    key: const Key('email-verification-card'),
                    semanticLabel: AppLocalizations.of(context).message(
                      'deepVerifywithemailatvalue94622d',
                      {'value0': _maskedEmail},
                    ),
                    icon: Icons.email_outlined,
                    title: AppLocalizations.of(context)
                        .message('uiVerifyWithEmail'),
                    description: AppLocalizations.of(context)
                        .message('uiWeLlSendASecureVerificationLinkToYour'),
                    destination: _maskedEmail,
                    enabled: !_loading,
                    onTap: _sendEmail,
                  ),
                  if (_emailSent) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F8F3),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          Text(
                            AppLocalizations.of(context).message(
                              'uiOpenTheVerificationLinkInYourEmailThenReturn',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: _loading ? null : _confirmEmail,
                            child: Text(
                              AppLocalizations.of(context)
                                  .message('uiIVerifiedMyEmail'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _VerificationCard(
                    key: const Key('sms-verification-card'),
                    semanticLabel: AppLocalizations.of(context).message(
                      'deepVerifywithsmsatvalue2eb8a4',
                      {'value0': _maskedPhone},
                    ),
                    icon: Icons.sms_outlined,
                    title:
                        AppLocalizations.of(context).message('uiVerifyWithSMS'),
                    description: AppLocalizations.of(context).message(
                      'uiReceiveAVerificationCodeOnYourRegisteredMobileNumber',
                    ),
                    destination: _maskedPhone,
                    enabled: !_loading,
                    onTap: _openPhoneVerification,
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context).catalogText(_message!),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: Color(0xFF718278),
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          AppLocalizations.of(context).message(
                            'uiYourAccountMustBeVerifiedBeforeYouCanSign',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF718278),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      );
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({
    required this.semanticLabel,
    required this.icon,
    required this.title,
    required this.description,
    required this.destination,
    required this.enabled,
    required this.onTap,
    super.key,
  });
  final String semanticLabel, title, description, destination;
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: enabled,
        label: semanticLabel,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFD5E6D9)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F3EA),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: const Color(0xFF1F5D3B)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF17452D),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF66776B),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          destination,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F5D3B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: Color(0xFF527762)),
                ],
              ),
            ),
          ),
        ),
      );
}
