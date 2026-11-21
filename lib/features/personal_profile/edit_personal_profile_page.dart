import 'dart:async';
import 'dart:typed_data';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_gebere/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart';
import 'package:smart_gebere/features/personal_profile/cloudinary_profile_photo_repository.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/features/personal_profile/profile_photo.dart';
import 'package:smart_gebere/features/phone/country_phone.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/localized_text.dart';

Stream<T> _withInitialTimeout<T>(
  Stream<T> source,
  Duration timeout,
) =>
    Stream<T>.multi((controller) {
      var receivedValue = false;
      var isClosed = false;
      Timer? timer;
      late StreamSubscription<T> subscription;

      void close() {
        if (isClosed) return;
        isClosed = true;
        timer?.cancel();
        unawaited(controller.close());
      }

      subscription = source.listen(
        (value) {
          if (isClosed) return;
          if (!receivedValue) {
            receivedValue = true;
            timer?.cancel();
          }
          controller.add(value);
        },
        onError: (Object error, StackTrace stackTrace) {
          if (isClosed) return;
          controller.addError(error, stackTrace);
        },
        onDone: close,
      );
      if (!receivedValue) {
        timer = Timer(timeout, () {
          if (receivedValue || isClosed) return;
          controller.addError(
            TimeoutException(
              'Timed out waiting for your profile. Check your connection and retry.',
            ),
          );
          close();
          unawaited(subscription.cancel());
        });
      }
      controller.onCancel = () {
        isClosed = true;
        timer?.cancel();
        return subscription.cancel();
      };
    });

class EditPersonalProfilePage extends StatefulWidget {
  const EditPersonalProfilePage({
    super.key,
    this.repository,
    this.photoGateway,
    this.pickPhoto,
  });
  final PersonalProfileGateway? repository;
  final ProfilePhotoGateway? photoGateway;
  final Future<ProfilePhotoSelection?> Function()? pickPhoto;

  @override
  State<EditPersonalProfilePage> createState() =>
      _EditPersonalProfilePageState();
}

class _EditPersonalProfilePageState extends State<EditPersonalProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _countryFieldKey = GlobalKey<FormFieldState<Country>>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _province = TextEditingController();
  final _district = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  late final PersonalProfileGateway _repository =
      widget.repository ?? PersonalProfileRepository();
  late final ProfilePhotoGateway _photoGateway =
      widget.photoGateway ?? CloudinaryProfilePhotoRepository();
  Country? _country;
  String? _originalPhone;
  String? _originalCountry;
  String _initialEditablePhone = '';
  bool _saving = false;
  bool _photoBusy = false;
  bool _removePhoto = false;
  Uint8List? _selectedPhotoBytes;
  String? _selectedPhotoType;
  bool _loaded = false;
  String? _error;
  late Stream<PersonalProfile?> _profileStream;

  @override
  void initState() {
    super.initState();
    _profileStream = _watchProfile();
  }

  Stream<PersonalProfile?> _watchProfile() => _withInitialTimeout(
        _repository.watchCurrent(),
        const Duration(seconds: 20),
      );

  void _retryProfileLoad() {
    setState(() {
      _profileStream = _watchProfile();
      _error = null;
    });
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    _province.dispose();
    _district.dispose();
    _city.dispose();
    _address.dispose();
    super.dispose();
  }

  void _prefill(PersonalProfile profile) {
    if (_loaded) return;
    _loaded = true;
    _first.text = profile.firstName;
    _last.text = profile.lastName;
    _originalPhone = profile.phone;
    _originalCountry = profile.country;
    _country = CountryPhone.resolveStoredCountry(profile.country);
    _initialEditablePhone = _country == null
        ? profile.phone ?? ''
        : CountryPhone.editablePhone(
            country: _country!,
            storedPhone: profile.phone,
          );
    _phone.text = _initialEditablePhone;
    _province.text = profile.province ?? '';
    _district.text = profile.district ?? '';
    _city.text = profile.city ?? '';
    _address.text = profile.address ?? '';
  }

  bool get _phoneChanged => _phone.text.trim() != _initialEditablePhone.trim();

  bool get _countryChanged =>
      _country?.name.trim().toLowerCase() !=
      _originalCountry?.trim().toLowerCase();

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return _originalPhone?.trim().isNotEmpty ?? false
          ? AppLocalizations.of(context)
              .message('uiPhoneNumberIsRequiredToReplaceTheSavedNumber')
          : null;
    }
    if (!_phoneChanged) return null;
    final country = _country;
    if (country == null) {
      return AppLocalizations.of(context)
          .message('uiSelectACountryBeforeUpdatingThePhone');
    }
    try {
      CountryPhone.normalize(country: country, input: phone);
      return null;
    } on CountryPhoneValidationException catch (error) {
      return error.message;
    }
  }

  Future<ProfilePhotoSelection?> _pickFromGallery() async {
    final picked = await ImagePicker()
        .pickImage(
          source: ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
        )
        .timeout(const Duration(seconds: 60));
    if (picked == null) return null;
    final bytes =
        await picked.readAsBytes().timeout(const Duration(seconds: 20));
    final type = ProfilePhotoValidator.inferContentType(bytes);
    if (type == null) {
      throw const ProfilePhotoException(
        'Choose a valid JPEG, PNG, or WebP image.',
      );
    }
    return ProfilePhotoSelection(bytes: bytes, contentType: type);
  }

  Future<void> _choosePhoto() async {
    if (_saving || _photoBusy) return;
    setState(() {
      _photoBusy = true;
      _error = null;
    });
    try {
      final photo = await (widget.pickPhoto ?? _pickFromGallery)()
          .timeout(const Duration(seconds: 60));
      if (photo == null) return;
      ProfilePhotoValidator.validate(photo);
      if (mounted) {
        setState(() {
          _selectedPhotoBytes = photo.bytes;
          _selectedPhotoType =
              ProfilePhotoValidator.normalizeContentType(photo.contentType);
          _removePhoto = false;
        });
      }
    } on ProfilePhotoException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) {
        setState(
          () => _error = AppLocalizations.of(context)
              .message('uiPhotoSelectionTimedOutCheckYourConnectionAndTry'),
        );
      }
    } on Object {
      if (mounted) {
        setState(
          () => _error = AppLocalizations.of(context)
              .message('uiCouldNotReadThatImageTryAnotherFile'),
        );
      }
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _save(PersonalProfile profile) async {
    if (_saving ||
        _photoBusy ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final country = _country;
    if (country == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final phone = _phoneChanged
          ? CountryPhone.normalize(country: country, input: _phone.text).e164
          : _originalPhone ?? '';
      await _repository.updateCurrent(
        firstName: _first.text,
        lastName: _last.text,
        phone: phone,
        country: country.name,
      );
      if (_repository is PersonalProfileRepository) {
        await _repository.updateLocation(
          province: _province.text,
          district: _district.text,
          city: _city.text,
          address: _address.text,
        );
      }
      final photo = _selectedPhotoBytes == null || _selectedPhotoType == null
          ? null
          : ProfilePhotoSelection(
              bytes: _selectedPhotoBytes!,
              contentType: _selectedPhotoType!,
            );
      if (photo != null) {
        await _photoGateway.replaceCurrent(
          photo: photo,
          previousPhotoPath: profile.photoPath,
        );
      } else if (_removePhoto &&
          (profile.photoPath != null || profile.profileImage != null)) {
        final cleaned = await _photoGateway.removeCurrent(
          photoPath: profile.photoPath,
          profileImage: profile.profileImage,
        );
        if (!cleaned && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).message(
                  'uiPhotoRemovedStorageCleanupWillBeRetriedSafelyLater',
                ),
              ),
            ),
          );
        }
      }
      if (mounted) Navigator.pop(context, true);
    } on CountryPhoneValidationException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ProfilePhotoException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Object {
      if (mounted) {
        setState(
          () => _error =
              AppLocalizations.of(context).message('profileSaveFailed'),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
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
        setState(() {
          _country = country;
          _error = null;
        });
        _countryFieldKey.currentState?.didChange(country);
      },
    );
  }

  @override
  Widget build(BuildContext context) => GreenPlanAuthScaffold(
        child: StreamBuilder<PersonalProfile?>(
          stream: _profileStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppLocalizations.of(context).message(
                          'uiCouldNotLoadYourProfileCheckYourConnectionAnd',
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('retry-profile-load'),
                        onPressed: _retryProfileLoad,
                        child:
                            Text(AppLocalizations.of(context).message('retry')),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final profile = snapshot.data;
            if (profile == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    AppLocalizations.of(context)
                        .message('profileSetupRequired'),
                  ),
                ),
              );
            }
            _prefill(profile);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 24),
                      _ProfileSection(
                        title: AppLocalizations.of(context)
                            .message('uiProfilePhoto'),
                        subtitle: AppLocalizations.of(context).message(
                          'uiChooseAPhotoThatHelpsPeopleRecogniseYou',
                        ),
                        child: _buildPhotoEditor(profile),
                      ),
                      const SizedBox(height: 22),
                      _ProfileSection(
                        title: AppLocalizations.of(context)
                            .message('uiPersonalInformation'),
                        subtitle: AppLocalizations.of(context)
                            .message('uiKeepYourAccountDetailsUpToDate'),
                        child: Column(
                          children: [
                            _buildTextField(
                              controller: _first,
                              label: _localized(
                                context,
                                'firstNameLabel',
                                'First name',
                              ),
                              hint: AppLocalizations.of(context)
                                  .message('uiEnterYourFirstName'),
                              icon: Icons.person_outline,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                      ? AppLocalizations.of(context)
                                          .message('firstNameRequired')
                                      : null,
                            ),
                            const SizedBox(height: 18),
                            _buildTextField(
                              controller: _last,
                              label: _localized(
                                context,
                                'lastNameLabel',
                                'Last name',
                              ),
                              hint: AppLocalizations.of(context)
                                  .message('uiEnterYourLastName'),
                              icon: Icons.person_outline,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                      ? AppLocalizations.of(context)
                                          .message('lastNameRequired')
                                      : null,
                            ),
                            const SizedBox(height: 18),
                            _buildTextField(
                              initialValue: profile.email,
                              label: localizedText(
                                context,
                                'Email address',
                                'மின்னஞ்சல்',
                              ),
                              hint: AppLocalizations.of(context)
                                  .message('emailAddress'),
                              icon: Icons.email_outlined,
                              readOnly: true,
                            ),
                            const SizedBox(height: 18),
                            _buildCountryField(),
                            const SizedBox(height: 18),
                            _buildTextField(
                              controller: _phone,
                              label: AppLocalizations.of(context)
                                  .message('uiPhoneNumber'),
                              hint: _country?.example ??
                                  AppLocalizations.of(context)
                                      .message('selectCountryFirst'),
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              prefixText: _country == null
                                  ? null
                                  : '+${_country!.phoneCode} ',
                              helperText: _countryChanged && !_phoneChanged
                                  ? AppLocalizations.of(context).message(
                                      'uiCountryChangedYourSavedPhoneNumberWillRemainUnchanged',
                                    )
                                  : AppLocalizations.of(context).message(
                                      'uiEnterANationalNumberItIsSavedInE',
                                    ),
                              validator: _validatePhone,
                            ),
                            const SizedBox(height: 18),
                            _buildTextField(
                              controller: _province,
                              label: _localized(
                                context,
                                'profileProvince',
                                'Province',
                              ),
                              hint: AppLocalizations.of(context)
                                  .message('uiEGWesternProvince'),
                              icon: Icons.map_outlined,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) =>
                                  value != null && value.trim().length > 80
                                      ? AppLocalizations.of(context).message(
                                          'uiProvinceMustBeCharactersOrFewer',
                                        )
                                      : null,
                            ),
                            const SizedBox(height: 18),
                            _buildTextField(
                              controller: _district,
                              label: _localized(
                                context,
                                'profileDistrict',
                                'District',
                              ),
                              hint: AppLocalizations.of(context)
                                  .message('uiEGColombo'),
                              icon: Icons.location_city_outlined,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) =>
                                  value != null && value.trim().length > 80
                                      ? AppLocalizations.of(context).message(
                                          'uiDistrictMustBeCharactersOrFewer',
                                        )
                                      : null,
                            ),
                            const SizedBox(height: 18),
                            _buildTextField(
                              controller: _city,
                              label: _localized(
                                context,
                                'profileCity',
                                'City or town',
                              ),
                              hint: AppLocalizations.of(context)
                                  .message('profileOptional'),
                              icon: Icons.location_on_outlined,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) => value != null &&
                                      value.trim().length > 80
                                  ? AppLocalizations.of(context)
                                      .message('uiCityMustBeCharactersOrFewer')
                                  : null,
                            ),
                            const SizedBox(height: 18),
                            _buildTextField(
                              controller: _address,
                              label: _localized(
                                context,
                                'profileAddress',
                                'Address',
                              ),
                              hint: AppLocalizations.of(context)
                                  .message('profileOptional'),
                              icon: Icons.home_outlined,
                              textCapitalization: TextCapitalization.words,
                              validator: (value) =>
                                  value != null && value.trim().length > 180
                                      ? AppLocalizations.of(context).message(
                                          'uiAddressMustBeCharactersOrFewer',
                                        )
                                      : null,
                            ),
                          ],
                        ),
                      ),
                      if (_countryChanged &&
                          !_phoneChanged &&
                          (_originalPhone?.startsWith('+') ?? false))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            AppLocalizations.of(context).message(
                              'uiTheExistingInternationalNumberIsPreservedUpdateItExplicitly',
                            ),
                          ),
                        ),
                      if (_error != null) ...[
                        const SizedBox(height: 16),
                        _buildErrorMessage(_error!),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          key: const Key('save-profile-changes'),
                          onPressed: _saving || _photoBusy
                              ? null
                              : () => _save(profile),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1F5D3B),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFF9AB8A6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  _localized(
                                    context,
                                    'saveChanges',
                                    AppLocalizations.of(context)
                                        .message('saveChanges'),
                                  ),
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

  String _localized(BuildContext context, String key, String fallback) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)
            ?.text(key) ??
        fallback;
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: AppLocalizations.of(context).message('back'),
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF1F5D3B),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          _localized(
            context,
            'editProfile',
            AppLocalizations.of(context).message('editProfile'),
          ),
          style: GoogleFonts.poppins(
            color: const Color(0xFF17452D),
            fontSize: 27,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppLocalizations.of(context)
              .message('uiManageYourPersonalInformationAndProfilePhoto'),
          style: GoogleFonts.poppins(
            color: const Color(0xFF66776B),
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildCountryField() => FormField<Country>(
        key: _countryFieldKey,
        initialValue: _country,
        validator: (value) => value == null
            ? AppLocalizations.of(context)
                .message('uiSelectTheCountryForThisProfile')
            : null,
        builder: (field) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _fieldLabel(AppLocalizations.of(context).message('country')),
            const SizedBox(height: 7),
            Semantics(
              button: true,
              label: _country == null
                  ? AppLocalizations.of(context).message('selectCountry')
                  : AppLocalizations.of(context).message('uiCountryPlus', {
                      'value0': AppLocalizations.of(context).countryName(
                        _country!.countryCode,
                        _country!.name,
                      ),
                      'value1': _country!.phoneCode,
                    }),
              child: InkWell(
                key: const Key('profile-country-selector'),
                borderRadius: BorderRadius.circular(14),
                onTap: _saving ? null : _showCountryPicker,
                child: InputDecorator(
                  decoration: _inputDecoration(
                    errorText: field.errorText,
                    prefixIcon: const Icon(Icons.public_outlined),
                    suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                  child: Text(
                    _country == null
                        ? AppLocalizations.of(context).message('selectCountry')
                        : '${_country!.flagEmoji} ${AppLocalizations.of(context).countryName(_country!.countryCode, _country!.name)} (+${_country!.phoneCode})',
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildTextField({
    required String label,
    required String hint,
    required IconData icon,
    TextEditingController? controller,
    String? initialValue,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? prefixText,
    String? helperText,
    bool readOnly = false,
    String? Function(String?)? validator,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel(label),
          const SizedBox(height: 7),
          TextFormField(
            controller: controller,
            initialValue: initialValue,
            readOnly: readOnly,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            validator: validator,
            style: GoogleFonts.poppins(fontSize: 14),
            decoration: _inputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon),
              prefixText: prefixText,
              helperText: helperText,
              fillColor: readOnly ? const Color(0xFFF7FAF7) : Colors.white,
            ),
          ),
        ],
      );

  Widget _fieldLabel(String label) => Text(
        label,
        style: GoogleFonts.poppins(
          color: const Color(0xFF35473B),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      );

  InputDecoration _inputDecoration({
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? helperText,
    String? errorText,
    Color? fillColor,
  }) =>
      InputDecoration(
        hintText: hintText,
        hintStyle:
            GoogleFonts.poppins(color: const Color(0xFF849188), fontSize: 14),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        prefixText: prefixText,
        helperText: helperText,
        errorText: errorText,
        filled: true,
        fillColor: fillColor ?? Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD5E6D9)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD5E6D9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1F5D3B), width: 1.5),
        ),
      );

  Widget _buildErrorMessage(String message) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F0),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF2C7C2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFB3261E)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF8E1B15),
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildPhotoEditor(PersonalProfile profile) {
    final preview = _selectedPhotoBytes;
    final stored =
        (profile.photoPath != null || profile.profileImage != null) &&
            !_removePhoto;
    return Column(
      children: [
        Semantics(
          image: true,
          label: preview != null
              ? AppLocalizations.of(context).message('uiNewProfilePhotoPreview')
              : AppLocalizations.of(context).message(
                  'uiCurrentProfilePhotoFor',
                  {'value0': profile.displayName},
                ),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Color(0xFF1F5D3B),
              shape: BoxShape.circle,
            ),
            child: preview == null
                ? ProfilePhotoAvatar(
                    photoPath: stored ? profile.photoPath : null,
                    photoUrl: stored ? profile.profileImage?.secureUrl : null,
                    initials: profile.displayName,
                    radius: 52,
                  )
                : CircleAvatar(
                    radius: 52,
                    backgroundImage: MemoryImage(preview),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (preview != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              AppLocalizations.of(context).message('uiNewPhotoSelected'),
              style: GoogleFonts.poppins(
                color: const Color(0xFF1F5D3B),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton.icon(
              key: const Key('change-profile-photo'),
              onPressed: _saving || _photoBusy ? null : _choosePhoto,
              icon: _photoBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.camera_alt_outlined),
              label:
                  Text(AppLocalizations.of(context).message('uiChangePhoto')),
            ),
            if (preview != null)
              TextButton(
                key: const Key('cancel-profile-photo-selection'),
                onPressed: _saving
                    ? null
                    : () => setState(() {
                          _selectedPhotoBytes = null;
                          _selectedPhotoType = null;
                        }),
                child: Text(
                  AppLocalizations.of(context).message('uiCancelSelection'),
                ),
              ),
            if (stored)
              TextButton.icon(
                key: const Key('remove-profile-photo'),
                onPressed: _saving
                    ? null
                    : () => setState(() {
                          _removePhoto = true;
                          _selectedPhotoBytes = null;
                          _selectedPhotoType = null;
                        }),
                icon: const Icon(Icons.delete_outline),
                label:
                    Text(AppLocalizations.of(context).message('uiRemovePhoto')),
              ),
          ],
        ),
      ],
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD5E6D9)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                color: const Color(0xFF17452D),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                color: const Color(0xFF66776B),
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      );
}
