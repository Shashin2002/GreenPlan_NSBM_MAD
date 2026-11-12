import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_gebere/features/crop_library/crop_library_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_estimates.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class GreenhouseDesignPage extends StatefulWidget {
  const GreenhouseDesignPage({
    required this.plan,
    required this.onContinue,
    required this.onBack,
    super.key,
  });

  final GreenhousePlan plan;
  final ValueChanged<GreenhousePlan> onContinue;
  final VoidCallback onBack;

  @override
  State<GreenhouseDesignPage> createState() => _GreenhouseDesignPageState();
}

class _GreenhouseDesignPageState extends State<GreenhouseDesignPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _rowsController;
  late final TextEditingController _columnsController;
  late final TextEditingController _tiersController;
  late final TextEditingController _plantSpacingController;
  late final TextEditingController _rowSpacingController;
  late GreenhouseIrrigationMethod _irrigationMethod;
  late String _growingSystem;
  late GreenhousePlan _plan;

  @override
  void initState() {
    super.initState();
    _plan = widget.plan;
    _rowsController = TextEditingController(text: _plan.layout.rows.toString());
    _columnsController =
        TextEditingController(text: _plan.layout.columns.toString());
    _tiersController =
        TextEditingController(text: _plan.layout.tiers.toString());
    _plantSpacingController = TextEditingController(
      text: _plan.layout.plantSpacingMeters.toString(),
    );
    _rowSpacingController = TextEditingController(
      text: _plan.layout.rowSpacingMeters.toString(),
    );
    _irrigationMethod = _plan.irrigationMethod;
    _growingSystem = _plan.growingSystem;
  }

  @override
  void dispose() {
    _rowsController.dispose();
    _columnsController.dispose();
    _tiersController.dispose();
    _plantSpacingController.dispose();
    _rowSpacingController.dispose();
    super.dispose();
  }

  int get _plantCount {
    final rows = int.tryParse(_rowsController.text) ?? 0;
    final columns = int.tryParse(_columnsController.text) ?? 0;
    final tiers = int.tryParse(_tiersController.text) ?? 0;
    return rows * columns * tiers;
  }

  Future<void> _selectCrop() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CropLibraryPage(onCropSelected: _confirmCropSchedule),
      ),
    );
  }

  Future<void> _confirmCropSchedule(String name, int suggestedDuration) async {
    final durationController =
        TextEditingController(text: suggestedDuration.toString());
    var plantedAt = DateTime.now();
    final selected = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
              AppLocalizations.of(context).inlineText('Start $name cycle')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)
                      .inlineText('Planned duration'),
                  suffixText: 'days',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: plantedAt,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    setDialogState(() => plantedAt = date);
                  }
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  AppLocalizations.of(context).inlineText(
                      'Planted: ${MaterialLocalizations.of(context).formatMediumDate(plantedAt)}'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context).inlineText('Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  Text(AppLocalizations.of(context).inlineText('Start crop')),
            ),
          ],
        ),
      ),
    );
    final duration = int.tryParse(durationController.text.trim());
    durationController.dispose();
    if (selected != true) return;
    if (duration == null || duration < 1 || duration > 1500) {
      _showMessage('Enter a crop duration from 1 to 1500 days.');
      return;
    }

    final now = DateTime.now();
    final previousCrop = _plan.activeCrop;
    final history = [..._plan.cropHistory];
    if (previousCrop != null) {
      history.add(previousCrop.copyWith(endedAt: now));
    }
    final crop = GreenhouseCropCycle(
      name: name,
      plantedAt: plantedAt,
      durationDays: duration,
    );
    setState(() {
      _plan = _plan.copyWith(
        activeCrop: crop,
        cropHistory: history,
        activities: [
          ..._plan.activities,
          GreenhouseActivity(
            id: 'planting_${now.microsecondsSinceEpoch}',
            type: 'planting',
            title: '$name crop cycle started',
            description:
                'Planned duration: $duration days. Planting date was selected by the grower.',
            occurredAt: now,
          ),
        ],
        updatedAt: now,
      );
    });
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final layout = GreenhouseLayout(
      rows: int.parse(_rowsController.text.trim()),
      columns: int.parse(_columnsController.text.trim()),
      tiers: int.parse(_tiersController.text.trim()),
      plantSpacingMeters: double.parse(_plantSpacingController.text.trim()),
      rowSpacingMeters: double.parse(_rowSpacingController.text.trim()),
    );
    final error = GreenhousePlanValidator.validateLayout(layout);
    if (error != null) {
      _showMessage(error);
      return;
    }
    final calculated = GreenhouseEstimates.materialsFor(
      _plan.copyWith(layout: layout, irrigationMethod: _irrigationMethod),
    );
    final currentById = {for (final item in _plan.materials) item.id: item};
    setState(() {
      _plan = _plan.copyWith(
        layout: layout,
        irrigationMethod: _irrigationMethod,
        growingSystem: _growingSystem,
        materials: [
          for (final item in calculated)
            if (currentById[item.id] == null)
              item
            else
              item.copyWith(
                quantity: currentById[item.id]!.quantity,
                selected: currentById[item.id]!.selected,
              ),
        ],
        updatedAt: DateTime.now(),
      );
    });
    widget.onContinue(_plan);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final structure =
        GreenhouseEstimates.structureFor(_plan.location.climateZone);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F1),
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)
            .inlineText('Layout & configuration · 2 of 4')),
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    _plan.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF205F2C),
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Text(
                    AppLocalizations.of(context).inlineText(
                        '${_plan.lengthMeters} m × ${_plan.widthMeters} m × ${_plan.heightMeters} m · ${_plan.areaSquareMeters.toStringAsFixed(1)} m²'),
                  ),
                  const SizedBox(height: 16),
                  _StructureCard(
                    suggestion: structure,
                    orientation: _plan.orientation,
                    plan: _plan,
                  ),
                  const SizedBox(height: 14),
                  _LayoutCard(
                    rowsController: _rowsController,
                    columnsController: _columnsController,
                    tiersController: _tiersController,
                    plantSpacingController: _plantSpacingController,
                    rowSpacingController: _rowSpacingController,
                    plantCount: _plantCount,
                    onChanged: () => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<GreenhouseIrrigationMethod>(
                    initialValue: _irrigationMethod,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)
                          .inlineText('Irrigation method'),
                      border: OutlineInputBorder(),
                    ),
                    items: GreenhouseIrrigationMethod.values
                        .map(
                          (method) =>
                              DropdownMenuItem<GreenhouseIrrigationMethod>(
                            value: method,
                            child: Text(method.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _irrigationMethod = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _growingSystem,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)
                          .inlineText('Growing system'),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      'Pots / Grow Bags',
                      'Raised beds',
                      'Hydroponic channels',
                    ]
                        .map(
                          (system) => DropdownMenuItem(
                            value: system,
                            child: Text(system),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _growingSystem = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  _CropCycleCard(
                    crop: _plan.activeCrop,
                    onSelect: _selectCrop,
                  ),
                  const SizedBox(height: 14),
                  _EstimateSummary(
                    plan: _plan.copyWith(irrigationMethod: _irrigationMethod),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _continue,
                    icon: const Icon(Icons.dashboard_outlined),
                    label: Text(AppLocalizations.of(context)
                        .inlineText('Next: Review & Cost')),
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
  }
}

class _StructureCard extends StatelessWidget {
  const _StructureCard({
    required this.suggestion,
    required this.orientation,
    required this.plan,
  });

  final GreenhouseStructureSuggestion suggestion;
  final GreenhouseOrientation orientation;
  final GreenhousePlan plan;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).inlineText('Structure preview'),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 170,
                child: CustomPaint(
                  painter: _GreenhousePreviewPainter(),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context)
                          .inlineText('${plan.lengthMeters} m'),
                      style: const TextStyle(
                        color: Color(0xFF205F2C),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                suggestion.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF205F2C),
                ),
              ),
              Text(AppLocalizations.of(context)
                  .inlineText('Orientation: ${orientation.label}')),
              Text(suggestion.reason),
              const SizedBox(height: 6),
              Text(
                suggestion.disclaimer,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      );
}

class _GreenhousePreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final frame = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final covering = Paint()
      ..color = const Color(0xFF8FBC8F).withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;
    final left = Offset(size.width * 0.2, size.height * 0.76);
    final right = Offset(size.width * 0.78, size.height * 0.76);
    final rear = Offset(size.width * 0.64, size.height * 0.32);
    final front = Offset(size.width * 0.36, size.height * 0.32);
    final roof = Path()
      ..moveTo(left.dx, left.dy)
      ..lineTo(front.dx, front.dy)
      ..lineTo(rear.dx, rear.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas
      ..drawPath(roof, covering)
      ..drawPath(roof, frame)
      ..drawLine(left, front, frame)
      ..drawLine(right, rear, frame)
      ..drawLine(Offset(left.dx, size.height * 0.48), left, frame)
      ..drawLine(Offset(right.dx, size.height * 0.48), right, frame)
      ..drawLine(
        Offset(front.dx, front.dy),
        Offset(front.dx, size.height * 0.48),
        frame,
      )
      ..drawLine(
        Offset(rear.dx, rear.dy),
        Offset(rear.dx, size.height * 0.48),
        frame,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LayoutCard extends StatelessWidget {
  const _LayoutCard({
    required this.rowsController,
    required this.columnsController,
    required this.tiersController,
    required this.plantSpacingController,
    required this.rowSpacingController,
    required this.plantCount,
    required this.onChanged,
  });

  final TextEditingController rowsController;
  final TextEditingController columnsController;
  final TextEditingController tiersController;
  final TextEditingController plantSpacingController;
  final TextEditingController rowSpacingController;
  final int plantCount;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).inlineText('Planting layout'),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              const SizedBox(height: 4),
              Text(
                AppLocalizations.of(context).inlineText(
                    'Starter values are placeholders. Review and change every count and spacing value before saving.'),
                style: TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _layoutField(
                      rowsController,
                      'Rows',
                      integer: true,
                      onChanged: onChanged,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _layoutField(
                      columnsController,
                      'Plants / row',
                      integer: true,
                      onChanged: onChanged,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _layoutField(
                      tiersController,
                      'Tiers',
                      integer: true,
                      onChanged: onChanged,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _layoutField(
                      plantSpacingController,
                      'Plant spacing (m)',
                      integer: false,
                      onChanged: onChanged,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _layoutField(
                      rowSpacingController,
                      'Row spacing (m)',
                      integer: false,
                      onChanged: onChanged,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)
                    .inlineText('Configured planting positions: $plantCount'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF205F2C),
                ),
              ),
              const SizedBox(height: 12),
              _PlantingLayoutPreview(
                rows: int.tryParse(rowsController.text) ?? 0,
                columns: int.tryParse(columnsController.text) ?? 0,
                tiers: int.tryParse(tiersController.text) ?? 0,
              ),
            ],
          ),
        ),
      );

  Widget _layoutField(
    TextEditingController controller,
    String label, {
    required bool integer,
    required VoidCallback onChanged,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: !integer),
        inputFormatters: [
          if (integer)
            FilteringTextInputFormatter.digitsOnly
          else
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}$')),
        ],
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        validator: (value) {
          final parsed = integer
              ? int.tryParse(value ?? '')
              : double.tryParse(value ?? '');
          if (parsed == null) return 'Required';
          if (parsed <= 0) return 'Must be > 0';
          return null;
        },
      );
}

class _PlantingLayoutPreview extends StatelessWidget {
  const _PlantingLayoutPreview({
    required this.rows,
    required this.columns,
    required this.tiers,
  });

  final int rows;
  final int columns;
  final int tiers;

  @override
  Widget build(BuildContext context) {
    final safeRows = rows.clamp(0, 20);
    final safeColumns = columns.clamp(0, 20);
    final safeTiers = tiers.clamp(0, 5);
    if (safeRows == 0 || safeColumns == 0 || safeTiers == 0) {
      return SizedBox(
        height: 56,
        child: Center(
            child: Text(AppLocalizations.of(context)
                .inlineText('Enter layout counts to preview positions.'))),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var tier = 0; tier < safeTiers; tier++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (var row = 0; row < safeRows; row++)
                  for (var column = 0; column < safeColumns; column++)
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF66A867),
                        shape: BoxShape.circle,
                      ),
                    ),
              ],
            ),
          ),
        Text(
          AppLocalizations.of(context).inlineText(
              'Visual preview capped at 20 rows × 20 positions × 5 tiers.'),
          style: TextStyle(fontSize: 11, color: Colors.black54),
        ),
      ],
    );
  }
}

class _CropCycleCard extends StatelessWidget {
  const _CropCycleCard({
    required this.crop,
    required this.onSelect,
  });

  final GreenhouseCropCycle? crop;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE4EFE1),
            child: Icon(Icons.grass, color: Color(0xFF2E7D32)),
          ),
          title: Text(crop?.name ?? 'No active crop'),
          subtitle: Text(
            crop == null
                ? 'Select a crop and enter its dates.'
                : 'Planted ${MaterialLocalizations.of(context).formatMediumDate(crop!.plantedAt)} · ${crop!.durationDays} days',
          ),
          trailing: TextButton(
            onPressed: onSelect,
            child: Text(crop == null ? 'Select crop' : 'Change'),
          ),
        ),
      );
}

class _EstimateSummary extends StatelessWidget {
  const _EstimateSummary({required this.plan});

  final GreenhousePlan plan;

  @override
  Widget build(BuildContext context) {
    final irrigation = GreenhouseEstimates.irrigationFor(plan);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).inlineText('Planning assumptions'),
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(
              irrigation.isQuantified
                  ? '${irrigation.lateralCount} laterals · ${irrigation.lateralLengthMeters!.toStringAsFixed(1)} m total · ${irrigation.emitterCount} emitters'
                  : '${irrigation.method.label}: no equipment count estimated',
            ),
            const SizedBox(height: 4),
            Text(
              irrigation.assumptions,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context).inlineText(
                  'Budget is the grower-entered amount; no supplier prices or yield forecasts are inferred.'),
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
