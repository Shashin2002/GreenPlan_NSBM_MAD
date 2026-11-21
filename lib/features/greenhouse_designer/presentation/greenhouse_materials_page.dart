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
                  .message('fertilizerInventoryInvalidNumber'),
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

  String _materialText(GreenhousePlanMaterial material, String source) =>
      const {'gi_pipe', 'uv_polythene', 'shade_net', 'drip_emitters'}
              .contains(material.id)
          ? AppLocalizations.of(context).catalogText(source)
          : source;

  @override
  Widget build(BuildContext context) => DesignerWizardPage(
        title: AppLocalizations.of(context).message('uiNewGreenhousePlan'),
        step: 2,
        onBack: widget.onBack,
        footer: DesignerActions(
          onBack: widget.onBack,
          onNext: widget.isSaving ? null : _save,
          label: widget.isSaving
              ? AppLocalizations.of(context).message('uiSaving')
              : AppLocalizations.of(context).message('uiNextSave'),
        ),
        children: [
          DesignerHeading(
            title: AppLocalizations.of(context).message('uiReviewCost13ff8e'),
            subtitle: AppLocalizations.of(context).message(
              'uiReviewYourGreenhousePlanResultsAndEstimatedCostBOM',
            ),
          ),
          const DesignerArtwork(height: 135),
          const SizedBox(height: 14),
          _summaryRow(
            Icons.eco_outlined,
            AppLocalizations.of(context).message('crop'),
            widget.plan.activeCrop?.name ??
                widget.plan.templateId ??
                AppLocalizations.of(context).message('uiNotSelected'),
          ),
          _summaryRow(
            Icons.open_with,
            AppLocalizations.of(context).message('uiDimensions'),
            '${widget.plan.lengthMeters.toStringAsFixed(1)} m × ${widget.plan.widthMeters.toStringAsFixed(1)} m × ${widget.plan.heightMeters.toStringAsFixed(1)} m',
          ),
          _summaryRow(
            Icons.grid_view_outlined,
            AppLocalizations.of(context).message('uiUsableArea'),
            '${(widget.plan.lengthMeters * (widget.plan.widthMeters - widget.plan.aisleWidthMeters)).toStringAsFixed(1)} m²',
          ),
          _summaryRow(
            Icons.layers_outlined,
            AppLocalizations.of(context).message('uiTiers'),
            '${widget.plan.layout.tiers}',
          ),
          _summaryRow(
            Icons.grass,
            AppLocalizations.of(context).message('uiTotalPlants'),
            '${widget.plan.layout.plantCount}',
          ),
          _summaryRow(
            Icons.spa_outlined,
            AppLocalizations.of(context).message('uiSeedRequirement'),
            AppLocalizations.of(context).message('uiNotConfigured'),
          ),
          _summaryRow(
            Icons.timer_outlined,
            AppLocalizations.of(context).message('uiCropCycle'),
            widget.plan.activeCrop == null
                ? AppLocalizations.of(context).message('uiNotStarted')
                : AppLocalizations.of(context).message(
                    'uiDays',
                    {'value0': widget.plan.activeCrop!.durationDays},
                  ),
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
            child: Row(
              children: [
                const Icon(
                  Icons.monetization_on_outlined,
                  color: Color(0xFFE9AD27),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).message('uiEstimatedCostBOM'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  AppLocalizations.of(context).message('uiPricingNeeded'),
                  style: const TextStyle(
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
                AppLocalizations.of(context).message(
                  'uiYourPlanningBudgetRs',
                  {'value0': widget.plan.budgetLkr.toStringAsFixed(0)},
                ),
                style: const TextStyle(fontSize: 12, color: designerGreen),
              ),
            ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              AppLocalizations.of(context).message('uiBillOfMaterialsb1fd14'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              AppLocalizations.of(context)
                  .message('uiReviewQuantitiesAndIrrigationDetails'),
              style: const TextStyle(fontSize: 11),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  AppLocalizations.of(context).message(
                    'uiSupplierUnitPricesAreNeededToCalculateAMonetary',
                  ),
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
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
                    _materialText(material, material.name),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    _materialText(material, material.specification),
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
                  labelText: _materialText(material, material.unit),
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
              AppLocalizations.of(context)
                  .inlineText(widget.plan.irrigationMethod.label),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            if (estimate.isQuantified)
              Text(
                AppLocalizations.of(context).message('uiLateralsMEmitters', {
                  'value0': estimate.lateralCount,
                  'value1': estimate.lateralLengthMeters!.toStringAsFixed(1),
                  'value2': estimate.emitterCount,
                }),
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
