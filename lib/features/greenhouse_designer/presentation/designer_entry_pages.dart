import 'package:flutter/material.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_setup_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class DesignerTemplatesPage extends StatelessWidget {
  const DesignerTemplatesPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF2F8F2),
        appBar: AppBar(
            backgroundColor: const Color(0xFF005C22),
            foregroundColor: Colors.white,
            title: Text(AppLocalizations.of(context).inlineText('Templates'))),
        body: ListView(padding: const EdgeInsets.all(18), children: [
          Wrap(spacing: 8, children: [
            Chip(label: Text(AppLocalizations.of(context).inlineText('All'))),
            Chip(
                label: Text(
                    AppLocalizations.of(context).inlineText('Vegetables'))),
            Chip(
                label: Text(
                    AppLocalizations.of(context).inlineText('Leafy Greens'))),
            Chip(label: Text(AppLocalizations.of(context).inlineText('Fruits')))
          ]),
          const SizedBox(height: 14),
          for (final template in _templates) _TemplateCard(template: template),
        ]),
      );
}

class _Template {
  const _Template(this.name, this.dimensions, this.description);
  final String name;
  final (double, double) dimensions;
  final String description;
}

const _templates = [
  _Template('Tomato (Standard)', (12, 6),
      'Configurable starting point for protected tomato production.'),
  _Template('Cucumber (Standard)', (15, 6),
      'Configurable starting point for cucumber cultivation.'),
  _Template('Pepper (Standard)', (10, 5),
      'Configurable starting point for pepper cultivation.')
];

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template});
  final _Template template;
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(
                height: 80,
                child: Center(
                    child: Icon(Icons.agriculture,
                        size: 60, color: Color(0xFF00941F)))),
            Text(template.name,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            Text(AppLocalizations.of(context).inlineText(
                '${template.dimensions.$1} × ${template.dimensions.$2} m')),
            Text(template.description),
            const SizedBox(height: 10),
            OutlinedButton.icon(
                onPressed: () => Navigator.pop(
                    context,
                    GreenhouseSetupDraft(
                        name: '${template.name.split(' ').first} greenhouse',
                        lengthMeters: template.dimensions.$1,
                        widthMeters: template.dimensions.$2,
                        heightMeters: 3.4,
                        budgetLkr: 0,
                        orientation: GreenhouseOrientation.northSouth)),
                icon: const Icon(Icons.arrow_forward),
                label: Text(
                    AppLocalizations.of(context).inlineText('Use Template')))
          ])));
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
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: Text(AppLocalizations.of(context)
              .inlineText('Plan from Measurement'))),
      body: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            const Icon(Icons.straighten, size: 90, color: Color(0xFF00941F)),
            Text(AppLocalizations.of(context).inlineText('Enter Measurements'),
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            for (final item in [
              (controller: _length, label: 'Length (m)'),
              (controller: _width, label: 'Width (m)'),
              (controller: _height, label: 'Available Height (m)')
            ])
              Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextFormField(
                      controller: item.controller,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                          labelText: item.label,
                          border: const OutlineInputBorder()),
                      validator: _positive)),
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
                          orientation: GreenhouseOrientation.northSouth));
                },
                child: Text(AppLocalizations.of(context)
                    .inlineText('Generate Editable Plan')))
          ])));
}
