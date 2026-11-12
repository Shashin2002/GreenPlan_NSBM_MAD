import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import 'fertilizer_mixing_timer_page.dart';
import 'fertilizer_ui_components.dart';

/// Session-only preparation checks with no application or inventory action.
class FertilizerMixChecklistPage extends StatefulWidget {
  const FertilizerMixChecklistPage({
    required this.product,
    required this.calculation,
    this.isDevelopmentPreview = false,
    super.key,
  });

  final FertilizerProduct product;
  final FertilizerMixCalculation calculation;
  final bool isDevelopmentPreview;

  @override
  State<FertilizerMixChecklistPage> createState() =>
      _FertilizerMixChecklistPageState();
}

class _FertilizerMixChecklistPageState
    extends State<FertilizerMixChecklistPage> {
  final Set<int> _completedSteps = {};
  final _timerFormKey = GlobalKey<FormState>();
  final _timerDurationController = TextEditingController();
  static const _green = FertilizerUiTheme.primary;
  static const _dark = FertilizerUiTheme.darkGreen;

  String _number(num value) => NumberFormat('#,##0.##').format(value);

  @override
  void dispose() {
    _timerDurationController.dispose();
    super.dispose();
  }

  Future<void> _openGuidedTimer() async {
    if (!(_timerFormKey.currentState?.validate() ?? false)) return;
    final seconds = int.parse(_timerDurationController.text.trim());
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FertilizerMixingTimerPage(
          product: widget.product,
          calculation: widget.calculation,
          secondsPerBatch: seconds,
        ),
      ),
    );
    if (!mounted) return;
  }

  Widget _card(List<Widget> children) => FertilizerSurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            color: _dark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _summaryFacts(List<String> facts) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 400 &&
              MediaQuery.textScalerOf(context).scale(16) <= 22;
          final width =
              columns ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final fact in facts)
                Container(
                  width: width,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    fact,
                    style: const TextStyle(
                      color: _dark,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                ),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final calculation = widget.calculation;
    final l10n = AppLocalizations.of(context);
    final steps = [
      'Read the ${widget.product.displayName} product label and confirm the '
          'entered concentration of '
          '${_number(calculation.parameters.concentrationGramsPerLitre)} g/L '
          'is suitable for your crop and setup.',
      for (var index = 0; index < calculation.batches.length; index++)
        'Batch ${index + 1}: measure '
            '${_number(calculation.batches[index].waterLitres)} L of water and '
            '${_number(calculation.batches[index].fertilizerGrams)} g of '
            '${widget.product.displayName}.',
      'Follow the product label for handling and preparing each batch.',
    ];
    final complete = _completedSteps.length == steps.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).inlineText('Mixing checklist'),
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        backgroundColor: _dark,
        foregroundColor: Colors.white,
        toolbarHeight:
            MediaQuery.textScalerOf(context).scale(16) > 22 ? 128 : 76,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (widget.isDevelopmentPreview)
                  Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text(AppLocalizations.of(context).inlineText(
                        'DEVELOPMENT PREVIEW | no inventory changes')),
                  ),
                _card([
                  _heading('Your mix'),
                  Text(
                    AppLocalizations.of(context).inlineText(
                        'Review your quantities before preparing each batch.'),
                    style: TextStyle(color: Color(0xFF52665A), height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context)
                      .inlineText('Product: ${widget.product.displayName}')),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context).inlineText('Concentration: ') +
                        '${_number(calculation.parameters.concentrationGramsPerLitre)} g/L',
                  ),
                  const SizedBox(height: 16),
                  _summaryFacts([
                    'Total water: ${_number(calculation.waterLitres)} L',
                    'Total fertilizer: ${_number(calculation.fertilizerGrams)} g',
                    'Total batches: ${calculation.totalBatches}',
                    'Additional refills: ${calculation.additionalRefills}',
                  ]),
                ]),
                const SizedBox(height: 20),
                _card([
                  _heading('Preparation checklist'),
                  Text(l10n.text('fertilizerChecklistTimerDescription')),
                  const SizedBox(height: 16),
                  Form(
                    key: _timerFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const Key('mixing-timer-duration-input'),
                          controller: _timerDurationController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText:
                                l10n.text('fertilizerTimerDurationLabel'),
                            helperText:
                                l10n.text('fertilizerTimerDurationHelp'),
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final seconds = int.tryParse(value?.trim() ?? '');
                            if (seconds == null ||
                                seconds < 1 ||
                                seconds > 86400) {
                              return l10n
                                  .text('fertilizerTimerInvalidDuration');
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const Key('open-guided-mixing-timer'),
                          onPressed: _openGuidedTimer,
                          icon: const Icon(Icons.timer_outlined),
                          label: Text(l10n.text('fertilizerMixingTimer')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      AppLocalizations.of(context).inlineText(
                          '${_completedSteps.length} of ${steps.length} steps checked'),
                      key: const Key('checklist-progress'),
                      style: const TextStyle(
                        color: _dark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    value: _completedSteps.length / steps.length,
                    color: _green,
                    backgroundColor: const Color(0xFFE8F5E9),
                    semanticsLabel: 'Preparation progress',
                  ),
                  const SizedBox(height: 12),
                  for (var index = 0; index < steps.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: _completedSteps.contains(index)
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFF7FAF6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: _completedSteps.contains(index)
                                ? _green
                                : const Color(0xFFDDEBDD),
                          ),
                        ),
                        child: CheckboxListTile(
                          key: Key('checklist-step-$index'),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          value: _completedSteps.contains(index),
                          activeColor: _green,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            steps[index],
                            style: const TextStyle(
                              color: Color(0xFF24352A),
                              height: 1.5,
                            ),
                          ),
                          onChanged: (checked) => setState(() {
                            if (checked ?? false) {
                              _completedSteps.add(index);
                            } else {
                              _completedSteps.remove(index);
                            }
                          }),
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: 20),
                Text(
                  AppLocalizations.of(context).inlineText(
                          'Finishing only closes this preparation checklist. It does ') +
                      'not record application, change stock or complete a schedule. '
                          'Going back leaves the checklist unfinished.',
                  style: TextStyle(color: Color(0xFF24352A), height: 1.5),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const Key('finish-mixing-button'),
                  onPressed:
                      complete ? () => Navigator.of(context).pop() : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded),
                  label:
                      Text(AppLocalizations.of(context).inlineText('Finish')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
