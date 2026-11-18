import 'package:flutter/material.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_setup_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import 'designer_style.dart';

class DesignerTemplatesPage extends StatefulWidget {
  const DesignerTemplatesPage({super.key});
  @override
  State<DesignerTemplatesPage> createState() => _DesignerTemplatesPageState();
}

class _DesignerTemplatesPageState extends State<DesignerTemplatesPage> {
  String _category = 'All';
  @override
  Widget build(BuildContext context) => DesignerTheme(
        child: Builder(
          builder: (context) => Scaffold(
            backgroundColor: const Color(0xFFF2F8F2),
            appBar: AppBar(
              backgroundColor: const Color(0xFF005C22),
              foregroundColor: Colors.white,
              title: Text(AppLocalizations.of(context).inlineText('Templates')),
            ),
            body: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in [
                        'All',
                        'Vegetables',
                        'Leafy Greens',
                        'Fruits',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              AppLocalizations.of(context).inlineText(category),
                            ),
                            selected: _category == category,
                            selectedColor: const Color(0xFFDDF6CE),
                            onSelected: (_) =>
                                setState(() => _category = category),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_category == 'Leafy Greens' || _category == 'Fruits')
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'More templates coming soon.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 14),
                for (final template
                    in (_category == 'All' || _category == 'Vegetables'
                        ? _templates
                        : <_Template>[]))
                  _TemplateCard(template: template),
              ],
            ),
          ),
        ),
      );
}

class _Template {
  const _Template(this.name, this.dimensions, this.description);
  final String name;
  final (double, double) dimensions;
  final String description;
}

const _templates = [
  _Template(
    'Tomato (Standard)',
    (12, 6),
    'Configurable starting point for protected tomato production.',
  ),
  _Template(
    'Cucumber (Standard)',
    (15, 6),
    'Configurable starting point for cucumber cultivation.',
  ),
  _Template(
    'Pepper (Standard)',
    (10, 5),
    'Configurable starting point for pepper cultivation.',
  ),
];

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template});
  final _Template template;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DesignerArtwork(height: 110),
              const SizedBox(height: 12),
              Text(
                template.name,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              Text(
                AppLocalizations.of(context).inlineText(
                  '${template.dimensions.$1} × ${template.dimensions.$2} m',
                ),
              ),
              Text(template.description),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(
                  context,
                  GreenhouseSetupDraft(
                    name: '${template.name.split(' ').first} greenhouse',
                    cropName: template.name.split(' ').first,
                    lengthMeters: template.dimensions.$1,
                    widthMeters: template.dimensions.$2,
                    heightMeters: 3.4,
                    budgetLkr: 0,
                    orientation: GreenhouseOrientation.northSouth,
                  ),
                ),
                icon: const Icon(Icons.arrow_forward),
                label: Text(
                  AppLocalizations.of(context).inlineText('Use Template'),
                ),
              ),
            ],
          ),
        ),
      );
}

class MeasurementPlanPage extends StatefulWidget {
  const MeasurementPlanPage({super.key});
  @override
  State<MeasurementPlanPage> createState() => _MeasurementPlanPageState();
}

class _MeasurementPlanPageState extends State<MeasurementPlanPage> {
  final _form = GlobalKey<FormState>();
  final _length = TextEditingController();
  final _width = TextEditingController();
  final _height = TextEditingController();
  String? _positive(String? value) {
    final number = double.tryParse(value ?? '');
    return number != null && number > 0
        ? null
        : 'Enter a positive measurement.';
  }

  @override
  void dispose() {
    _length.dispose();
    _width.dispose();
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DesignerTheme(
        child: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text(
                AppLocalizations.of(context)
                    .inlineText('Plan from Measurement'),
              ),
            ),
            body: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Row(
                    children: [
                      Icon(Icons.location_on, size: 36, color: designerGreen),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your Land or Existing Structure',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Enter the actual measurements of your land or current greenhouse.',
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)
                        .inlineText('Enter Measurements'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  for (final item in [
                    (controller: _length, label: 'Length (m)'),
                    (controller: _width, label: 'Width (m)'),
                    (controller: _height, label: 'Available Height (m)'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: TextFormField(
                        controller: item.controller,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: item.label,
                          border: const OutlineInputBorder(),
                        ),
                        validator: _positive,
                      ),
                    ),
                  const SizedBox(height: 24),
                  Container(
                    height: 130,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDFAE6),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFAFD69E)),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '?  Width  ?',
                          style: TextStyle(
                            color: designerGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(
                          Icons.crop_landscape,
                          size: 64,
                          color: designerGreen,
                        ),
                        Text(
                          'Length',
                          style: TextStyle(
                            color: designerGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tip: Measure the usable growing area inside the structure or land boundary.',
                    style: TextStyle(color: Color(0xFF526658)),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      if (!_form.currentState!.validate()) return;
                      Navigator.pop(
                        context,
                        GreenhouseSetupDraft(
                          name: 'Measured greenhouse',
                          lengthMeters: double.parse(_length.text),
                          widthMeters: double.parse(_width.text),
                          heightMeters: double.parse(_height.text),
                          budgetLkr: 0,
                          orientation: GreenhouseOrientation.northSouth,
                        ),
                      );
                    },
                    child: Text(
                      AppLocalizations.of(context)
                          .inlineText('Generate Editable Plan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
