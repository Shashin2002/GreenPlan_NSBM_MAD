import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/models/farm_profile.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/services/private_cache_session.dart';
import '../../core/widgets/private_cache_boundary.dart';
import '../../l10n/app_localizations.dart';
import '../harvest/data/harvest_models.dart';
import '../harvest/data/harvest_repository.dart';
import '../greenhouse_designer/data/greenhouse_plan_repository.dart';
import '../greenhouse_designer/domain/greenhouse_plan.dart';
import '../greenhouse_designer/presentation/my_greenhouses_page.dart';
import 'farm_profile_repository.dart';

class FarmProfilePage extends StatelessWidget {
  const FarmProfilePage({
    super.key,
    this.cacheSession,
    this.repository,
    this.cropLibrary,
  });

  final PrivateCacheSession? cacheSession;
  final FarmProfileRepository? repository;
  final Stream<List<CropLibraryCrop>>? cropLibrary;

  @override
  Widget build(BuildContext context) => PrivateCacheBoundary(
        session: cacheSession ?? PrivateCacheSession.firebase,
        builder: (context, lease) => _FarmProfileForm(
          lease: lease,
          repository: repository ?? FarmProfileRepository(),
          cropLibrary: cropLibrary,
        ),
      );
}

class _FarmProfileForm extends StatefulWidget {
  const _FarmProfileForm({
    required this.lease,
    required this.repository,
    this.cropLibrary,
  });

  final PrivateCacheLease lease;
  final FarmProfileRepository repository;
  final Stream<List<CropLibraryCrop>>? cropLibrary;

  @override
  State<_FarmProfileForm> createState() => _FarmProfilePageState();
}

class _FarmProfilePageState extends State<_FarmProfileForm> {
  bool get _isCurrentOwner => mounted && widget.lease.isCurrent;
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _farmSizeController = TextEditingController();
  final _zoneController = TextEditingController();
  final _woredaController = TextEditingController();
  final _kebeleController = TextEditingController();
  final _marketController = TextEditingController();
  final _marketDistanceController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  FarmProfile? _existingProfile;
  List<GreenhousePlan> _greenhousePlans = const [];
  bool _greenhousesLoading = true;

  // Dropdown values
  String _selectedRegion = 'Oromia';
  String _selectedSoilType = 'Unknown';
  String _selectedIrrigationType = 'Rain-fed';
  String _selectedFarmingType = 'subsistence';
  String _selectedExperience = '1-5 years';
  bool _hasWaterAccess = false;
  bool _usesChemicalFertilizers = false;
  bool _usesOrganic = true;
  bool _hasTransport = false;

  List<String> _preferredCrops = [];
  List<String> _currentCrops = [];
  List<String> _availableEquipment = [];
  List<String> _libraryCropNames = [];
  late final StreamSubscription<List<CropLibraryCrop>> _cropSubscription;

  final List<String> _allCrops = [
    'Teff',
    'Wheat',
    'Barley',
    'Maize',
    'Sorghum',
    'Millet',
    'Coffee',
    'Sesame',
    'Niger Seed',
    'Flax',
    'Sunflower',
    'Chickpea',
    'Lentil',
    'Faba Bean',
    'Field Pea',
    'Haricot Bean',
    'Potato',
    'Onion',
    'Cabbage',
    'Carrot',
    'Enset',
    'Banana',
    'Mango',
    'Papaya',
    'Avocado',
    'Orange',
    'Chat',
    'Sugar Cane',
    'Cotton',
    'Tobacco',
  ];

  final List<String> _allEquipment = [
    'Hand hoe',
    'Oxen plow',
    'Tractor',
    'Thresher',
    'Sprayer',
    'Pump',
    'Storage silo',
    'Cart',
    'Wheelbarrow',
  ];

  @override
  void initState() {
    super.initState();
    _cropSubscription =
        (widget.cropLibrary ?? HarvestRepository.instance.watchCropLibrary())
            .listen(
      (crops) {
        if (mounted && widget.lease.isCurrent) {
          setState(() {
            _libraryCropNames = crops.map((crop) => crop.name).toList();
          });
        }
      },
      onError: (Object error) {
        debugPrint('[FarmProfile] Could not load Crop Library: $error');
      },
    );
    _loadProfile();
    _loadGreenhouses();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _farmSizeController.dispose();
    _zoneController.dispose();
    _woredaController.dispose();
    _kebeleController.dispose();
    _marketController.dispose();
    _marketDistanceController.dispose();
    _cropSubscription.cancel();
    super.dispose();
  }

  List<String> get _allCropOptions {
    final seen = <String>{};
    return [
      ..._allCrops,
      ..._libraryCropNames,
      ..._currentCrops,
      ..._preferredCrops,
    ].where((crop) => seen.add(crop.toLowerCase())).toList();
  }

  Future<void> _loadProfile() async {
    try {
      final cached = widget.repository.cached(widget.lease);
      if (cached != null && _isCurrentOwner) _populateForm(cached);
      final profile = await widget.repository.load(
        widget.lease,
        online: context.read<ConnectivityService>().isOnline,
      );
      if (!mounted || !widget.lease.isCurrent) return;
      if (profile != null) _populateForm(profile);
    } on PrivateCacheSessionChanged {
      return;
    } on Object catch (error) {
      debugPrint('[FarmProfile] Profile load failed: $error');
    }
    if (mounted && widget.lease.isCurrent) setState(() => _isLoading = false);
  }

  Future<void> _loadGreenhouses() async {
    try {
      final result =
          await GreenhousePlanRepository().loadPlans(widget.lease.uid);
      if (mounted && widget.lease.isCurrent) {
        setState(() => _greenhousePlans = result.plans);
      }
    } on Object {
      // The summary remains empty if the owner-scoped cloud/cache read fails.
    } finally {
      if (mounted && widget.lease.isCurrent) {
        setState(() => _greenhousesLoading = false);
      }
    }
  }

  Widget _profileHeader() {
    final user = FirebaseAuth.instance.currentUser;
    final name = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : (user?.displayName?.trim().isNotEmpty ?? false)
            ? user!.displayName!.trim()
            : 'Farmer';
    final initial = name.characters.first.toUpperCase();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF164B35),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(children: [
        CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            backgroundImage:
                user?.photoURL == null ? null : NetworkImage(user!.photoURL!),
            child: user?.photoURL == null
                ? Text(initial,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF164B35)))
                : null),
        const SizedBox(width: 16),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800)),
          if (user?.email?.isNotEmpty ?? false)
            Text(user!.email!,
                style: const TextStyle(color: Color(0xFFD8F1E2))),
        ])),
      ]),
    );
  }

  Widget _greenhouseSummary() {
    final area = _greenhousePlans.fold<double>(
        0, (sum, plan) => sum + plan.areaSquareMeters);
    final active =
        _greenhousePlans.where((plan) => plan.activeCrop != null).length;
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('My Greenhouses',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF164B35))),
              const SizedBox(height: 12),
              Text(_greenhousesLoading
                  ? 'Loading greenhouse summary…'
                  : '${_greenhousePlans.length} greenhouses · ${area.toStringAsFixed(1)} m² · $active active crops'),
              for (final plan in _greenhousePlans.take(3))
                ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.warehouse_outlined,
                        color: Color(0xFF2E7D32)),
                    title: Text(plan.name),
                    subtitle: Text(
                        '${plan.activeCrop?.name ?? 'No active crop'} · ${plan.areaSquareMeters.toStringAsFixed(1)} m²')),
              Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => MyGreenhousesPage(
                                    ownerUid: widget.lease.uid,
                                  ))),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('View All Greenhouses'))),
            ])));
  }

  void _populateForm(FarmProfile profile) {
    _existingProfile = profile;
    _nameController.text = profile.farmerName;
    _phoneController.text = profile.phoneNumber;
    _farmSizeController.text = profile.farmSizeHectares.toString();
    _marketController.text = profile.nearestMarket;
    _marketDistanceController.text = profile.distanceToMarketKm.toString();
    _selectedRegion = profile.region;
    _zoneController.text = profile.zone;
    _woredaController.text = profile.woreda;
    _kebeleController.text = profile.kebele;
    _selectedSoilType = profile.soilType;
    _selectedIrrigationType = profile.irrigationType;
    _selectedFarmingType = profile.farmingType;
    _selectedExperience = profile.farmingExperience;
    _hasWaterAccess = profile.hasAccessToWater;
    _usesChemicalFertilizers = profile.usesChemicalFertilizers;
    _usesOrganic = profile.usesOrganic;
    _hasTransport = profile.hasTransport;
    _preferredCrops = List.from(profile.preferredCrops);
    _currentCrops = List.from(profile.currentCrops);
    _availableEquipment = List.from(profile.availableEquipment);
  }

  Future<void> _saveProfile() async {
    if (!_isCurrentOwner || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSaving = true);
    final userId = widget.lease.uid;

    final now = DateTime.now();
    final profile = FarmProfile(
      id: _existingProfile?.id ?? const Uuid().v4(),
      userId: userId,
      farmerName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      region: _selectedRegion,
      zone: _zoneController.text.trim(),
      woreda: _woredaController.text.trim(),
      kebele: _kebeleController.text.trim(),
      latitude: _existingProfile?.latitude,
      longitude: _existingProfile?.longitude,
      elevation: _existingProfile?.elevation,
      farmSizeHectares: double.tryParse(_farmSizeController.text) ?? 0.0,
      soilType: _selectedSoilType,
      irrigationType: _selectedIrrigationType,
      hasAccessToWater: _hasWaterAccess,
      farmingExperience: _selectedExperience,
      preferredCrops: _preferredCrops,
      currentCrops: _currentCrops,
      farmingType: _selectedFarmingType,
      availableEquipment: _availableEquipment,
      usesChemicalFertilizers: _usesChemicalFertilizers,
      usesOrganic: _usesOrganic,
      nearestMarket: _marketController.text.trim(),
      distanceToMarketKm:
          double.tryParse(_marketDistanceController.text) ?? 0.0,
      hasTransport: _hasTransport,
      createdAt: _existingProfile?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      await widget.repository.save(
        widget.lease,
        profile,
        online: context.read<ConnectivityService>().isOnline,
      );
      if (!mounted || !widget.lease.isCurrent) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profileSaved)),
      );
      Navigator.pop(context);
    } on PrivateCacheSessionChanged {
      return;
    } on Object {
      if (mounted && widget.lease.isCurrent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the farm profile.')),
        );
      }
    } finally {
      if (mounted && widget.lease.isCurrent) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(loc.farmProfile)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _profileHeader(),
            const SizedBox(height: 16),
            _greenhouseSummary(),
            const SizedBox(height: 24),
            const Text('Account Information',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF164B35))),
            const SizedBox(height: 8),
            // Section: Basic Info
            _buildSectionHeader(loc.basicInfo, Icons.person),
            const SizedBox(height: 8),
            _buildTextField(
              _nameController,
              loc.farmerName,
              Icons.person_outline,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              _phoneController,
              loc.phoneNumber,
              Icons.phone,
              keyboard: TextInputType.phone,
            ),

            const SizedBox(height: 24),

            // Section: Location
            _buildSectionHeader(loc.location, Icons.location_on),
            const SizedBox(height: 8),
            _buildDropdown(
              value: _selectedRegion,
              label: loc.region,
              items: EthiopianRegion.values.map((r) => r.displayName).toList(),
              onChanged: (v) =>
                  setState(() => _selectedRegion = v ?? _selectedRegion),
            ),
            const SizedBox(height: 12),
            _buildTextField(
              _zoneController,
              loc.zone,
              Icons.map_outlined,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              _woredaController,
              loc.woreda,
              Icons.map,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              _kebeleController,
              loc.kebele,
              Icons.home,
            ),

            const SizedBox(height: 24),

            // Section: Farm Details
            _buildSectionHeader(loc.farmDetails, Icons.agriculture),
            const SizedBox(height: 8),
            _buildTextField(
              _farmSizeController,
              loc.farmSizeHectares,
              Icons.square_foot,
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _buildDropdown(
              value: _selectedSoilType,
              label: loc.soilType,
              items: SoilType.values.map((s) => s.displayName).toList(),
              onChanged: (v) =>
                  setState(() => _selectedSoilType = v ?? _selectedSoilType),
            ),
            const SizedBox(height: 12),
            _buildDropdown(
              value: _selectedIrrigationType,
              label: loc.irrigationType,
              items: IrrigationType.values.map((i) => i.displayName).toList(),
              onChanged: (v) => setState(
                () => _selectedIrrigationType = v ?? _selectedIrrigationType,
              ),
            ),
            const SizedBox(height: 12),
            _buildSwitch(
              loc.hasWaterAccess,
              _hasWaterAccess,
              (v) => setState(() => _hasWaterAccess = v),
            ),

            const SizedBox(height: 24),

            // Section: Farming Practice
            _buildSectionHeader(loc.farmingPractice, Icons.eco),
            const SizedBox(height: 8),
            _buildDropdown(
              value: _selectedFarmingType,
              label: loc.farmingType,
              items: const ['subsistence', 'commercial', 'mixed'],
              itemLabels: [loc.subsistence, loc.commercial, loc.mixed],
              onChanged: (v) => setState(
                () => _selectedFarmingType = v ?? _selectedFarmingType,
              ),
            ),
            const SizedBox(height: 12),
            _buildDropdown(
              value: _selectedExperience,
              label: loc.experience,
              items: const [
                '< 1 year',
                '1-5 years',
                '5-10 years',
                '> 10 years',
              ],
              onChanged: (v) => setState(
                () => _selectedExperience = v ?? _selectedExperience,
              ),
            ),
            const SizedBox(height: 12),
            _buildSwitch(
              loc.usesChemicalFertilizers,
              _usesChemicalFertilizers,
              (v) => setState(() => _usesChemicalFertilizers = v),
            ),
            _buildSwitch(
              loc.usesOrganic,
              _usesOrganic,
              (v) => setState(() => _usesOrganic = v),
            ),

            const SizedBox(height: 24),

            // Section: Crops
            _buildSectionHeader(loc.crops, Icons.grass),
            const SizedBox(height: 8),
            _buildChipSelector(
              label: loc.currentCrops,
              selected: _currentCrops,
              options: _allCropOptions,
              onChanged: (crops) => setState(() => _currentCrops = crops),
            ),
            const SizedBox(height: 12),
            _buildChipSelector(
              label: loc.preferredCrops,
              selected: _preferredCrops,
              options: _allCropOptions,
              onChanged: (crops) => setState(() => _preferredCrops = crops),
            ),

            const SizedBox(height: 24),

            // Section: Equipment
            _buildSectionHeader(loc.equipment, Icons.build),
            const SizedBox(height: 8),
            _buildChipSelector(
              label: loc.availableEquipment,
              selected: _availableEquipment,
              options: _allEquipment,
              onChanged: (eq) => setState(() => _availableEquipment = eq),
            ),

            const SizedBox(height: 24),

            // Section: Market Access
            _buildSectionHeader(loc.marketAccess, Icons.store),
            const SizedBox(height: 8),
            _buildTextField(
              _marketController,
              loc.nearestMarket,
              Icons.storefront,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              _marketDistanceController,
              loc.distanceToMarketKm,
              Icons.straighten,
              keyboard: TextInputType.number,
            ),
            const SizedBox(height: 12),
            _buildSwitch(
              loc.hasTransport,
              _hasTransport,
              (v) => setState(() => _hasTransport = v),
            ),

            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        loc.saveProfile,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2E7D32)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2E7D32),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required String label,
    required List<String> items,
    required void Function(String?) onChanged,
    List<String>? itemLabels,
  }) {
    // Ensure value is in items, otherwise use first item
    final safeValue = items.contains(value) ? value : items.first;

    return DropdownButtonFormField<String>(
      initialValue: safeValue,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: items.asMap().entries.map((entry) {
        final idx = entry.key;
        final item = entry.value;
        return DropdownMenuItem(
          value: item,
          child: Text(
            itemLabels != null && idx < itemLabels.length
                ? itemLabels[idx]
                : item,
          ),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildSwitch(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
      activeThumbColor: const Color(0xFF2E7D32),
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildChipSelector({
    required String label,
    required List<String> selected,
    required List<String> options,
    required void Function(List<String>) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final isSelected = selected.contains(option);
            return FilterChip(
              label: Text(option),
              selected: isSelected,
              onSelected: (sel) {
                final newList = List<String>.from(selected);
                if (sel) {
                  newList.add(option);
                } else {
                  newList.remove(option);
                }
                onChanged(newList);
              },
              selectedColor: const Color(0xFF2E7D32).withValues(alpha: 0.2),
              checkmarkColor: const Color(0xFF2E7D32),
            );
          }).toList(),
        ),
      ],
    );
  }
}
