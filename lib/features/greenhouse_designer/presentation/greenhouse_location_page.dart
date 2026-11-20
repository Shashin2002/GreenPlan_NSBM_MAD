import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_gebere/core/services/weather_service.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class GreenhouseLocationDraft {
  const GreenhouseLocationDraft({
    required this.location,
    required this.photoPreviewBase64,
  });

  final GreenhouseFarmLocation location;
  final String? photoPreviewBase64;
}

class GreenhouseLocationPage extends StatefulWidget {
  const GreenhouseLocationPage({
    required this.onContinue,
    required this.onBack,
    this.initialLocation,
    this.initialPhotoPreview,
    super.key,
  });

  final ValueChanged<GreenhouseLocationDraft> onContinue;
  final VoidCallback onBack;
  final GreenhouseFarmLocation? initialLocation;
  final String? initialPhotoPreview;

  @override
  State<GreenhouseLocationPage> createState() => _GreenhouseLocationPageState();
}

class _GreenhouseLocationPageState extends State<GreenhouseLocationPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  GreenhouseClimateZone? _climateZone;
  GreenhouseWaterSource? _waterSource;
  String? _photoPreview;
  Map<String, dynamic>? _currentWeather;
  bool _isLocating = false;
  bool _isLoadingWeather = false;

  @override
  void initState() {
    super.initState();
    _latitudeController = TextEditingController(
      text: widget.initialLocation?.latitude.toString() ?? '',
    );
    _longitudeController = TextEditingController(
      text: widget.initialLocation?.longitude.toString() ?? '',
    );
    _climateZone = widget.initialLocation?.climateZone;
    _waterSource = widget.initialLocation?.waterSource;
    _photoPreview = widget.initialPhotoPreview;
  }

  @override
  void dispose() {
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _useDeviceLocation() async {
    setState(() => _isLocating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _showMessage('Location services are turned off.');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage(
          'Location permission is unavailable. You can enter coordinates manually.',
        );
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      if (!mounted) return;
      setState(() {
        _latitudeController.text = position.latitude.toStringAsFixed(6);
        _longitudeController.text = position.longitude.toStringAsFixed(6);
      });
    } on Object {
      _showMessage(
        'Could not read device location. You can enter coordinates manually.',
      );
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _loadCurrentWeather() async {
    if (!_formKey.currentState!.validate()) return;
    final latitude = double.parse(_latitudeController.text.trim());
    final longitude = double.parse(_longitudeController.text.trim());
    final error = GreenhousePlanValidator.validateCoordinates(
      latitude,
      longitude,
    );
    if (error != null) {
      _showMessage(error);
      return;
    }
    setState(() => _isLoadingWeather = true);
    try {
      final weather = await WeatherService.instance.getWeatherAtCoordinates(
        latitude,
        longitude,
        forceRefresh: true,
      );
      if (mounted) setState(() => _currentWeather = weather);
    } on Object {
      if (mounted) {
        _showMessage('Current conditions are unavailable. Try again later.');
      }
    } finally {
      if (mounted) setState(() => _isLoadingWeather = false);
    }
  }

  Future<void> _selectLandPhoto() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 70,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 512 * 1024) {
        _showMessage(
          'Choose a photo smaller than 512 KB so it can be saved on this device.',
        );
        return;
      }
      if (mounted) {
        setState(() => _photoPreview = base64Encode(bytes));
      }
    } on Object {
      _showMessage('Could not read that photo. Please choose another one.');
    }
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final latitude = double.parse(_latitudeController.text.trim());
    final longitude = double.parse(_longitudeController.text.trim());
    final error =
        GreenhousePlanValidator.validateCoordinates(latitude, longitude);
    if (error != null) {
      _showMessage(error);
      return;
    }
    widget.onContinue(
      GreenhouseLocationDraft(
        location: GreenhouseFarmLocation(
          latitude: latitude,
          longitude: longitude,
          climateZone: _climateZone!,
          waterSource: _waterSource!,
        ),
        photoPreviewBase64: _photoPreview,
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF4F8F1),
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context).inlineText('New greenhouse · 2 of 3'),
          ),
          leading: IconButton(
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      AppLocalizations.of(context).inlineText('Farm location'),
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: const Color(0xFF205F2C),
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppLocalizations.of(context).inlineText(
                        'Choose a climate zone and water source. Coordinates can be entered manually; device location is optional.',
                      ),
                    ),
                    const SizedBox(height: 18),
                    _coordinatePreview(),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _isLocating ? null : _useDeviceLocation,
                      icon: _isLocating
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: Text(
                        AppLocalizations.of(context)
                            .inlineText('Use device location (optional)'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _coordinateField(
                            controller: _latitudeController,
                            label: 'Latitude',
                            minimum: -90,
                            maximum: 90,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _coordinateField(
                            controller: _longitudeController,
                            label: 'Longitude',
                            minimum: -180,
                            maximum: 180,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<GreenhouseClimateZone>(
                      initialValue: _climateZone,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .inlineText('Climate zone (selected by you)'),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null ? 'Select a climate zone.' : null,
                      items: GreenhouseClimateZone.values
                          .map(
                            (zone) => DropdownMenuItem<GreenhouseClimateZone>(
                              value: zone,
                              child: Text(zone.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _climateZone = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<GreenhouseWaterSource>(
                      initialValue: _waterSource,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .inlineText('Water source'),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null ? 'Select a water source.' : null,
                      items: GreenhouseWaterSource.values
                          .map(
                            (source) => DropdownMenuItem<GreenhouseWaterSource>(
                              value: source,
                              child: Text(source.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _waterSource = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    _weatherCard(),
                    const SizedBox(height: 12),
                    _landPhotoCard(),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      onPressed: _continue,
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(
                        AppLocalizations.of(context)
                            .inlineText('Continue to greenhouse design'),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _coordinatePreview() => Container(
        height: 130,
        decoration: BoxDecoration(
          color: const Color(0xFFE4EFE1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD4E3D0)),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.place_outlined,
                size: 38,
                color: Color(0xFF2E7D32),
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context)
                    .inlineText('Coordinate preview · not a live map'),
                style: const TextStyle(color: Color(0xFF526B54)),
              ),
            ],
          ),
        ),
      );

  Widget _coordinateField({
    required TextEditingController controller,
    required String label,
    required double minimum,
    required double maximum,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final parsed = double.tryParse(value?.trim() ?? '');
          if (parsed == null ||
              !parsed.isFinite ||
              parsed < minimum ||
              parsed > maximum) {
            return 'Enter a value from $minimum to $maximum.';
          }
          return null;
        },
      );

  Widget _weatherCard() {
    final current = _currentWeather?['current'];
    final temperature = current is Map ? current['temperature_2m'] : null;
    final condition = _currentWeather?['description'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)
                        .inlineText('Current conditions'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: _isLoadingWeather ? null : _loadCurrentWeather,
                  child: _isLoadingWeather
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          AppLocalizations.of(context).inlineText('Refresh'),
                        ),
                ),
              ],
            ),
            Text(
              temperature is num && condition is String
                  ? '${temperature.toStringAsFixed(1)} °C · $condition'
                  : 'Not loaded',
            ),
            Text(
              AppLocalizations.of(context).inlineText(
                'Open-Meteo current reading at these coordinates; not a climate average.',
              ),
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              children: [
                Text(
                  AppLocalizations.of(context)
                      .inlineText('Annual rainfall: unavailable'),
                ),
                Text(
                  AppLocalizations.of(context)
                      .inlineText('Elevation: unavailable'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _landPhotoCard() => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              if (_photoPreview == null)
                const CircleAvatar(child: Icon(Icons.photo_outlined))
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    base64Decode(_photoPreview!),
                    width: 54,
                    height: 54,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).inlineText(
                    'Land photo preview\nSaved on this device only; not uploaded to Firestore.',
                  ),
                ),
              ),
              TextButton(
                onPressed: _selectLandPhoto,
                child: Text(_photoPreview == null ? 'Add' : 'Change'),
              ),
            ],
          ),
        ),
      );
}
