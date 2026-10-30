import 'package:flutter/material.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import '../../l10n/localized_text.dart';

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
        setState(() => _error =
            'Could not save your profile. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(localizedText(context, 'Edit Profile', 'சுயவிவரத்தைத் திருத்து'))),
      body: StreamBuilder<PersonalProfile?>(
          stream: _repository.watchCurrent(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            final profile = snapshot.data;
            if (profile == null)
              return const Center(
                  child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                          'Personal profile setup is required before editing.')));
            _prefill(profile);
            return SafeArea(
                child: Form(
                    key: _formKey,
                    child:
                        ListView(padding: const EdgeInsets.all(20), children: [
                      TextFormField(
                          controller: _first,
                          decoration:
                              const InputDecoration(labelText: 'First name'),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'First name is required'
                              : null),
                      TextFormField(
                          controller: _last,
                          decoration:
                              const InputDecoration(labelText: 'Last name'),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Last name is required'
                              : null),
                      TextFormField(
                          initialValue: profile.email,
                          readOnly: true,
                          decoration:
                              InputDecoration(labelText: localizedText(context, 'Email', 'மின்னஞ்சல்'))),
                      TextFormField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(labelText: 'Phone'),
                          validator: (v) => v != null &&
                                  v.isNotEmpty &&
                                  !RegExp(r'^[+0-9 ()-]{7,}$').hasMatch(v)
                              ? 'Enter a valid phone number'
                              : null),
                      TextFormField(
                          controller: _country,
                          decoration:
                              const InputDecoration(labelText: 'Country')),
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
                              : const Text('Save changes'))
                    ])));
          }));
}
