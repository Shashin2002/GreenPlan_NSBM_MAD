import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_gebere/features/crop_library/crop_library_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_estimates.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'designer_style.dart';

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
            AppLocalizations.of(context).inlineText('Start $name cycle'),
          ),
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
                    'Planted: ${MaterialLocalizations.of(context).formatMediumDate(plantedAt)}',
                  ),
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
    final rows = int.tryParse(_rowsController.text.trim());
    final columns = int.tryParse(_columnsController.text.trim());
    final tiers = int.tryParse(_tiersController.text.trim());
    final spacing = double.tryParse(_plantSpacingController.text.trim());
    final rowSpacing = double.tryParse(_rowSpacingController.text.trim());
    if (rows == null ||
        columns == null ||
        tiers == null ||
        spacing == null ||
        rowSpacing == null) {
      _showMessage('Enter valid layout counts and spacing.');
      return;
    }
    final layout = GreenhouseLayout(
      rows: rows,
      columns: columns,
      tiers: tiers,
      plantSpacingMeters: spacing,
      rowSpacingMeters: rowSpacing,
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
  Widget build(BuildContext context) => Form(
        key: _formKey,
        child: DesignerWizardPage(
          title: 'Layout & Configuration',
          step: 1,
          onBack: widget.onBack,
          footer: DesignerActions(onBack: widget.onBack, onNext: _continue),
          children: [
            const DesignerHeading(
              title: 'Layout & Configuration',
              subtitle: 'Design the planting layout and growing setup.',
              icon: Icons.dashboard_customize_outlined,
            ),
            Text(
              'Length: ${_plan.lengthMeters.toStringAsFixed(1)} m',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label:
                        'Planting layout: $_plantCount positions across ${_tiersController.text} tiers',
                    child: SizedBox(
                      height: 154,
                      child: CustomPaint(
                        painter: _DesignerLayoutPainter(
                          rows: int.tryParse(_rowsController.text) ?? 0,
                          columns: int.tryParse(_columnsController.text) ?? 0,
                          aisleFraction:
                              _plan.aisleWidthMeters / _plan.widthMeters,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Width:\n${_plan.widthMeters.toStringAsFixed(1)} m',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 8,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 13, color: Color(0xFF67BF21)),
                    SizedBox(width: 5),
                    Text('Plant position', style: TextStyle(fontSize: 11)),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.square,
                      size: 13,
                      color: Color(0xFFE9ECE8),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Aisle (${_plan.aisleWidthMeters} m)',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            _pair(
              DesignerField(
                label: 'Plant Spacing (m)',
                child: _compactField(
                  _plantSpacingController,
                  'layout-spacing',
                  integer: false,
                ),
              ),
              DesignerField(
                label: 'Rows',
                child: _compactField(
                  _rowsController,
                  'layout-rows',
                  integer: true,
                ),
              ),
            ),
            _pair(
              DesignerField(
                label: 'Columns',
                child: _compactField(
                  _columnsController,
                  'layout-columns',
                  integer: true,
                ),
              ),
              DesignerField(
                label: 'Tiers',
                child: _compactField(
                  _tiersController,
                  'layout-tiers',
                  integer: true,
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final irrigation = DesignerField(
                  label: AppLocalizations.of(context)
                      .inlineText('Irrigation method'),
                  child: DropdownButtonFormField<GreenhouseIrrigationMethod>(
                    initialValue: _irrigationMethod,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(
                        Icons.water_drop_outlined,
                        color: Colors.lightBlue,
                        size: 18,
                      ),
                    ),
                    style:
                        const TextStyle(fontSize: 12, color: Color(0xFF17291E)),
                    items: GreenhouseIrrigationMethod.values
                        .map(
                          (method) => DropdownMenuItem(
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
                );
                final system = DesignerField(
                  label:
                      AppLocalizations.of(context).inlineText('Growing system'),
                  child: DropdownButtonFormField<String>(
                    initialValue: _growingSystem,
                    isExpanded: true,
                    decoration: const InputDecoration(isDense: true),
                    style:
                        const TextStyle(fontSize: 12, color: Color(0xFF17291E)),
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
                );
                return constraints.maxWidth < 350
                    ? Column(children: [irrigation, system])
                    : _pair(irrigation, system);
              },
            ),
            Text(
              '$_plantCount total plant positions',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: designerGreen,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Preview shows one tier; large grids are simplified.',
              style: TextStyle(fontSize: 10, color: Colors.black54),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text(
                'Growing details',
                style: TextStyle(fontSize: 13, color: designerGreen),
              ),
              children: [
                DesignerField(
                  label: 'Row spacing (m)',
                  child: _compactField(
                    _rowSpacingController,
                    'layout-row-spacing',
                    integer: false,
                  ),
                ),
                _StructureCard(
                  suggestion: GreenhouseEstimates.structureFor(
                    _plan.location.climateZone,
                  ),
                  orientation: _plan.orientation,
                  plan: _plan,
                ),
                _CropCycleCard(crop: _plan.activeCrop, onSelect: _selectCrop),
                _EstimateSummary(
                  plan: _plan.copyWith(irrigationMethod: _irrigationMethod),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _pair(Widget left, Widget right) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 14),
          Expanded(child: right),
        ],
      );

  Widget _compactField(
    TextEditingController controller,
    String fieldKey, {
    required bool integer,
  }) =>
      TextFormField(
        key: Key(fieldKey),
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: !integer),
        inputFormatters: [
          if (integer)
            FilteringTextInputFormatter.digitsOnly
          else
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}$')),
        ],
        decoration: const InputDecoration(isDense: true),
        onChanged: (_) => setState(() {}),
        validator: (value) {
          final parsed = integer
              ? int.tryParse(value ?? '')
              : double.tryParse(value ?? '');
          return parsed == null || !parsed.isFinite || parsed <= 0
              ? 'Enter a positive number.'
              : null;
        },
      );
}

class _DesignerLayoutPainter extends CustomPainter {
  const _DesignerLayoutPainter({
    required this.rows,
    required this.columns,
    required this.aisleFraction,
  });
  final int rows, columns;
  final double aisleFraction;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(2, 6, size.width - 4, size.height - 12);
    final shape = RRect.fromRectAndRadius(rect, const Radius.circular(4));
    canvas.drawRRect(shape, Paint()..color = const Color(0xFFF4FFE9));
    canvas.drawRRect(
      shape,
      Paint()
        ..color = const Color(0xFF568F45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final aisle =
        (rect.width * aisleFraction.clamp(0, .8)).clamp(0.0, rect.width - 10);
    if (aisle > 0) {
      canvas.drawRect(
        Rect.fromCenter(
          center: rect.center,
          width: aisle,
          height: rect.height - 2,
        ),
        Paint()..color = const Color(0xFFE7EBE5),
      );
    }
    final displayRows = rows.clamp(0, 24),
        displayColumns = columns.clamp(0, 30);
    if (displayRows == 0 || displayColumns == 0) return;
    final growingWidth = rect.width - aisle - 12;
    for (var row = 0; row < displayRows; row++) {
      for (var col = 0; col < displayColumns; col++) {
        var x = rect.left + 6 + (col + .5) * growingWidth / displayColumns;
        if (col >= (displayColumns / 2).ceil()) x += aisle;
        final y = rect.top + 5 + (row + .5) * (rect.height - 10) / displayRows;
        final radius = (growingWidth / displayColumns / 3).clamp(1.5, 5.0);
        final center = Offset(x, y);
        canvas.drawCircle(
          center,
          radius,
          Paint()
            ..shader = const RadialGradient(
              colors: [
                Color(0xFF98E439),
                Color(0xFF3D9D15),
              ],
            ).createShader(Rect.fromCircle(center: center, radius: radius)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DesignerLayoutPainter oldDelegate) =>
      rows != oldDelegate.rows ||
      columns != oldDelegate.columns ||
      aisleFraction != oldDelegate.aisleFraction;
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
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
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
              Text(
                AppLocalizations.of(context)
                    .inlineText('Orientation: ${orientation.label}'),
              ),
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
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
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
                'Budget is the grower-entered amount; no supplier prices or yield forecasts are inferred.',
              ),
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
