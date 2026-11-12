import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_estimates.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class GreenhouseMaterialsPage extends StatefulWidget {
  const GreenhouseMaterialsPage({
    required this.plan,
    required this.onSave,
    required this.onBack,
    super.key,
  });

  final GreenhousePlan plan;
  final ValueChanged<GreenhousePlan> onSave;
  final VoidCallback onBack;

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
              content: Text(AppLocalizations.of(context)
                  .inlineText('Enter a valid non-negative quantity.'))),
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
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF4F8F1),
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)
              .inlineText('Review & cost · 3 of 4')),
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
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.plan.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF205F2C),
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context).inlineText(
                        'Review the calculated BOM quantities before saving. Supplier unit prices are not configured, so the plan does not invent a monetary BOM cost.'),
                  ),
                  const SizedBox(height: 16),
                  _planSummary(),
                  const SizedBox(height: 14),
                  for (var index = 0; index < _materials.length; index++)
                    _materialCard(index),
                  const SizedBox(height: 14),
                  _irrigationEstimate(),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                        AppLocalizations.of(context).inlineText('Save plan')),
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
      );

  Widget _planSummary() => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).inlineText('Plan summary'),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
              const SizedBox(height: 10),
              _summaryRow(
                'Crop',
                widget.plan.activeCrop?.name ??
                    widget.plan.templateId ??
                    'Not selected',
              ),
              _summaryRow(
                'Dimensions',
                '${widget.plan.lengthMeters.toStringAsFixed(1)} × ${widget.plan.widthMeters.toStringAsFixed(1)} × ${widget.plan.heightMeters.toStringAsFixed(1)} m',
              ),
              _summaryRow(
                'Usable area',
                '${widget.plan.areaSquareMeters.toStringAsFixed(1)} m²',
              ),
              _summaryRow('Aisle width', '${widget.plan.aisleWidthMeters} m'),
              _summaryRow('Tiers', '${widget.plan.layout.tiers}'),
              _summaryRow(
                'Planting positions',
                '${widget.plan.layout.plantCount}',
              ),
              _summaryRow(
                'Planning budget',
                'Rs. ${widget.plan.budgetLkr.toStringAsFixed(0)} (not BOM cost)',
              ),
            ],
          ),
        ),
      );

  Widget _summaryRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w700),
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
                    '${estimate.lateralCount} laterals · ${estimate.lateralLengthMeters!.toStringAsFixed(1)} m · ${estimate.emitterCount} emitters'),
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
