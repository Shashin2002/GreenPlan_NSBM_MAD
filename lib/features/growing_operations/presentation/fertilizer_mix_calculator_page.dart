import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';
import 'fertilizer_mix_checklist_page.dart';

class FertilizerMixCalculatorPage extends StatefulWidget {
  const FertilizerMixCalculatorPage({
    required this.recipeRepository,
    super.key,
    this.initialValues,
    this.initialProduct = FertilizerProduct.npk202020,
    this.isDevelopmentPreview = false,
  });

  final FertilizerRecipeRepository recipeRepository;
  final FertilizerMixParameters? initialValues;
  final FertilizerProduct initialProduct;
  final bool isDevelopmentPreview;

  @override
  State<FertilizerMixCalculatorPage> createState() =>
      _FertilizerMixCalculatorPageState();
}

class _FertilizerMixCalculatorPageState
    extends State<FertilizerMixCalculatorPage> {
  static const _background = Color(0xFFF1F8E9);
  static const _darkGreen = Color(0xFF1B5E20);
  static const _green = Color(0xFF2E7D32);
  static const _mint = Color(0xFFD7EAD3);
  static const _text = Color(0xFF24352A);
  static const _muted = Color(0xFF65736A);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plantsController;
  late final TextEditingController _waterPerPlantController;
  late final TextEditingController _tankCapacityController;

  late FertilizerProduct _selectedProduct;
  double _concentration = 2;
  bool _showValidation = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialValues;
    _plantsController = TextEditingController(
      text: initial?.plantCount.toString() ?? '',
    );
    _waterPerPlantController = TextEditingController(
      text: initial == null ? '' : _formatNumber(initial.waterPerPlantMl),
    );
    _tankCapacityController = TextEditingController(
      text: initial == null ? '' : _formatNumber(initial.tankCapacityLitres),
    );
    _selectedProduct = widget.initialProduct;
    if (initial != null) {
      _concentration = initial.concentrationGramsPerLitre;
    }
  }

  @override
  void dispose() {
    _plantsController.dispose();
    _waterPerPlantController.dispose();
    _tankCapacityController.dispose();
    super.dispose();
  }

  FertilizerMixParameters? get _parameters {
    if (FertilizerMixValidator.plantCount(_plantsController.text) != null ||
        FertilizerMixValidator.positiveDecimal(
              _waterPerPlantController.text,
              fieldName: 'water per plant',
            ) !=
            null ||
        FertilizerMixValidator.positiveDecimal(
              _tankCapacityController.text,
              fieldName: 'tank capacity',
            ) !=
            null) {
      return null;
    }

    return FertilizerMixParameters(
      plantCount: int.parse(_plantsController.text.trim()),
      waterPerPlantMl: double.parse(_waterPerPlantController.text.trim()),
      concentrationGramsPerLitre: _concentration,
      tankCapacityLitres: double.parse(_tankCapacityController.text.trim()),
    );
  }

  FertilizerMixCalculation? get _calculation {
    final parameters = _parameters;
    if (parameters == null) return null;
    return FertilizerMixCalculation.calculate(parameters);
  }

  Future<void> _saveRecipe() async {
    setState(() => _showValidation = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parameters = _parameters;
    if (parameters == null) return;

    setState(() => _isSaving = true);
    try {
      final calculation = FertilizerMixCalculation.calculate(parameters);
      final recipe = FertilizerRecipe(
        id: 'mix-${DateTime.now().microsecondsSinceEpoch}',
        product: _selectedProduct,
        parameters: parameters,
        calculation: calculation,
        savedAt: DateTime.now(),
      );
      await widget.recipeRepository.save(recipe);
      if (!mounted) return;
      _showMessage(
        widget.isDevelopmentPreview
            ? 'Recipe saved in this demo session.'
            : 'Recipe saved.',
      );
    } on Object {
      if (!mounted) return;
      _showMessage(
        'Could not save the recipe. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _startMixing() async {
    setState(() => _showValidation = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final parameters = _parameters;
    if (parameters == null) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FertilizerMixChecklistPage(
          product: _selectedProduct,
          calculation: FertilizerMixCalculation.calculate(parameters),
          isDevelopmentPreview: widget.isDevelopmentPreview,
        ),
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? const Color(0xFFB3261E) : _darkGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final calculation = _calculation;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
              child: Form(
                key: _formKey,
                autovalidateMode: _showValidation
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    if (widget.isDevelopmentPreview) ...[
                      const _DemoNotice(),
                      const SizedBox(height: 20),
                    ],
                    _buildSectionHeading('Your setup'),
                    const SizedBox(height: 10),
                    _buildSetupCard(),
                    const SizedBox(height: 24),
                    _buildSectionHeading('Choose fertilizer'),
                    const SizedBox(height: 10),
                    _buildFertilizerCard(),
                    const SizedBox(height: 24),
                    _buildRateSection(),
                    const SizedBox(height: 24),
                    _buildMixResultCard(calculation),
                    const SizedBox(height: 24),
                    _buildMixingSteps(calculation),
                    const SizedBox(height: 22),
                    _buildActions(),
                    const SizedBox(height: 12),
                    const Center(
                      child: Text(
                        'Saving a recipe or opening the checklist does not deduct inventory.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: _green.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: const Icon(Icons.eco_rounded, color: Colors.white, size: 30),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mix Calculator',
                style: GoogleFonts.poppins(
                  color: _darkGreen,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Grams, litres & per-plant doses',
                style: TextStyle(color: _muted, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeading(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        color: _darkGreen,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildSetupCard() {
    return _WhiteCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final plants = _numberInput(
            key: const Key('plants-input'),
            controller: _plantsController,
            label: 'Plants',
            suffix: 'plants',
            validator: FertilizerMixValidator.plantCount,
            integerOnly: true,
            onChanged: _onInputsChanged,
          );
          final water = _numberInput(
            key: const Key('water-per-plant-input'),
            controller: _waterPerPlantController,
            label: 'Water per plant',
            suffix: 'ml',
            validator: (value) => FertilizerMixValidator.positiveDecimal(
              value,
              fieldName: 'water per plant',
            ),
            onChanged: _onInputsChanged,
          );
          if (constraints.maxWidth < 350) {
            return Column(
              children: [
                plants,
                const SizedBox(height: 14),
                water,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: plants),
              const SizedBox(width: 14),
              Expanded(child: water),
            ],
          );
        },
      ),
    );
  }

  Widget _numberInput({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String suffix,
    required String? Function(String?) validator,
    required ValueChanged<String> onChanged,
    bool integerOnly = false,
    bool dark = false,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: !integerOnly),
      inputFormatters: [
        if (integerOnly)
          FilteringTextInputFormatter.digitsOnly
        else
          FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
      ],
      validator: validator,
      onChanged: onChanged,
      style: TextStyle(
        color: dark ? Colors.white : _text,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        filled: true,
        fillColor: dark ? Colors.white.withValues(alpha: 0.12) : _background,
        labelStyle: TextStyle(
          color: dark ? Colors.white70 : _muted,
          fontSize: 13,
        ),
        suffixStyle: TextStyle(
          color: dark ? Colors.white70 : _muted,
          fontSize: 12,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: dark ? Colors.white24 : _mint),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: dark ? Colors.white24 : _mint),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: dark ? Colors.white : _green, width: 2),
        ),
        errorMaxLines: 2,
      ),
    );
  }

  Widget _buildFertilizerCard() {
    return _WhiteCard(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        children: FertilizerProduct.values.map((product) {
          final selected = product == _selectedProduct;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Semantics(
              key: Key('fertilizer-option-${product.name}'),
              button: true,
              selected: selected,
              label: '${product.displayName}, ${product.description}',
              child: Material(
                color: selected ? _background : Colors.white,
                borderRadius: BorderRadius.circular(17),
                child: InkWell(
                  borderRadius: BorderRadius.circular(17),
                  onTap: () => setState(() => _selectedProduct = product),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFFE2F0DF)
                                : _background,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            _productIcon(product),
                            color: _green,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.displayName,
                                style: const TextStyle(
                                  color: _text,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                product.description,
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          selected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: selected ? _green : const Color(0xFF9AA69C),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(growable: false),
      ),
    );
  }

  IconData _productIcon(FertilizerProduct product) => switch (product) {
        FertilizerProduct.npk202020 => Icons.grass_rounded,
        FertilizerProduct.calciumNitrate => Icons.science_outlined,
        FertilizerProduct.potassiumSulfate => Icons.spa_outlined,
      };

  Widget _buildRateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: _buildSectionHeading('Mix rate')),
            const Text(
              'Slide to adjust grams per litre',
              style: TextStyle(color: _muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _concentration.toStringAsFixed(1),
                    key: const Key('concentration-value'),
                    style: GoogleFonts.poppins(
                      color: _darkGreen,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 3),
                    child: Text(
                      'g/L',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.tune_rounded, color: _green),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: _green,
                  inactiveTrackColor: const Color(0xFFDCE8D9),
                  thumbColor: _green,
                  overlayColor: _green.withValues(alpha: 0.12),
                  valueIndicatorColor: _darkGreen,
                ),
                child: Slider(
                  key: const Key('concentration-slider'),
                  min: FertilizerMixCalculation
                      .minimumConcentrationGramsPerLitre,
                  max: FertilizerMixCalculation
                      .maximumConcentrationGramsPerLitre,
                  divisions: 14,
                  value: _concentration,
                  label: '${_concentration.toStringAsFixed(2)} g/L',
                  onChanged: (value) => setState(() => _concentration = value),
                ),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '0.5 g/L',
                    style: TextStyle(color: _muted, fontSize: 12),
                  ),
                  Text(
                    '4.0 g/L',
                    style: TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const _InfoNote(
                icon: Icons.info_outline_rounded,
                text: 'Example range only. This is a user-entered rate, not a '
                    'recommendation. Confirm the dose on the product label.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMixResultCard(FertilizerMixCalculation? calculation) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _darkGreen,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: _darkGreen.withValues(alpha: 0.17),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop_outlined, color: Color(0xFFC8E6C9)),
              const SizedBox(width: 9),
              Text(
                'YOUR MIX FOR TODAY',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth >= 340;
              final tileWidth = twoColumns
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: tileWidth,
                    child: _ResultTile(
                      label: 'FERTILIZER',
                      value: calculation == null
                          ? 'â€”'
                          : '${_formatNumber(calculation.fertilizerGrams)} g',
                      detail: 'to dissolve',
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _ResultTile(
                      label: 'WATER',
                      value: calculation == null
                          ? 'â€”'
                          : '${_formatNumber(calculation.waterLitres)} L',
                      detail: 'for the entered plants',
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _ResultTile(
                      label: 'PER PLANT',
                      value: calculation == null
                          ? 'â€”'
                          : '${_formatNumber(calculation.solutionMillilitresPerPlant)} ml',
                      detail: 'of solution',
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _buildTankTile(calculation),
                  ),
                ],
              );
            },
          ),
          if (calculation == null) ...[
            const SizedBox(height: 14),
            const Text(
              'Enter positive values above to calculate your mix.',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTankTile(FertilizerMixCalculation? calculation) {
    return _ResultTile(
      label: 'TANK SIZE',
      value: '',
      detail: '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _numberInput(
            key: const Key('tank-capacity-input'),
            controller: _tankCapacityController,
            label: 'Tank capacity',
            suffix: 'L',
            validator: (value) => FertilizerMixValidator.positiveDecimal(
              value,
              fieldName: 'tank capacity',
            ),
            onChanged: _onInputsChanged,
            dark: true,
          ),
          const SizedBox(height: 8),
          Text(
            calculation == null
                ? 'Batches and refills appear when values are valid.'
                : '${_plural(calculation.totalBatches, 'batch')} | '
                    '${_plural(calculation.additionalRefills, 'additional refill')}',
            key: const Key('batch-summary'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (calculation != null) ...[
            const SizedBox(height: 3),
            Text(
              'Last batch: ${_formatNumber(calculation.batches.last.waterLitres)} L',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMixingSteps(FertilizerMixCalculation? calculation) {
    final steps = calculation == null
        ? const <String>[
            'Read the product label and confirm the user-entered rate for '
                'your crop and setup.',
            'Measure the fertilizer quantity after entering the plant count, '
                'water per plant and tank capacity.',
            'Follow the product label for dissolving and handling the product.',
          ]
        : <String>[
            'Read the product label and confirm ${_concentration.toStringAsFixed(1)} '
                'g/L is suitable for your crop and setup.',
            'Measure ${_formatNumber(calculation.fertilizerGrams)} g of '
                '${_selectedProduct.displayName}; follow the label for dissolving.',
            'Prepare ${_formatNumber(calculation.waterLitres)} L in '
                '${_plural(calculation.totalBatches, 'batch')}. The last batch is '
                '${_formatNumber(calculation.batches.last.waterLitres)} L.',
          ];

    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _background,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.fact_check_outlined, color: _green),
              ),
              const SizedBox(width: 11),
              Expanded(child: _buildSectionHeading('Step-by-step mixing')),
            ],
          ),
          const SizedBox(height: 15),
          for (var index = 0; index < steps.length; index++) ...[
            _StepRow(number: index + 1, text: steps[index]),
            if (index != steps.length - 1) const SizedBox(height: 13),
          ],
          const SizedBox(height: 14),
          const _InfoNote(
            icon: Icons.schedule_outlined,
            text: 'No irrigation run time is estimated. Use verified emitter '
                'flow data and your existing schedule.',
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final saveButton = OutlinedButton.icon(
          key: const Key('save-recipe-button'),
          onPressed: _isSaving ? null : _saveRecipe,
          icon: _isSaving
              ? const SizedBox.square(
                  dimension: 17,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.bookmark_add_outlined),
          label: const Text('Save recipe'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _darkGreen,
            side: const BorderSide(color: _green, width: 1.2),
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
        final startButton = FilledButton.icon(
          key: const Key('start-mixing-button'),
          onPressed: _isSaving ? null : _startMixing,
          icon: const Icon(Icons.checklist_rounded),
          label: const Text('Start mixing'),
          style: FilledButton.styleFrom(
            backgroundColor: _green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );

        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              saveButton,
              const SizedBox(height: 10),
              startButton,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: saveButton),
            const SizedBox(width: 12),
            Expanded(child: startButton),
          ],
        );
      },
    );
  }

  void _onInputsChanged(String _) {
    if (mounted) setState(() {});
  }

  static String _formatNumber(num value) =>
      NumberFormat('#,##0.##').format(value);

  static String _plural(int count, String singular) =>
      '$count $singular${count == 1 ? '' : 's'}';
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE4EFE1)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D1B5E20),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.label,
    required this.value,
    required this.detail,
    this.child,
  });

  final String label;
  final String value;
  final String detail;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 92),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2E7D32),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: child ??
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFC8E6C9),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                key: Key('result-${label.toLowerCase().replaceAll(' ', '-')}'),
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                detail,
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: _mint, shape: BoxShape.circle),
          child: Text(
            '$number',
            style: const TextStyle(
              color: _darkGreen,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              text,
              style: const TextStyle(color: _text, fontSize: 14, height: 1.45),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _amber,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _amberText, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: _amberText,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFE4F1E1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFC8DFC4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.science_outlined, color: _darkGreen, size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'DEVELOPMENT PREVIEW | demo values; recipes stay in this session.',
              style: TextStyle(
                color: _darkGreen,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const _darkGreen = Color(0xFF1B5E20);
const _mint = Color(0xFFD7EAD3);
const _text = Color(0xFF24352A);
const _amber = Color(0xFFFFF4D6);
const _amberText = Color(0xFF76530B);
