import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../domain/custom_fertilizer.dart';
import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import 'fertilizer_mixing_timer_page.dart';
import 'fertilizer_ui_components.dart';

/// Session-only preparation checks with no application or inventory action.
class FertilizerMixChecklistPage extends StatefulWidget {
  const FertilizerMixChecklistPage({
    required this.product,
    required this.calculation,
    this.customFertilizer,
    this.isDevelopmentPreview = false,
    super.key,
  });

  final FertilizerProduct product;
  final FertilizerMixCalculation calculation;
  final CustomFertilizer? customFertilizer;
  String get productName => customFertilizer?.name ?? product.displayName;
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
          customFertilizer: widget.customFertilizer,
          calculation: widget.calculation,
          secondsPerBatch: seconds,
        ),
      ),
    );
    if (!mounted) return;
  }

  Widget _card(List<Widget> children) => Card(
        elevation: 2,
        shadowColor: const Color(0x1B1B5E20),
        margin: EdgeInsets.zero,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFDDEBDD)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );

  Widget _mixSummaryCard(FertilizerMixCalculation calculation) => _card([
        _heading(
          AppLocalizations.of(context).message('uiYourMix'),
          AppLocalizations.of(context)
              .message('uiReviewYourQuantitiesBeforePreparingEachBatch'),
          Icons.science_outlined,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF8E8),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.science_outlined,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)
                      .message('uiProduct', {'value0': widget.productName}),
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF123C20),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FBF5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDDEBDD)),
          ),
          child: Text(
            AppLocalizations.of(context).message('uiConcentrationGL411ea6', {
              'value0':
                  _number(calculation.parameters.concentrationGramsPerLitre),
            }),
            style: const TextStyle(
              color: _dark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _summaryFacts([
          AppLocalizations.of(context).message(
            'uiTotalWaterL',
            {'value0': _number(calculation.waterLitres)},
          ),
          AppLocalizations.of(context).message(
            'uiTotalFertilizerG',
            {'value0': _number(calculation.fertilizerGrams)},
          ),
          AppLocalizations.of(context).message(
            'uiTotalBatchesac1648',
            {'value0': calculation.totalBatches},
          ),
          AppLocalizations.of(context).message(
            'uiAdditionalRefills9d1991',
            {'value0': calculation.additionalRefills},
          ),
        ]),
      ]);

  Widget _timerCard(AppLocalizations l10n) => _card([
        _heading(
          AppLocalizations.of(context).message('uiPreparationTimer'),
          AppLocalizations.of(context)
              .message('uiSetAPerBatchTimerUsingTheProductLabel'),
          Icons.timer_outlined,
        ),
        const SizedBox(height: 18),
        Form(
          key: _timerFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('mixing-timer-duration-input'),
                controller: _timerDurationController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.text('fertilizerTimerDurationLabel'),
                  helperText: l10n.text('fertilizerTimerDurationHelp'),
                  prefixIcon: const Icon(Icons.access_time_rounded),
                  filled: true,
                  fillColor: const Color(0xFFFBFDFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                validator: (value) {
                  final seconds = int.tryParse(value?.trim() ?? '');
                  if (seconds == null || seconds < 1 || seconds > 86400) {
                    return l10n.text('fertilizerTimerInvalidDuration');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const Key('open-guided-mixing-timer'),
                onPressed: _openGuidedTimer,
                icon: const Icon(Icons.timer_outlined),
                label: Text(l10n.text('fertilizerMixingTimer')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _dark,
                  side: const BorderSide(color: _green),
                  minimumSize: const Size(0, 52),
                  shape: const StadiumBorder(),
                ),
              ),
            ],
          ),
        ),
      ]);

  Widget _checklistStep(
    int index,
    String step, {
    required bool showIcon,
    required bool isFinal,
  }) {
    final checked = _completedSteps.contains(index);
    final icon = index == 0
        ? Icons.menu_book_outlined
        : isFinal
            ? Icons.blender_outlined
            : Icons.science_outlined;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: checked ? const Color(0xFFEAF8E8) : const Color(0xFFFAFCFA),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: checked ? _green : const Color(0xFFDCEEE0),
          ),
        ),
        child: CheckboxListTile(
          key: Key('checklist-step-$index'),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          value: checked,
          activeColor: _green,
          controlAffinity: ListTileControlAffinity.leading,
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFBDF4B1),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Color(0xFF075C20),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  step,
                  style: const TextStyle(
                    color: Color(0xFF17251B),
                    height: 1.45,
                  ),
                ),
              ),
              if (showIcon) ...[
                const SizedBox(width: 10),
                Icon(icon, color: const Color(0xFF168A26), size: 28),
              ],
            ],
          ),
          onChanged: (value) => setState(() {
            if (value ?? false) {
              _completedSteps.add(index);
            } else {
              _completedSteps.remove(index);
            }
          }),
        ),
      ),
    );
  }

  Widget _checklistCard(
    List<String> steps, {
    required bool complete,
    required bool wide,
  }) {
    final fraction = _completedSteps.length / steps.length;
    final count = AppLocalizations.of(context).message(
      'uiOfStepsChecked',
      {'value0': _completedSteps.length, 'value1': steps.length},
    );
    return _card([
      if (wide)
        Row(
          children: [
            Expanded(
              child: _heading(
                AppLocalizations.of(context).message('uiPreparationChecklist'),
                AppLocalizations.of(context)
                    .message('uiFollowTheStepsBelowToPrepareYourFertilizerMix'),
                Icons.checklist_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              count,
              style: const TextStyle(
                color: _dark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        )
      else ...[
        _heading(
          AppLocalizations.of(context).message('uiPreparationChecklist'),
          AppLocalizations.of(context)
              .message('uiFollowTheStepsBelowToPrepareYourFertilizerMix'),
          Icons.checklist_rounded,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            count,
            style: const TextStyle(
              color: _dark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: Semantics(
              label:
                  AppLocalizations.of(context).message('uiPreparationProgress'),
              value: '${(fraction * 100).round()}%',
              child: LinearProgressIndicator(
                minHeight: 10,
                borderRadius: BorderRadius.circular(10),
                value: fraction,
                color: const Color(0xFF20B700),
                backgroundColor: const Color(0xFFDDF2E0),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${(fraction * 100).round()}%',
            style: const TextStyle(
              color: Color(0xFF17251B),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      for (var index = 0; index < steps.length; index++)
        _checklistStep(
          index,
          steps[index],
          showIcon: wide,
          isFinal: index == steps.length - 1,
        ),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4D8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFF9B6B00),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context).message(
                  'uiFinishingOnlyClosesThisPreparationChecklistItDoesNot',
                ),
                style: const TextStyle(height: 1.45),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        key: const Key('finish-mixing-button'),
        onPressed: complete ? () => Navigator.of(context).pop() : null,
        style: FilledButton.styleFrom(
          backgroundColor: _green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(16),
          minimumSize: const Size(0, 52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: const Icon(Icons.check_rounded),
        label:
            Text(AppLocalizations.of(context).message('fertilizerTimerDone')),
      ),
    ]);
  }

  Widget _heading(String text, String subtitle, IconData icon) => Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF39D21B),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: Colors.white, size: 29),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF111C15),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF52665A),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      );

  Widget _summaryFacts(List<String> facts) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 400 &&
              MediaQuery.textScalerOf(context).scale(16) <= 22;
          final width =
              columns ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth;
          const icons = [
            Icons.water_drop_outlined,
            Icons.layers_outlined,
            Icons.science_outlined,
            Icons.autorenew_rounded,
          ];
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var index = 0; index < facts.length; index++)
                Container(
                  width: width,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FAF0),
                    border: Border.all(color: const Color(0xFFDCEFE0)),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE1F6E0),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icons[index], color: _green, size: 27),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          facts[index],
                          style: const TextStyle(
                            color: _dark,
                            fontWeight: FontWeight.w700,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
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
      AppLocalizations.of(context)
          .message('deepReadthevalueproductlabelandaf4a3e', {
        'value0': widget.productName,
        'value1': _number(calculation.parameters.concentrationGramsPerLitre),
      }),
      for (var index = 0; index < calculation.batches.length; index++)
        AppLocalizations.of(context)
            .message('deepBatchvaluemeasurevaluelofa74ad9', {
          'value0': index + 1,
          'value1': _number(calculation.batches[index].waterLitres),
          'value2': _number(calculation.batches[index].fertilizerGrams),
          'value3': widget.productName,
        }),
      AppLocalizations.of(context)
          .message('deepFollowtheproductlabelforhandlinge234f3'),
    ];
    final complete = _completedSteps.length == steps.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      body: SafeArea(
        child: Column(
          children: [
            FertilizerPageBanner(
              title: AppLocalizations.of(context).message('uiMixingChecklist'),
              subtitle: AppLocalizations.of(context)
                  .message('uiReviewYourMixSetATimerAndFollowThe'),
              icon: Icons.checklist_rounded,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 1000 &&
                      MediaQuery.textScalerOf(context).scale(16) <= 22;
                  final leftColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.isDevelopmentPreview) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9F3FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            AppLocalizations.of(context).message(
                              'uiDEVELOPMENTPREVIEWNoInventoryChanges',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      _mixSummaryCard(calculation),
                      const SizedBox(height: 20),
                      _timerCard(l10n),
                    ],
                  );
                  final checklist = _checklistCard(
                    steps,
                    complete: complete,
                    wide: wide,
                  );
                  final content = wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 45, child: leftColumn),
                            const SizedBox(width: 20),
                            Expanded(flex: 55, child: checklist),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            leftColumn,
                            const SizedBox(height: 20),
                            checklist,
                          ],
                        );

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1440),
                        child: content,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
