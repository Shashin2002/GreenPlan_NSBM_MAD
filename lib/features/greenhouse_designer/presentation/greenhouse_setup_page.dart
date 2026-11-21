import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'designer_style.dart';

class GreenhouseSetupDraft {
  const GreenhouseSetupDraft({
    required this.name,
    required this.lengthMeters,
    required this.widthMeters,
    required this.heightMeters,
    required this.budgetLkr,
    required this.orientation,
    this.aisleWidthMeters = 0,
    this.tiers = 1,
    this.cropName,
  });

  final String name;
  final double lengthMeters;
  final double widthMeters;
  final double heightMeters;
  final double budgetLkr;
  final GreenhouseOrientation orientation;
  final double aisleWidthMeters;
  final int tiers;
  final String? cropName;
}

class GreenhouseSetupPage extends StatefulWidget {
  const GreenhouseSetupPage({
    required this.onContinue,
    required this.onBack,
    this.initialDraft,
    super.key,
  });

  final ValueChanged<GreenhouseSetupDraft> onContinue;
  final VoidCallback onBack;
  final GreenhouseSetupDraft? initialDraft;

  @override
  State<GreenhouseSetupPage> createState() => _GreenhouseSetupPageState();
}

class _GreenhouseSetupPageState extends State<GreenhouseSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _lengthController = TextEditingController();
  final _widthController = TextEditingController();
  final _heightController = TextEditingController();
  final _budgetController = TextEditingController(text: '0');
  final _aisleController = TextEditingController(text: '0.8');
  final _tiersController = TextEditingController(text: '1');
  String? _cropName;
  GreenhouseOrientation _orientation = GreenhouseOrientation.northSouth;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    if (draft == null) {
      _nameController.text = 'Tomato Greenhouse - 12 \u00d7 6 m';
      _lengthController.text = '12.0';
      _widthController.text = '6.0';
      _heightController.text = '3.4';
      _tiersController.text = '2';
      _cropName = 'Tomato';
      return;
    }
    _nameController.text = draft.name;
    _lengthController.text = draft.lengthMeters.toString();
    _widthController.text = draft.widthMeters.toString();
    _heightController.text = draft.heightMeters.toString();
    _budgetController.text = (draft.budgetLkr / 1000).toString();
    _aisleController.text = draft.aisleWidthMeters.toString();
    _tiersController.text = draft.tiers.toString();
    _cropName = draft.cropName;
    _orientation = draft.orientation;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lengthController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _budgetController.dispose();
    _aisleController.dispose();
    _tiersController.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final length = double.tryParse(_lengthController.text.trim());
    final width = double.tryParse(_widthController.text.trim());
    final height = double.tryParse(_heightController.text.trim());
    final budgetThousands = double.tryParse(_budgetController.text.trim());
    final aisle = double.tryParse(_aisleController.text.trim());
    final tiers = int.tryParse(_tiersController.text.trim());
    if (length == null ||
        width == null ||
        height == null ||
        budgetThousands == null ||
        _cropName == null ||
        _nameController.text.trim().isEmpty ||
        _nameController.text.trim().length > 80) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiEnterAValidPlanNameCropAndMeasurements'),
          ),
        ),
      );
      return;
    }
    final error = GreenhousePlanValidator.validateDimensions(
      lengthMeters: length,
      widthMeters: width,
      heightMeters: height,
      budgetThousandsLkr: budgetThousands,
    );
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).catalogText(error)),
        ),
      );
      return;
    }
    if (aisle == null ||
        aisle < 0 ||
        aisle >= width ||
        tiers == null ||
        tiers < 1 ||
        tiers > 20) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)
                .message('uiEnterAValidAisleWidthAndTierCount'),
          ),
        ),
      );
      return;
    }
    widget.onContinue(
      GreenhouseSetupDraft(
        name: _nameController.text.trim(),
        lengthMeters: length,
        widthMeters: width,
        heightMeters: height,
        budgetLkr: budgetThousands * 1000,
        orientation: _orientation,
        aisleWidthMeters: aisle,
        tiers: tiers,
        cropName: _cropName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
        key: _formKey,
        child: DesignerWizardPage(
          title: AppLocalizations.of(context).message('uiNewGreenhousePlan'),
          step: 0,
          onBack: widget.onBack,
          footer: DesignerActions(onBack: widget.onBack, onNext: _continue),
          children: [
            DesignerHeading(
              title: AppLocalizations.of(context).message('uiBasicSetup27c201'),
              subtitle: AppLocalizations.of(context)
                  .message('uiEnterTheKeyDetailsOfYourGreenhousePlanAnd'),
            ),
            DesignerField(
              label: '${_localizedLabel('Plan Name', 'Greenhouse name')} *',
              child: TextFormField(
                key: const Key('plan-name'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.eco_outlined, color: designerGreen),
                  isDense: true,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? AppLocalizations.of(context)
                        .message('uiEnterANameForThisGreenhouse')
                    : value.trim().length > 80
                        ? AppLocalizations.of(context)
                            .message('uiUseCharactersOrFewer')
                        : null,
              ),
            ),
            DesignerField(
              label: '${_localizedLabel('Main Crop', 'Main crop')} *',
              child: DropdownButtonFormField<String>(
                initialValue: _cropName,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.local_florist, color: designerGreen),
                  isDense: true,
                ),
                items: const ['Tomato', 'Cucumber', 'Pepper']
                    .map(
                      (crop) =>
                          DropdownMenuItem(value: crop, child: Text(crop)),
                    )
                    .toList(),
                validator: (value) => value == null
                    ? AppLocalizations.of(context).message('uiSelectACrop')
                    : null,
                onChanged: (value) => setState(() => _cropName = value),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DesignerField(
                    label:
                        AppLocalizations.of(context).message('uiLengthM21b92b'),
                    child: _numberField(
                      controller: _lengthController,
                      fieldKey: 'plan-length',
                      icon: Icons.straighten,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: DesignerField(
                    label:
                        AppLocalizations.of(context).message('uiWidthM59902b'),
                    child: _numberField(
                      controller: _widthController,
                      fieldKey: 'plan-width',
                      icon: Icons.straighten,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DesignerField(
                    label: AppLocalizations.of(context).message('uiHeightM'),
                    child: _numberField(
                      controller: _heightController,
                      fieldKey: 'plan-height',
                      icon: Icons.height,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: DesignerField(
                    label:
                        AppLocalizations.of(context).message('uiAisleWidthM'),
                    child: _numberField(
                      controller: _aisleController,
                      fieldKey: 'plan-aisle',
                      icon: Icons.add_road,
                    ),
                  ),
                ),
              ],
            ),
            FractionallySizedBox(
              widthFactor: .5,
              alignment: Alignment.centerLeft,
              child: DesignerField(
                label: AppLocalizations.of(context).message('uiTiersLevels'),
                child: DropdownButtonFormField<int>(
                  initialValue: int.tryParse(_tiersController.text) ?? 1,
                  decoration: const InputDecoration(
                    prefixIcon:
                        Icon(Icons.layers_outlined, color: designerGreen),
                    isDense: true,
                  ),
                  items: List.generate(
                    20,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text('${i + 1}'),
                    ),
                  ),
                  onChanged: (value) =>
                      setState(() => _tiersController.text = '$value'),
                ),
              ),
            ),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                AppLocalizations.of(context).message('uiAdditionalSettings'),
                style: const TextStyle(fontSize: 13, color: designerGreen),
              ),
              children: [
                DesignerField(
                  label: AppLocalizations.of(context)
                      .message('uiPlanningBudgetThousandsOfLKR'),
                  child: _numberField(
                    controller: _budgetController,
                    fieldKey: 'plan-budget',
                    icon: Icons.payments_outlined,
                  ),
                ),
                DesignerField(
                  label: AppLocalizations.of(context).message('uiOrientation'),
                  child: DropdownButtonFormField<GreenhouseOrientation>(
                    initialValue: _orientation,
                    items: GreenhouseOrientation.values
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(
                              AppLocalizations.of(context)
                                  .inlineText(value.label),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _orientation = value);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  String _localizedLabel(String label, String legacyLabel) {
    final translated = AppLocalizations.of(context).inlineText(legacyLabel);
    return translated == legacyLabel ? label : translated;
  }

  Widget _numberField({
    required TextEditingController controller,
    required String fieldKey,
    required IconData icon,
  }) =>
      TextFormField(
        key: Key(fieldKey),
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
        ],
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: designerGreen, size: 21),
          isDense: true,
        ),
        validator: (value) {
          final parsed = double.tryParse(value?.trim() ?? '');
          return parsed == null || !parsed.isFinite
              ? AppLocalizations.of(context).message('uiEnterANumber')
              : null;
        },
      );
}
