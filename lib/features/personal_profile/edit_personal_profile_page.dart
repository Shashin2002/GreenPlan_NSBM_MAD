import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/features/phone/country_phone.dart';

class EditPersonalProfilePage extends StatefulWidget {
  const EditPersonalProfilePage({super.key, this.repository});
  final PersonalProfileGateway? repository;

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
  late final PersonalProfileGateway _repository =
      widget.repository ?? PersonalProfileRepository();
  Country? _country;
  String? _originalPhone;
  String? _originalCountry;
  String _initialEditablePhone = '';
  bool _saving = false;
  bool _loaded = false;
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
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
  }

  bool get _phoneChanged => _phone.text.trim() != _initialEditablePhone.trim();

  bool get _countryChanged =>
      _country?.name.trim().toLowerCase() !=
      _originalCountry?.trim().toLowerCase();

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return _originalPhone?.trim().isNotEmpty ?? false
          ? 'Phone number is required to replace the saved number.'
          : null;
    }
    if (!_phoneChanged) return null;
    final country = _country;
    if (country == null) return 'Select a country before updating the phone.';
    try {
      CountryPhone.normalize(country: country, input: phone);
      return null;
    } on CountryPhoneValidationException catch (error) {
      return error.message;
    }
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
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
      if (mounted) Navigator.pop(context, true);
    } on CountryPhoneValidationException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Object {
      if (mounted) {
        setState(
          () => _error =
              'Could not save your profile. Check your connection and try again.',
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
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Edit Profile')),
        body: StreamBuilder<PersonalProfile?>(
          stream: _repository.watchCurrent(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final profile = snapshot.data;
            if (profile == null) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Personal profile setup is required before editing.',
                  ),
                ),
              );
            }
            _prefill(profile);
            return SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        TextFormField(
                          controller: _first,
                          decoration:
                              const InputDecoration(labelText: 'First name'),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'First name is required'
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _last,
                          decoration:
                              const InputDecoration(labelText: 'Last name'),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Last name is required'
                                  : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          initialValue: profile.email,
                          readOnly: true,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                        const SizedBox(height: 16),
                        FormField<Country>(
                          key: _countryFieldKey,
                          initialValue: _country,
                          validator: (value) => value == null
                              ? 'Select the country for this profile'
                              : null,
                          builder: (field) => InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Country',
                              errorText: field.errorText,
                              border: const OutlineInputBorder(),
                            ),
                            child: Semantics(
                              button: true,
                              label: _country == null
                                  ? 'Select country'
                                  : 'Country ${_country!.name}, plus ${_country!.phoneCode}',
                              child: InkWell(
                                key: const Key('profile-country-selector'),
                                onTap: _saving ? null : _showCountryPicker,
                                child: Row(
                                  children: [
                                    const Icon(Icons.public_outlined),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _country == null
                                            ? 'Select country'
                                            : '${_country!.flagEmoji} ${_country!.name} (+${_country!.phoneCode})',
                                      ),
                                    ),
                                    const Icon(Icons.arrow_drop_down),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Phone',
                            prefixText: _country == null
                                ? null
                                : '+${_country!.phoneCode} ',
                            helperText: _countryChanged && !_phoneChanged
                                ? 'Country changed. Your saved phone number will remain unchanged until you edit it.'
                                : 'Enter a national number; it is saved in E.164 format.',
                          ),
                          validator: _validatePhone,
                        ),
                        if (_countryChanged &&
                            !_phoneChanged &&
                            (_originalPhone?.startsWith('+') ?? false))
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'The existing international number is preserved. Update it explicitly if it belongs to the new country.',
                            ),
                          ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const CircularProgressIndicator()
                              : const Text('Save changes'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
}
