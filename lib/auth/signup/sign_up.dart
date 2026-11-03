import 'package:smart_gebere/features/phone/country_phone.dart';
import 'package:country_picker/country_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/auth/login/login.dart';
import 'package:smart_gebere/auth/signup/registration_service.dart';
import 'package:smart_gebere/auth/verification/signup_verification_page.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_logo.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key, this.registrationService});

  final RegistrationService? registrationService;

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  bool get _isTamil => Localizations.localeOf(context).languageCode == 'ta';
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
        _passwordStrengthText = (_isTamil ? 'பலவீனமானது' : 'Weak');
        _passwordStrengthColor = Colors.red;
      } else if (strength <= 0.5) {
        _passwordStrengthText = (_isTamil ? 'சராசரி' : 'Fair');
        _passwordStrengthColor = Colors.orange;
      } else if (strength <= 0.75) {
        _passwordStrengthText = (_isTamil ? 'நன்று' : 'Good');
        _passwordStrengthColor = Colors.yellow[700] ?? Colors.yellow;
      } else {
        _passwordStrengthText = (_isTamil ? 'வலுவானது' : 'Strong');
        _passwordStrengthColor = Colors.green;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
                      tooltip: (_isTamil ? 'பின்னால்' : 'Back'),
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
                const Center(child: GreenPlanLogo(size: 56)),
                const SizedBox(height: 20),
                Text(
                  (_isTamil
                      ? 'உங்கள் கணக்கை உருவாக்குங்கள் 🌱'
                      : 'Create your account 🌱'),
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
                  label: (_isTamil ? 'முழுப் பெயர்' : 'Full Name'),
                  hint: (_isTamil
                      ? 'உங்கள் முழுப் பெயரை உள்ளிடவும்'
                      : 'Enter your full name'),
                  icon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? true) {
                      return (_isTamil
                          ? 'முழுப் பெயர் தேவை'
                          : 'Full name is required');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                FormField<Country>(
                  key: _countryFieldKey,
                  validator: (value) => value == null
                      ? 'Select the country for your phone number'
                      : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Country',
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
                            ? 'Select country'
                            : 'Country ${_country!.name}, plus ${_country!.phoneCode}',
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
                                  ? 'Select country'
                                  : '${_country!.flagEmoji} ${_country!.name} (+${_country!.phoneCode})',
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
                    if (_country == null) return 'Select a country first';
                    final number =
                        value?.replaceAll(RegExp(r'[\s-]'), '') ?? '';
                    if (number.isEmpty)
                      return (_isTamil
                          ? 'தொலைபேசி எண் தேவை'
                          : 'Phone number is required');
                    if (!RegExp(r'^(\+94|0)?7\d{8}$').hasMatch(number)) {
                      return (_isTamil
                          ? 'சரியான இலங்கை கைபேசி எண்ணை உள்ளிடவும்'
                          : 'Enter a valid Sri Lankan mobile number');
                    }
                  },
                ),
                const SizedBox(height: 18),
                _buildTextField(
                  controller: _emailController,
                  label: (_isTamil ? 'மின்னஞ்சல் முகவரி' : 'Email Address'),
                  hint: 'farmer@example.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty)
                      return (_isTamil
                          ? 'மின்னஞ்சல் தேவை'
                          : 'Email is required');
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(email)) {
                      return (_isTamil
                          ? 'சரியான மின்னஞ்சலை உள்ளிடவும்'
                          : 'Enter a valid email');
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _buildTextField(
                  controller: _passwordController,
                  label: (_isTamil ? 'கடவுச்சொல்' : 'Password'),
                  hint: (_isTamil
                      ? 'கடவுச்சொல்லை உருவாக்கவும்'
                      : 'Create a password'),
                  icon: Icons.lock_outline,
                  obscureText: !_isPasswordVisible,
                  keyboardType: TextInputType.visiblePassword,
                  onToggleVisibility: () => setState(
                    () => _isPasswordVisible = !_isPasswordVisible,
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true)
                      return (_isTamil
                          ? 'கடவுச்சொல் தேவை'
                          : 'Password is required');
                    if (value!.length < 8) {
                      return (_isTamil
                          ? 'கடவுச்சொல்லில் குறைந்தது 8 எழுத்துகள் இருக்க வேண்டும்'
                          : 'Password must be at least 8 characters');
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
                        (_isTamil ? '8+ எழுத்துகள்' : '8+ characters'),
                        _passwordController.text.length >= 8,
                      ),
                      _buildPasswordRequirement(
                        (_isTamil ? 'பெரிய எழுத்து' : 'Uppercase'),
                        _passwordController.text.contains(RegExp('[A-Z]')),
                      ),
                      _buildPasswordRequirement(
                        (_isTamil ? 'எண்' : 'Number'),
                        _passwordController.text.contains(RegExp('[0-9]')),
                      ),
                      _buildPasswordRequirement(
                        (_isTamil ? 'சிறப்பு குறி' : 'Special'),
                        _passwordController.text
                            .contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]')),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                _buildTextField(
                  controller: _confirmPasswordController,
                  label: (_isTamil
                      ? 'கடவுச்சொல்லை உறுதிப்படுத்தவும்'
                      : 'Confirm Password'),
                  hint: (_isTamil
                      ? 'கடவுச்சொல்லை மீண்டும் உள்ளிடவும்'
                      : 'Re-enter your password'),
                  icon: Icons.lock_outline,
                  obscureText: !_isConfirmPasswordVisible,
                  keyboardType: TextInputType.visiblePassword,
                  onToggleVisibility: () => setState(
                    () =>
                        _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) {
                      return (_isTamil
                          ? 'உங்கள் கடவுச்சொல்லை உறுதிப்படுத்தவும்'
                          : 'Please confirm your password');
                    }
                    if (value != _passwordController.text) {
                      return (_isTamil
                          ? 'கடவுச்சொற்கள் பொருந்தவில்லை'
                          : 'Passwords do not match');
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
                        TextSpan(text: 'I agree to the '),
                        TextSpan(
                          text: (_isTamil
                              ? 'சேவை விதிமுறைகள்'
                              : 'Terms of Service'),
                          style: TextStyle(
                            color: Color(0xFF1F5D3B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: ' and '),
                        TextSpan(
                          text: (_isTamil
                              ? 'தனியுரிமைக் கொள்கை'
                              : 'Privacy Policy'),
                          style: TextStyle(
                            color: Color(0xFF1F5D3B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ),
                if (_showConsentError)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 8),
                    child: Text(
                      (_isTamil
                          ? 'சேவை விதிமுறைகள் மற்றும் தனியுரிமைக் கொள்கையை ஏற்கவும்.'
                          : 'Please agree to the Terms of Service and Privacy Policy.'),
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
                    (_isTamil
                        ? 'விவசாயப் புதுப்பிப்புகளை எனக்கு அனுப்பவும்'
                        : 'Send me optional farming updates'),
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
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleSignup,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F5D3B),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF9AB8A6),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            (_isTamil ? 'தொடரவும்' : 'Continue'),
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      (_isTamil
                          ? 'ஏற்கனவே கணக்கு உள்ளதா? '
                          : 'Already have an account? '),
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
                        (_isTamil ? 'உள்நுழைக' : 'Log In'),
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
        Text(
          label,
          style: GoogleFonts.poppins(
            color: const Color(0xFF35473B),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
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
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              color: const Color(0xFF9AA79E),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              icon,
              color: const Color(0xFF527762),
              size: 21,
            ),
            prefixText: prefixText,
            suffixIcon: onToggleVisibility == null
                ? null
                : IconButton(
                    tooltip: obscureText
                        ? (_isTamil
                            ? 'கடவுச்சொல்லைக் காட்டவும்'
                            : 'Show password')
                        : (_isTamil
                            ? 'கடவுச்சொல்லை மறைக்கவும்'
                            : 'Hide password'),
                    onPressed: onToggleVisibility,
                    icon: Icon(
                      obscureText ? Icons.visibility : Icons.visibility_off,
                      color: const Color(0xFF718278),
                      size: 20,
                    ),
                  ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2EBE4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFF4E8762),
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.red.shade300),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.red.shade500, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          validator: validator,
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
          () => _errorMessage = (_isTamil
              ? 'எதிர்பாராத பிழை ஏற்பட்டது. மீண்டும் முயற்சிக்கவும்.'
              : 'An unexpected error occurred. Please try again.'),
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
            _errorMessage =
                'Phone number cleared after changing country. Enter a number for ${country.name}.';
          }
        });
        _countryFieldKey.currentState?.didChange(country);
      },
    );
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return (_isTamil
            ? 'இந்த மின்னஞ்சலுக்கு ஏற்கனவே கணக்கு உள்ளது. உள்நுழையவும்.'
            : 'An account already exists with this email. Please login instead.');
      case 'invalid-email':
        return (_isTamil
            ? 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்.'
            : 'Please enter a valid email address.');
      case 'weak-password':
        return (_isTamil
            ? 'கடவுச்சொல் பலவீனமாக உள்ளது. வலுவான கடவுச்சொல்லைப் பயன்படுத்தவும்.'
            : 'Password is too weak. Please use a stronger password.');
      case 'operation-not-allowed':
        return (_isTamil
            ? 'தற்போது கணக்கு உருவாக்கம் முடக்கப்பட்டுள்ளது.'
            : 'Account creation is currently disabled.');
      default:
        return (_isTamil
            ? 'பதிவு தோல்வியடைந்தது. மீண்டும் முயற்சிக்கவும்.'
            : 'Signup failed. Please try again.');
    }
  }
}
