import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';

import 'data/yield_prediction_service.dart';
import 'domain/yield_prediction_models.dart';
import 'presentation/yield_prediction_controller.dart';

typedef YieldCropLoader = Future<List<Map<String, dynamic>>> Function();
typedef YieldGreenhousePlanLoader = Future<List<GreenhousePlan>> Function(
    String ownerUid);

class YieldPredictionPage extends StatefulWidget {
  const YieldPredictionPage({
    super.key,
    this.predictionService,
    this.cropLoader,
    this.greenhousePlanLoader,
    this.userId,
  });

  final YieldPredictionService? predictionService;
  final YieldCropLoader? cropLoader;
  final YieldGreenhousePlanLoader? greenhousePlanLoader;
  final String? userId;

  @override
  State<YieldPredictionPage> createState() => _YieldPredictionPageState();
}

class _YieldPredictionPageState extends State<YieldPredictionPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final YieldPredictionController _predictionController;
  List<Map<String, dynamic>> _crops = [];
  Map<String, dynamic>? _selectedCrop;
  bool _isLoading = true;
  String? _loadError;
  String? _landSizeError;
  List<GreenhousePlan> _greenhousePlans = [];
  GreenhousePlan? _selectedGreenhouse;
  final _landSizeController = TextEditingController(text: '1.0');
  LandAreaUnit _landUnit = LandAreaUnit.hectare;
  final _seedAmountController = TextEditingController();
  final _fertilizerController = TextEditingController();
  final _provinceController = TextEditingController();
  final _districtController = TextEditingController();
  String _agroClimateZone = '';
  String _growingSeason = '';
  String _growingMedium = '';
  String _irrigationMethod = '';
  String _cultivationEnvironment = 'Open field';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _predictionController = YieldPredictionController(
      widget.predictionService ?? FirebaseCallableYieldPredictionService(),
    );
    for (final controller in [
      _landSizeController,
      _seedAmountController,
      _fertilizerController,
    ]) {
      controller.addListener(_invalidatePrediction);
    }
    _loadCrops();
    _loadGreenhousePlans();
  }

  @override
  void dispose() {
    _predictionController.dispose();
    _tabController.dispose();
    _landSizeController.dispose();
    _seedAmountController.dispose();
    _fertilizerController.dispose();
    _provinceController.dispose();
    _districtController.dispose();
    super.dispose();
  }

  Future<void> _loadGreenhousePlans() async {
    try {
      final ownerUid = widget.userId ?? FirebaseAuth.instance.currentUser?.uid;
      if (ownerUid == null) return;
      final plans = await (widget.greenhousePlanLoader ??
          (ownerUid) async =>
              (await GreenhousePlanRepository().loadPlans(ownerUid)).plans)(
        ownerUid,
      );
      if (!mounted) return;
      setState(() {
        _greenhousePlans =
            plans.where((plan) => plan.ownerUid == ownerUid).toList();
      });
    } on Object {
      // Manual entry remains available when greenhouse storage is offline.
    }
  }

  Future<List<Map<String, dynamic>>> _defaultCropLoader() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];
    // Ensure a restored web session has a current token before this
    // owner-scoped Firestore read. The token itself is never logged.
    await user.getIdToken(true);
    final document = await FirebaseFirestore.instance
        .collection('Farmers')
        .doc(user.uid)
        .get();
    final crops = document.data()?['crops'];
    return crops is List
        ? crops
            .whereType<Map<String, dynamic>>()
            .map(Map<String, dynamic>.from)
            .toList()
        : [];
  }

  Future<void> _loadCrops() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }
    try {
      final crops = await (widget.cropLoader ?? _defaultCropLoader)();
      if (!mounted) return;
      setState(() {
        _crops = crops;
        _selectedCrop = crops.isEmpty ? null : crops.first;
        _isLoading = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = 'Unable to load crop records. Please try again.';
      });
    }
  }

  void _invalidatePrediction() {
    _landSizeError = null;
    _predictionController.invalidate();
  }

  void _selectCrop(Map<String, dynamic> crop) {
    if (_predictionController.isPredicting) return;
    setState(() => _selectedCrop = crop);
    _invalidatePrediction();
  }

  void _selectGreenhouse(GreenhousePlan? plan) {
    if (_predictionController.isPredicting) return;
    setState(() {
      _selectedGreenhouse = plan;
      if (plan == null) return;
      _landSizeController.text = plan.areaSquareMeters.toStringAsFixed(2);
      _landUnit = LandAreaUnit.squareMeter;
      _agroClimateZone = plan.location.climateZone.label;
      _irrigationMethod = plan.irrigationMethod.label;
      _cultivationEnvironment = 'Greenhouse';
      final cropName = plan.activeCrop?.name;
      if (cropName != null) {
        for (final crop in _crops) {
          if (crop['name']?.toString().trim().toLowerCase() ==
              cropName.trim().toLowerCase()) {
            _selectedCrop = crop;
            break;
          }
        }
      }
    });
    _invalidatePrediction();
  }

  Future<void> _generatePrediction() async {
    final crop = _selectedCrop;
    final cropName = crop?['name']?.toString().trim() ?? '';
    if (crop == null || cropName.isEmpty) {
      setState(() => _landSizeError = 'Select a valid crop before predicting.');
      return;
    }
    LandArea area;
    try {
      area = LandArea.parse(_landSizeController.text, _landUnit);
    } on LandAreaValidationException catch (error) {
      setState(() => _landSizeError = error.message);
      return;
    }
    setState(() => _landSizeError = null);
    final weeks = crop['weeks'];
    await _predictionController.submit(
      YieldPredictionInput(
        cropId: crop['id']?.toString() ?? cropName,
        cropName: cropName,
        landArea: area,
        growingWeeks: weeks is List ? weeks.length : 0,
        seedAmount: _seedAmountController.text.trim(),
        fertilizer: _fertilizerController.text.trim(),
        greenhousePlanId: _selectedGreenhouse?.id,
        province: _provinceController.text.trim(),
        district: _districtController.text.trim(),
        agroClimateZone: _agroClimateZone,
        growingSeason: _growingSeason,
        growingMedium: _growingMedium,
        irrigationMethod: _irrigationMethod,
        cultivationEnvironment: _cultivationEnvironment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _predictionController,
        builder: (context, _) => Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          appBar: AppBar(
            backgroundColor: const Color(0xFF164B35),
            foregroundColor: Colors.white,
            title: Text(
              AppLocalizations.of(context).text('yieldPrediction'),
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFFD8F1E2),
              labelStyle: const TextStyle(fontWeight: FontWeight.w700),
              unselectedLabelStyle:
                  const TextStyle(fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: AppLocalizations.of(context).text('predictTab')),
                Tab(text: AppLocalizations.of(context).text('analyticsTab')),
                Tab(text: AppLocalizations.of(context).text('historyTab')),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildPredictTab(),
              _buildAnalyticsTab(),
              _buildHistoryTab(),
            ],
          ),
        ),
      );

  Widget _buildPredictTab() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final busy = _predictionController.isPredicting;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plan with your farm context',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF164B35),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Use saved greenhouse details or enter only what you know.',
                  style: GoogleFonts.poppins(color: Colors.green.shade900),
                ),
              ],
            ),
          ),
          if (_loadError != null) _errorCard(_loadError!, _loadCrops),
          _section(
            AppLocalizations.of(context).text('selectCrop'),
            Icons.grass,
            Colors.green,
            _crops.isEmpty
                ? Text(
                    AppLocalizations.of(context).text('noCropPlanPrediction'))
                : Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _crops.map((crop) {
                      final selected = identical(_selectedCrop, crop) ||
                          (_selectedCrop?['id'] != null &&
                              _selectedCrop?['id'] == crop['id']);
                      return ChoiceChip(
                        label: Text(crop['name']?.toString() ?? 'Crop'),
                        selected: selected,
                        selectedColor: Colors.green,
                        onSelected: busy ? null : (_) => _selectCrop(crop),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 16),
          _section(
            'Greenhouse plan',
            Icons.house_outlined,
            const Color(0xFF164B35),
            Column(
              children: [
                DropdownButtonFormField<GreenhousePlan>(
                  initialValue: _selectedGreenhouse,
                  isExpanded: true,
                  decoration: _input('Saved greenhouse (optional)'),
                  items: [
                    const DropdownMenuItem<GreenhousePlan>(
                      child: Text('Manual entry'),
                    ),
                    ..._greenhousePlans.map(
                      (plan) => DropdownMenuItem(
                        value: plan,
                        child: Text(plan.name, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: busy ? null : _selectGreenhouse,
                ),
                if (_selectedGreenhouse != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    '${_selectedGreenhouse!.lengthMeters.toStringAsFixed(1)} × ${_selectedGreenhouse!.widthMeters.toStringAsFixed(1)} m · ${_selectedGreenhouse!.areaSquareMeters.toStringAsFixed(1)} m²',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Crop: ${_selectedGreenhouse!.activeCrop?.name ?? 'Not recorded'} · Zone: ${_selectedGreenhouse!.location.climateZone.label}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          _section(
            AppLocalizations.of(context).text('farmDetailsTitle'),
            Icons.terrain,
            Colors.brown,
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        key: const Key('yieldLandSize'),
                        controller: _landSizeController,
                        enabled: !busy,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: _input(
                          AppLocalizations.of(context).text('landSize'),
                          _landSizeError,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<LandAreaUnit>(
                        initialValue: _landUnit,
                        decoration: _input('Unit'),
                        items: LandAreaUnit.values
                            .map(
                              (unit) => DropdownMenuItem(
                                value: unit,
                                child: Text(unit.label),
                              ),
                            )
                            .toList(),
                        onChanged: busy
                            ? null
                            : (value) {
                                if (value == null) return;
                                setState(() => _landUnit = value);
                                _invalidatePrediction();
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _seedAmountController,
                  enabled: !busy,
                  decoration: _input(
                    AppLocalizations.of(context).text('seedAmountOptional'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _fertilizerController,
                  enabled: !busy,
                  decoration: _input(
                    AppLocalizations.of(context).text('fertilizerUsedOptional'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _provinceController,
                  enabled: !busy,
                  decoration: _input('Province (optional)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _districtController,
                  enabled: !busy,
                  decoration: _input('District (optional)'),
                ),
                const SizedBox(height: 12),
                _optionalDropdown(
                  'Growing season',
                  _growingSeason,
                  const ['Maha', 'Yala', 'Year-round'],
                  (value) => setState(() => _growingSeason = value ?? ''),
                ),
                const SizedBox(height: 12),
                _optionalDropdown(
                  'Growing medium',
                  _growingMedium,
                  const ['Soil', 'Coco peat', 'Hydroponic', 'Other'],
                  (value) => setState(() => _growingMedium = value ?? ''),
                ),
                const SizedBox(height: 12),
                _optionalDropdown(
                  'Irrigation',
                  _irrigationMethod,
                  const [
                    'Drip irrigation',
                    'Sprinkler',
                    'Manual watering',
                    'Other',
                  ],
                  (value) => setState(() => _irrigationMethod = value ?? ''),
                ),
                const SizedBox(height: 12),
                _optionalDropdown(
                  'Cultivation environment',
                  _cultivationEnvironment,
                  const ['Open field', 'Greenhouse'],
                  (value) =>
                      setState(() => _cultivationEnvironment = value ?? ''),
                ),
                if (_agroClimateZone.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'Greenhouse climate zone: $_agroClimateZone',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const Key('generateYieldPrediction'),
              onPressed: _crops.isEmpty || busy ? null : _generatePrediction,
              icon: busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_graph),
              label: Text(
                busy
                    ? 'Generating prediction…'
                    : AppLocalizations.of(context).text('generatePrediction'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          if (_predictionController.errorMessage != null) ...[
            const SizedBox(height: 16),
            _errorCard(
              _predictionController.errorMessage!,
              () => _predictionController.retry(),
            ),
          ],
          if (_predictionController.result != null) ...[
            const SizedBox(height: 24),
            _buildPredictionResults(_predictionController.result!),
          ],
        ],
      ),
    );
  }

  InputDecoration _input(String label, [String? error]) => InputDecoration(
        labelText: label,
        errorText: error,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  Widget _optionalDropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) =>
      DropdownButtonFormField<String>(
        initialValue: value.isEmpty ? null : value,
        decoration: _input(label),
        hint: const Text('Optional'),
        items: options
            .map(
              (option) => DropdownMenuItem(value: option, child: Text(option)),
            )
            .toList(),
        onChanged: _predictionController.isPredicting
            ? null
            : (next) {
                onChanged(next);
                _invalidatePrediction();
              },
      );

  Widget _errorCard(String message, VoidCallback retry) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(child: Text(message, style: GoogleFonts.poppins())),
            TextButton(onPressed: retry, child: const Text('Retry')),
          ],
        ),
      );

  Widget _buildPredictionResults(YieldPredictionResult result) =>
      Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).text('predictedYield'),
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
              Text(
                '${_formatNumber(result.estimatedYieldMinKg)} – ${_formatNumber(result.estimatedYieldMaxKg)} kg',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_formatNumber(result.yieldPerHectareKg)} kg per hectare',
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Text(
                'AI-generated estimate; not a calibrated measurement.',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _section(
            AppLocalizations.of(context).text('optimalHarvest'),
            Icons.access_time,
            Colors.orange,
            Text(result.optimalHarvestTiming)),
        const SizedBox(height: 16),
        _listSection(AppLocalizations.of(context).text('factorsAffectingYield'),
            Icons.info_outline, Colors.purple, result.factors),
        const SizedBox(height: 16),
        _listSection(AppLocalizations.of(context).text('recommendations'),
            Icons.lightbulb_outline, Colors.orange, result.recommendations),
      ]);

  Widget _listSection(
    String title,
    IconData icon,
    Color color,
    List<String> values,
  ) =>
      _section(
          title,
          icon,
          color,
          Column(
            children: values
                .map(
                  (value) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: color),
                        const SizedBox(width: 12),
                        Expanded(child: Text(value)),
                      ],
                    ),
                  ),
                )
                .toList(),
          ));

  Widget _buildAnalyticsTab() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_crops.isEmpty) {
      return const Center(child: Text('No crop data available.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _crops.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final crop = _crops[index];
        final raw = crop['progressPercentage'];
        final progress =
            raw is num && raw.isFinite ? raw.toDouble().clamp(0, 100) : null;
        return _section(
          crop['name']?.toString() ?? 'Crop',
          Icons.analytics,
          Colors.green,
          progress == null
              ? const Text('Growth progress is not available for this crop.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${progress.toStringAsFixed(0)}%'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress / 100),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildHistoryTab() => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Prediction history will be available after secure prediction storage is introduced.',
            textAlign: TextAlign.center,
          ),
        ),
      );

  Widget _section(String title, IconData icon, Color color, Widget child) =>
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .05),
              blurRadius: 15,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      );

  String _formatNumber(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
  }
}
