// GreenPlan's canonical login screen.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/auth/login/forgot_password_page.dart';
import 'package:smart_gebere/auth/signup/sign_up.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_primary_button.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/splash/language_selection_page.dart';

abstract interface class LoginAuthGateway {
  Future<void> signIn({required String email, required String password});
  Future<void> sendPasswordResetEmail(String email);
}

class FirebaseLoginAuthGateway implements LoginAuthGateway {
  FirebaseLoginAuthGateway({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);
}

abstract interface class LoginEmailStore {
  Future<String?> read();
  Future<void> write(String email);
}

class OfflineLoginEmailStore implements LoginEmailStore {
  @override
  Future<String?> read() async =>
      OfflineStorage.getUserPref<String>('remembered_email');

  @override
  Future<void> write(String email) =>
      OfflineStorage.setUserPref('remembered_email', email);
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.authGateway,
    this.emailStore,
  });

  final LoginAuthGateway? authGateway;
  final LoginEmailStore? emailStore;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _obscurePassword = true;
  var _rememberEmail = false;
  var _isLoading = false;
  String? _errorMessage;

  LoginAuthGateway? _authGateway;
  late final LoginEmailStore _emailStore;

  @override
  void initState() {
    super.initState();
    _authGateway = widget.authGateway;
    _emailStore = widget.emailStore ?? OfflineLoginEmailStore();
    _restoreEmail();
  }

  Future<void> _restoreEmail() async {
    final email = await _emailStore.read();
    if (!mounted || email == null || email.isEmpty) return;
    setState(() {
      _emailController.text = email;
      _rememberEmail = true;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return AppLocalizations.of(context).text('emailRequired');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return AppLocalizations.of(context).text('enterValidEmail');
    }
    return null;
  }

  String? _validatePassword(String? value) => (value == null || value.isEmpty)
      ? AppLocalizations.of(context).text('passwordRequired')
      : null;

  Future<void> _signIn() async {
    if (_isLoading || !_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await (_authGateway ??= FirebaseLoginAuthGateway()).signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      await _emailStore
          .write(_rememberEmail ? _emailController.text.trim() : '');
      if (mounted) {
        // AuthSessionGate owns the authenticated destination. The Login page
        // is pushed above that root, so leaving it on the stack could keep the
        // form visible after the auth stream has already selected Home.
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _showError(_firebaseError(error.code));
    } on Object {
      if (!mounted) return;
      _showError(AppLocalizations.of(context).text('unableToLogInConnection'));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    if (mounted) setState(() => _errorMessage = message);
  }

  String _firebaseError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return AppLocalizations.of(context).text('incorrectEmailOrPassword');
      case 'invalid-email':
        return AppLocalizations.of(context).text('enterValidEmail');
      case 'too-many-requests':
        return AppLocalizations.of(context).text('tooManyAttempts');
      default:
        return AppLocalizations.of(context).text('unableToLogIn');
    }
  }

  // Return to the separate language-selection screen. The auth gate
  // remains underneath, so successful login still opens Home.
  void _backToLanguageSelection() {
    if (!mounted || _isLoading) return;

    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => const LanguageSelectionPage(),
      ),
    );
  }

  void _openPasswordRecovery() {
    final authGateway = _authGateway ??= FirebaseLoginAuthGateway();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordPage(
          initialEmail: _emailController.text,
          sendResetEmail: authGateway.sendPasswordResetEmail,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_isLoading) {
      return AuthLoadingScreen(
        heading: l10n.text('loggingIn'),
        description: l10n.text('loginDescription'),
      );
    }
    return GreenPlanAuthScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: AppLocalizations.of(context).text('back'),
                onPressed: _backToLanguageSelection,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            const Center(child: GreenPlanBrandRow()),
            const SizedBox(height: 26),
            Text(
              l10n.text('welcomeBack'),
              textAlign: TextAlign.center,
              style: _headingStyle,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.text('loginDescription'),
              textAlign: TextAlign.center,
              style: _mutedStyle,
            ),
            const SizedBox(height: 18),
            const _LoginLanguageSelector(),
            const SizedBox(height: 26),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: _validateEmail,
              decoration: _inputDecoration(
                hint: l10n.text('emailAddress'),
                icon: Icons.email_outlined,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.password],
              validator: _validatePassword,
              onFieldSubmitted: (_) => _signIn(),
              decoration: _inputDecoration(
                hint: l10n.text('password'),
                icon: Icons.lock_outline,
                suffix: IconButton(
                  tooltip: l10n
                      .text(_obscurePassword ? 'showPassword' : 'hidePassword'),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: _rememberEmail,
                      onChanged: _isLoading
                          ? null
                          : (value) =>
                              setState(() => _rememberEmail = value ?? false),
                      activeColor: const Color(0xFF00941F),
                    ),
                    Text(l10n.text('rememberMe')),
                  ],
                ),
                TextButton(
                  onPressed: _isLoading ? null : _openPasswordRecovery,
                  child: Text(l10n.text('forgotPassword')),
                ),
              ],
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 20),
            GreenPlanPrimaryButton(
              label: l10n.text(_isLoading ? 'loggingIn' : 'logIn'),
              onPressed: _isLoading ? null : _signIn,
            ),
            if (_isLoading) ...[
              const SizedBox(height: 12),
              const Center(child: CircularProgressIndicator()),
            ],
            const SizedBox(height: 28),
            const Divider(),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.text('newToGreenPlan'),
                  style: _mutedStyle,
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const SignupPage()),
                  ),
                  child: Text(
                    l10n.text('createAnAccount'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  TextStyle get _headingStyle => GoogleFonts.poppins(
        color: const Color(0xFF163625),
        fontSize: 28,
        fontWeight: FontWeight.w700,
      );

  TextStyle get _mutedStyle =>
      GoogleFonts.poppins(color: const Color(0xFF607568), fontSize: 14);

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) =>
      InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          color: const Color(0xFF66776B),
          fontSize: 15,
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF171D19)),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE7EFE9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF22A93A), width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      );
}

class _LoginLanguageSelector extends StatelessWidget {
  const _LoginLanguageSelector();

  @override
  Widget build(BuildContext context) {
    AppSettings? settings;
    try {
      settings = context.watch<AppSettings?>();
    } catch (_) {
      settings = null;
    }
    if (settings == null) {
      return const SizedBox.shrink();
    }
    final selected = settings.locale.languageCode;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: [
        _chip(
          context,
          code: 'en',
          label: AppLocalizations.of(context).message('uiEN'),
          selected: selected == 'en',
        ),
        _chip(context, code: 'si', label: 'සිං', selected: selected == 'si'),
        _chip(context, code: 'ta', label: 'தமிழ்', selected: selected == 'ta'),
      ],
    );
  }

  Widget _chip(
    BuildContext context, {
    required String code,
    required String label,
    required bool selected,
  }) =>
      ChoiceChip(
        key: Key('login-language-$code'),
        label: Text(label),
        selected: selected,
        onSelected: (_) => context.read<AppSettings>().setLocale(
              code == 'si' ? const Locale('si', 'LK') : Locale(code),
            ),
      );
}
