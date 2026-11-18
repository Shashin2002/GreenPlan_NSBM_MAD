import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_estimates.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'designer_style.dart';

class GreenhouseMaterialsPage extends StatefulWidget {
  const GreenhouseMaterialsPage({
    required this.plan,
    required this.onSave,
    required this.onBack,
    this.isSaving = false,
    super.key,
  });

  final GreenhousePlan plan;
  final ValueChanged<GreenhousePlan> onSave;
  final VoidCallback onBack;
  final bool isSaving;

  @override
  State<GreenhouseMaterialsPage> createState() =>
      _GreenhouseMaterialsPageState();
}

class _GreenhouseMaterialsPageState extends State<GreenhouseMaterialsPage> {
  late List<GreenhousePlanMaterial> _materials;
  late final Map<String, TextEditingController> _quantityControllers;

  @override
  void initState() {
    super.initState();
    final calculated = GreenhouseEstimates.materialsFor(widget.plan);
    final savedById = {for (final item in widget.plan.materials) item.id: item};
    _materials = [
      for (final item in calculated) savedById[item.id] ?? item,
    ];
    _quantityControllers = {
      for (final material in _materials)
        material.id: TextEditingController(
          text: _formatQuantity(material.quantity),
        ),
    };
  }

  @override
  void dispose() {
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _save() {
    final updated = <GreenhousePlanMaterial>[];
    for (final material in _materials) {
      final quantity =
          double.tryParse(_quantityControllers[material.id]!.text.trim());
      if (quantity == null || !quantity.isFinite || quantity < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .inlineText('Enter a valid non-negative quantity.'),
            ),
          ),
        );
        return;
      }
      updated.add(material.copyWith(quantity: quantity));
    }
    widget.onSave(
      widget.plan.copyWith(
        materials: updated,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DesignerWizardPage(
        title: 'New Greenhouse Plan',
        step: 2,
        onBack: widget.onBack,
        footer: DesignerActions(
          onBack: widget.onBack,
          onNext: widget.isSaving ? null : _save,
          label: widget.isSaving ? 'Saving...' : 'Next: Save',
        ),
        children: [
          const DesignerHeading(
            title: 'Review & Cost',
            subtitle:
                'Review your greenhouse plan, results and estimated cost (BOM).',
          ),
          const DesignerArtwork(height: 135),
          const SizedBox(height: 14),
          _summaryRow(
            Icons.eco_outlined,
            'Crop',
            widget.plan.activeCrop?.name ??
                widget.plan.templateId ??
                'Not selected',
          ),
          _summaryRow(
            Icons.open_with,
            'Dimensions',
            '${widget.plan.lengthMeters.toStringAsFixed(1)} m × ${widget.plan.widthMeters.toStringAsFixed(1)} m × ${widget.plan.heightMeters.toStringAsFixed(1)} m',
          ),
          _summaryRow(
            Icons.grid_view_outlined,
            'Usable Area',
            '${(widget.plan.lengthMeters * (widget.plan.widthMeters - widget.plan.aisleWidthMeters)).toStringAsFixed(1)} m²',
          ),
          _summaryRow(
            Icons.layers_outlined,
            'Tiers',
            '${widget.plan.layout.tiers}',
          ),
          _summaryRow(
            Icons.grass,
            'Total Plants',
            '${widget.plan.layout.plantCount}',
          ),
          _summaryRow(Icons.spa_outlined, 'Seed Requirement', 'Not configured'),
          _summaryRow(
            Icons.timer_outlined,
            'Crop Cycle',
            widget.plan.activeCrop == null
                ? 'Not started'
                : '${widget.plan.activeCrop!.durationDays} days',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF1FFD8), Color(0xFFDEFFC2)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.monetization_on_outlined, color: Color(0xFFE9AD27)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Estimated Cost (BOM)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'Pricing needed',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: designerGreen,
                  ),
                ),
              ],
            ),
          ),
          if (widget.plan.budgetLkr > 0)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Your planning budget: Rs. ${widget.plan.budgetLkr.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 12, color: designerGreen),
              ),
            ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text(
              'Bill of materials',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Review quantities and irrigation details',
              style: TextStyle(fontSize: 11),
            ),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Supplier unit prices are needed to calculate a monetary estimate.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ),
              for (var index = 0; index < _materials.length; index++)
                _materialCard(index),
              _irrigationEstimate(),
            ],
          ),
        ],
      );

  Widget _summaryRow(IconData icon, String label, String value) => Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFF0F3EF))),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: designerGreen),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _materialCard(int index) {
    final material = _materials[index];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Checkbox(
              value: material.selected,
              onChanged: (selected) {
                if (selected == null) return;
                setState(() {
                  _materials[index] = material.copyWith(selected: selected);
                });
              },
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    material.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    material.specification,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 84,
              child: TextField(
                controller: _quantityControllers[material.id],
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}$')),
                ],
                decoration: InputDecoration(
                  labelText: material.unit,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _irrigationEstimate() {
    final estimate = GreenhouseEstimates.irrigationFor(widget.plan);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.plan.irrigationMethod.label,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            if (estimate.isQuantified)
              Text(
                AppLocalizations.of(context).inlineText(
                  '${estimate.lateralCount} laterals · ${estimate.lateralLengthMeters!.toStringAsFixed(1)} m · ${estimate.emitterCount} emitters',
                ),
              ),
            Text(
              estimate.assumptions,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  String _formatQuantity(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : '$value';
}
