import 'package:flutter/material.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class EditPersonalProfilePage extends StatefulWidget {
  const EditPersonalProfilePage({super.key, this.repository});
  final PersonalProfileGateway? repository;
  @override
  State<EditPersonalProfilePage> createState() =>
      _EditPersonalProfilePageState();
}

class _EditPersonalProfilePageState extends State<EditPersonalProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _country = TextEditingController();
  late final PersonalProfileGateway _repository =
      widget.repository ?? PersonalProfileRepository();
  bool _saving = false;
  bool _loaded = false;
  String? _error;
  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    _country.dispose();
    super.dispose();
  }

  void _prefill(PersonalProfile profile) {
    if (_loaded) return;
    _loaded = true;
    _first.text = profile.firstName;
    _last.text = profile.lastName;
    _phone.text = profile.phone ?? '';
    _country.text = profile.country ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await _repository.updateCurrent(
          firstName: _first.text,
          lastName: _last.text,
          phone: _phone.text,
          country: _country.text);
      if (mounted) Navigator.pop(context, true);
    } on Object {
      if (mounted)
        setState(() =>
            _error = AppLocalizations.of(context).text('profileSaveError'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar:
          AppBar(title: Text(AppLocalizations.of(context).text('editProfile'))),
      body: StreamBuilder<PersonalProfile?>(
          stream: _repository.watchCurrent(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            final profile = snapshot.data;
            if (profile == null)
              return Center(
                  child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(AppLocalizations.of(context)
                          .text('profileSetupRequiredToEdit'))));
            _prefill(profile);
            return SafeArea(
                child: Form(
                    key: _formKey,
                    child:
                        ListView(padding: const EdgeInsets.all(20), children: [
                      TextFormField(
                          controller: _first,
                          decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)
                                  .text('firstNameLabel')),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? AppLocalizations.of(context)
                                  .text('firstNameRequired')
                              : null),
                      TextFormField(
                          controller: _last,
                          decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)
                                  .text('lastNameLabel')),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? AppLocalizations.of(context)
                                  .text('lastNameRequired')
                              : null),
                      TextFormField(
                          initialValue: profile.email,
                          readOnly: true,
                          decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)
                                  .text('emailLabel'))),
                      TextFormField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)
                                  .text('phoneLabel')),
                          validator: (v) => v != null &&
                                  v.isNotEmpty &&
                                  !RegExp(r'^[+0-9 ()-]{7,}$').hasMatch(v)
                              ? AppLocalizations.of(context)
                                  .text('validPhoneRequired')
                              : null),
                      TextFormField(
                          controller: _country,
                          decoration: InputDecoration(
                              labelText: AppLocalizations.of(context)
                                  .text('countryLabel'))),
                      if (_error != null)
                        Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(_error!,
                                style: const TextStyle(color: Colors.red))),
                      const SizedBox(height: 24),
                      ElevatedButton(
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const CircularProgressIndicator()
                              : Text(AppLocalizations.of(context)
                                  .text('saveChanges')))
                    ])));
          }));
}
