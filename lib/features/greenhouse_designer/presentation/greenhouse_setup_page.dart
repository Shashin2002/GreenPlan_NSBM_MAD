import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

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
  final _budgetController = TextEditingController();
  final _aisleController = TextEditingController(text: '0.8');
  final _tiersController = TextEditingController(text: '1');
  String? _cropName;
  GreenhouseOrientation _orientation = GreenhouseOrientation.northSouth;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    if (draft == null) return;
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
    final length = double.parse(_lengthController.text.trim());
    final width = double.parse(_widthController.text.trim());
    final height = double.parse(_heightController.text.trim());
    final budgetThousands = double.parse(_budgetController.text.trim());
    final aisle = double.tryParse(_aisleController.text.trim());
    final tiers = int.tryParse(_tiersController.text.trim());
    final error = GreenhousePlanValidator.validateDimensions(
      lengthMeters: length,
      widthMeters: width,
      heightMeters: height,
      budgetThousandsLkr: budgetThousands,
    );
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (aisle == null ||
        aisle < 0 ||
        aisle >= width ||
        tiers == null ||
        tiers < 1 ||
        tiers > 20) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)
              .inlineText('Enter a valid aisle width and tier count.'))));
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
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF4F8F1),
        appBar: AppBar(
          title: Text(
              AppLocalizations.of(context).inlineText('Basic setup · 1 of 4')),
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
                    const _StepHeading(
                      icon: Icons.straighten,
                      title: 'Set up your greenhouse',
                      subtitle:
                          'Enter your planned dimensions and budget. Estimates are planning aids, not construction specifications.',
                    ),
                    const SizedBox(height: 22),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .inlineText('Greenhouse name'),
                        hintText: AppLocalizations.of(context)
                            .inlineText('e.g. North field greenhouse'),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a name for this greenhouse.';
                        }
                        if (value.trim().length > 80) {
                          return 'Use 80 characters or fewer.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _numberField(
                            controller: _lengthController,
                            label: 'Length',
                            suffix: 'm',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _numberField(
                            controller: _widthController,
                            label: 'Width',
                            suffix: 'm',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _numberField(
                      controller: _heightController,
                      label: 'Overall height',
                      suffix: 'm',
                    ),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                          child: _numberField(
                              controller: _aisleController,
                              label: 'Aisle width',
                              suffix: 'm')),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _numberField(
                              controller: _tiersController,
                              label: 'Tiers',
                              suffix: 'levels')),
                    ]),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _cropName,
                      decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .inlineText('Main crop'),
                          border: OutlineInputBorder()),
                      items: const ['Tomato', 'Cucumber', 'Pepper']
                          .map(
                            (crop) => DropdownMenuItem(
                              value: crop,
                              child: Text(crop),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => _cropName = value),
                    ),
                    const SizedBox(height: 14),
                    _numberField(
                      controller: _budgetController,
                      label: 'Budget',
                      suffix: 'k Rs',
                      helperText: AppLocalizations.of(context)
                          .inlineText('Budget is entered in thousands of LKR.'),
                    ),
                    const SizedBox(height: 18),
                    DropdownButtonFormField<GreenhouseOrientation>(
                      initialValue: _orientation,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .inlineText('Orientation'),
                        border: OutlineInputBorder(),
                      ),
                      items: GreenhouseOrientation.values
                          .map(
                            (orientation) =>
                                DropdownMenuItem<GreenhouseOrientation>(
                              value: orientation,
                              child: Text(orientation.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _orientation = value);
                        }
                      },
                    ),
                    const SizedBox(height: 26),
                    FilledButton.icon(
                      onPressed: _continue,
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(AppLocalizations.of(context)
                          .inlineText('Continue to farm location')),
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

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String suffix,
    String? helperText,
  }) =>
      TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
        ],
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          helperText: helperText,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final parsed = double.tryParse(value?.trim() ?? '');
          if (parsed == null || !parsed.isFinite) return 'Enter a number.';
          return null;
        },
      );
}

class _StepHeading extends StatelessWidget {
  const _StepHeading({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFDCEED8),
            foregroundColor: const Color(0xFF205F2C),
            child: Icon(icon),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF205F2C),
                      ),
                ),
                const SizedBox(height: 5),
                Text(subtitle),
              ],
            ),
          ),
        ],
      );
}
