import 'package:country_picker/country_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/auth/signup/registration_service.dart';
import 'package:smart_gebere/auth/verification/signup_verification_page.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_ui.dart';
import 'package:smart_gebere/features/phone/country_phone.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key, this.registrationService});

  final RegistrationService? registrationService;

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  late final RegistrationService _registrationService =
      widget.registrationService ?? FirebaseRegistrationService();
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _countryFieldKey = GlobalKey<FormFieldState<Country>>();

  Country? _country;

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  bool _agreedToTerms = false;
  bool _receiveFarmingUpdates = false;
  bool _showConsentError = false;
  String? _errorMessage;

  double _passwordStrength = 0;
  String _passwordStrengthText = '';
  Color _passwordStrengthColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_checkPasswordStrength);
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _checkPasswordStrength() {
    final password = _passwordController.text;
    var strength = 0.0;

    if (password.length >= 8) strength += 0.25;
    if (password.contains(RegExp('[A-Z]'))) strength += 0.25;
    if (password.contains(RegExp('[0-9]'))) strength += 0.25;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      strength += 0.25;
    }

    setState(() {
      _passwordStrength = strength;
      if (strength <= 0.25) {
        _passwordStrengthText =
            AppLocalizations.of(context).text('passwordStrengthWeak');
        _passwordStrengthColor = Colors.red;
      } else if (strength <= 0.5) {
        _passwordStrengthText =
            AppLocalizations.of(context).text('passwordStrengthFair');
        _passwordStrengthColor = Colors.orange;
      } else if (strength <= 0.75) {
        _passwordStrengthText =
            AppLocalizations.of(context).text('passwordStrengthGood');
        _passwordStrengthColor = Colors.yellow[700] ?? Colors.yellow;
      } else {
        _passwordStrengthText =
            AppLocalizations.of(context).text('passwordStrengthStrong');
        _passwordStrengthColor = Colors.green;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GreenPlanAuthScaffold(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: l10n.text('back'),
                      onPressed: () async {
                        await Navigator.maybePop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Color(0xFF1F5D3B),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(child: GreenPlanBrandRow()),
                const SizedBox(height: 20),
                Text(
                  l10n.text('createYourAccount'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF17452D),
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).text('joinGreenPlan'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF66776B),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                _buildTextField(
                  controller: _fullNameController,
                  label: l10n.text('fullName'),
                  hint: l10n.text('fullNameHint'),
                  icon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) {
                      return l10n.text('fullNameRequired');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                FormField<Country>(
                  key: _countryFieldKey,
                  validator: (value) =>
                      value == null ? l10n.text('selectCountryForPhone') : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.text('country'),
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF35473B),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Semantics(
                        button: true,
                        label: _country == null
                            ? l10n.text('selectCountry')
                            : l10n
                                .text('countrySemantics')
                                .replaceFirst(
                                  '{country}',
                                  l10n.countryName(
                                    _country!.countryCode,
                                    _country!.name,
                                  ),
                                )
                                .replaceFirst('{code}', _country!.phoneCode),
                        child: InkWell(
                          key: const Key('country-selector'),
                          borderRadius: BorderRadius.circular(14),
                          onTap: _isLoading ? null : _showCountryPicker,
                          child: InputDecorator(
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.public_outlined),
                              errorText: field.errorText,
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              _country == null
                                  ? l10n.text('selectCountry')
                                  : '${_country!.flagEmoji} ${l10n.countryName(_country!.countryCode, _country!.name)} (+${_country!.phoneCode})',
                              style: GoogleFonts.poppins(fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _buildTextField(
                  controller: _phoneController,
                  label: AppLocalizations.of(context).phoneNumber,
                  hint: '+94 7X XXX XXXX',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  prefixText:
                      _country == null ? null : '+${_country!.phoneCode} ',
                  validator: (value) {
                    if (_country == null) {
                      return l10n.text('selectCountryFirst');
                    }
                    if (value?.trim().isEmpty ?? true) {
                      return l10n.text('phoneNumberRequired');
                    }
                    try {
                      CountryPhone.normalize(
                        country: _country!,
                        input: value!,
                      );
                    } on CountryPhoneValidationException {
                      // The shared parser keeps the selected country's dial
                      // code and the number validation in sync.
                      return l10n.text('validPhoneRequired');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _buildTextField(
                  controller: _emailController,
                  label: l10n.text('emailAddress'),
                  hint: 'farmer@example.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) {
                      return l10n.text('emailRequired');
                    }
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(email)) {
                      return l10n.text('enterValidEmail');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _buildTextField(
                  controller: _passwordController,
                  label: l10n.text('password'),
                  hint: l10n.text('passwordHint'),
                  icon: Icons.lock_outline,
                  obscureText: !_isPasswordVisible,
                  keyboardType: TextInputType.visiblePassword,
                  onToggleVisibility: () => setState(
                    () => _isPasswordVisible = !_isPasswordVisible,
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return l10n.text('passwordRequired');
                    }
                    if (value!.length < 8) {
                      return l10n.text('passwordMinimumLength');
                    }
                    return null;
                  },
                ),
                if (_passwordController.text.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _passwordStrength,
                            backgroundColor: Colors.grey[200],
                            valueColor:
                                AlwaysStoppedAnimation(_passwordStrengthColor),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _passwordStrengthText,
                        style: TextStyle(
                          color: _passwordStrengthColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _buildPasswordRequirement(
                        l10n.text('passwordRequirementLength'),
                        _passwordController.text.length >= 8,
                      ),
                      _buildPasswordRequirement(
                        l10n.text('passwordRequirementUppercase'),
                        _passwordController.text.contains(RegExp('[A-Z]')),
                      ),
                      _buildPasswordRequirement(
                        l10n.text('passwordRequirementNumber'),
                        _passwordController.text.contains(RegExp('[0-9]')),
                      ),
                      _buildPasswordRequirement(
                        l10n.text('passwordRequirementSpecial'),
                        _passwordController.text
                            .contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                _buildTextField(
                  controller: _confirmPasswordController,
                  label: l10n.text('confirmPasswordLabel'),
                  hint: l10n.text('confirmPasswordHint'),
                  icon: Icons.lock_outline,
                  obscureText: !_isConfirmPasswordVisible,
                  keyboardType: TextInputType.visiblePassword,
                  onToggleVisibility: () => setState(
                    () =>
                        _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return l10n.text('confirmPasswordRequired');
                    }
                    if (value != _passwordController.text) {
                      return l10n.text('passwordsDoNotMatch');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _agreedToTerms,
                  onChanged: _isLoading
                      ? null
                      : (value) => setState(() {
                            _agreedToTerms = value ?? false;
                            _showConsentError = false;
                          }),
                  activeColor: const Color(0xFF1F5D3B),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text.rich(
                    TextSpan(
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF53645A),
                        fontSize: 13,
                      ),
                      children: [
                        TextSpan(text: l10n.text('agreeToTermsPrefix')),
                        TextSpan(
                          text: l10n.termsOfService,
                          style: const TextStyle(
                            color: Color(0xFF1F5D3B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: l10n.text('and')),
                        TextSpan(
                          text: l10n.privacyPolicy,
                          style: const TextStyle(
                            color: Color(0xFF1F5D3B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: l10n.text('period')),
                      ],
                    ),
                  ),
                ),
                if (_showConsentError)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 8),
                    child: Text(
                      l10n.text('pleaseAgreeToTerms'),
                      style: GoogleFonts.poppins(
                        color: Colors.red.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _receiveFarmingUpdates,
                  onChanged: _isLoading
                      ? null
                      : (value) => setState(
                            () => _receiveFarmingUpdates = value ?? false,
                          ),
                  activeColor: const Color(0xFF1F5D3B),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    l10n.text('optionalFarmingUpdates'),
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF53645A),
                      fontSize: 13,
                    ),
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  _buildErrorMessage(_errorMessage!),
                ],
                const SizedBox(height: 16),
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
                      onPressed: _isLoading ? null : _handleSignup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white70,
                        shadowColor: Colors.transparent,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      child: _isLoading
                          ? Semantics(
                              label: l10n.text('creatingAccount'),
                              child: const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                            )
                          : Text(
                              l10n.signUp,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalizations.of(context)
                          .inlineText('${l10n.alreadyHaveAccount} '),
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF66776B),
                        fontSize: 13,
                      ),
                    ),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () async => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => const LoginPage(),
                                ),
                              ),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: const Color(0xFF1F5D3B),
                      ),
                      child: Text(
                        l10n.text('logIn'),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    String? prefixText,
    TextCapitalization textCapitalization = TextCapitalization.none,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: label,
          hint: hint,
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            autocorrect: false,
            enableSuggestions: !obscureText,
            style: GoogleFonts.poppins(
              color: const Color(0xFF26382D),
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: label,
              hintStyle: GoogleFonts.poppins(
                color: const Color(0xFF65756B),
                fontSize: 14,
              ),
              prefixIcon: Icon(
                icon,
                color: const Color(0xFF171D19),
                size: 21,
              ),
              prefixText: prefixText,
              suffixIcon: onToggleVisibility == null
                  ? null
                  : IconButton(
                      tooltip: obscureText
                          ? AppLocalizations.of(context).text('showPassword')
                          : AppLocalizations.of(context).text('hidePassword'),
                      onPressed: onToggleVisibility,
                      icon: Icon(
                        obscureText ? Icons.visibility : Icons.visibility_off,
                        color: const Color(0xFF171D19),
                        size: 20,
                      ),
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: Color(0xFFE2EBE4)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: Color(0xFF4E8762),
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: Colors.red.shade300),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: Colors.red.shade500, width: 1.5),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordRequirement(String text, bool met) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: met ? Colors.green.shade50 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: met ? Colors.green.shade200 : Colors.grey.shade300,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle : Icons.circle_outlined,
            size: 14,
            color: met ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: met ? Colors.green.shade700 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.poppins(
                color: Colors.red.shade700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSignup() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      await HapticFeedback.mediumImpact();
      return;
    }
    if (!_agreedToTerms) {
      setState(() => _showConsentError = true);
      await HapticFeedback.mediumImpact();
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final country = _country;
      if (country == null) return;
      final phone = CountryPhone.normalize(
        country: country,
        input: _phoneController.text,
      );
      await _registrationService.register(
        profile: RegistrationProfile(
          fullName: _fullNameController.text.trim(),
          phone: phone.e164,
          country: country.name,
          email: _emailController.text.trim(),
        ),
        password: _passwordController.text,
      );

      if (mounted) {
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => SignupVerificationPage(
              email: _emailController.text.trim(),
              phoneNumber: phone.e164,
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _errorMessage = _getErrorMessage(error.code));
    } on Object catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage =
              AppLocalizations.of(context).text('unexpectedSignupError'),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showCountryPicker() {
    showCountryPicker(
      context: context,
      showPhoneCode: true,
      searchAutofocus: true,
      countryListTheme: CountryListThemeData(
        inputDecoration: InputDecoration(
          labelText: AppLocalizations.of(context).message('countrySearch'),
          hintText: AppLocalizations.of(context).message('countrySearch'),
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: const Color(0xFF8C98A8).withValues(alpha: 0.2),
            ),
          ),
        ),
      ),
      onSelect: (country) {
        final previous = _country;
        final existingPhone = _phoneController.text.trim();
        setState(() {
          _country = country;
          // A national number has no country identity. Clearing it is safer
          // than silently interpreting the same digits under another plan.
          if (previous != null &&
              previous.countryCode != country.countryCode &&
              existingPhone.isNotEmpty &&
              !existingPhone.startsWith('+')) {
            _phoneController.clear();
            _errorMessage = AppLocalizations.of(context)
                .text('phoneNumberClearedAfterCountryChange')
                .replaceFirst(
                  '{country}',
                  AppLocalizations.of(context)
                      .countryName(country.countryCode, country.name),
                );
          }
        });
        _countryFieldKey.currentState?.didChange(country);
      },
    );
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return AppLocalizations.of(context).text('accountAlreadyExists');
      case 'invalid-email':
        return AppLocalizations.of(context).text('invalidSignupEmail');
      case 'weak-password':
        return AppLocalizations.of(context).text('weakSignupPassword');
      case 'operation-not-allowed':
        return AppLocalizations.of(context).text('accountCreationDisabled');
      default:
        return AppLocalizations.of(context).text('signupFailed');
    }
  }
}
