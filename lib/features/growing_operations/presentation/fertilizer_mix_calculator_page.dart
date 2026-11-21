import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

import '../domain/custom_fertilizer.dart';
import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';
import 'fertilizer_mix_checklist_page.dart';
import 'fertilizer_ui_components.dart';
import 'saved_fertilizer_recipes_page.dart';

const _background = Color(0xFFF1F8E9);
const _greenDark = Color(0xFF1B5E20);
const _green = Color(0xFF2E7D32);
const _greenLight = Color(0xFF43A047);
const _greenTint = Color(0xFFE8F5E9);
const _text = Color(0xFF24352A);
const _muted = Color(0xFF52665A);
const _border = Color(0xFFDDEBDD);
const _amber = Color(0xFFFFF5DE);
const _amberText = Color(0xFF795B20);

class FertilizerMixCalculatorPage extends StatefulWidget {
  const FertilizerMixCalculatorPage({
    this.recipeRepository,
    super.key,
    this.initialValues,
    this.initialProduct = FertilizerProduct.npk202020,
    this.isDevelopmentPreview = false,
  });

  final FertilizerRecipeRepository? recipeRepository;
  final FertilizerMixParameters? initialValues;
  final FertilizerProduct initialProduct;
  final bool isDevelopmentPreview;

  @override
  State<FertilizerMixCalculatorPage> createState() =>
      _FertilizerMixCalculatorPageState();
}

class _FertilizerMixCalculatorPageState
    extends State<FertilizerMixCalculatorPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _plantsController;
  late final TextEditingController _waterPerPlantController;
  late final TextEditingController _tankCapacityController;

  late FertilizerProduct _selectedProduct;
  CustomFertilizer? _selectedCustomFertilizer;

  double _concentration = 2;
  bool _showValidation = false;
  bool _isSaving = false;
  bool _sessionActive = true;
  StreamSubscription<String?>? _authSubscription;

  String get _selectedName =>
      _selectedCustomFertilizer?.name ?? _selectedProduct.displayName;

  @override
  void initState() {
    super.initState();

    final repository = widget.recipeRepository;
    if (repository is FertilizerRecipeLibrary) {
      _sessionActive = repository.isCurrentOwner;
      _authSubscription = repository.authChanges.listen((uid) {
        if (uid != repository.ownerUid && mounted) {
          final route = ModalRoute.of(context);
          Navigator.of(context)
              .popUntil((candidate) => candidate == route || candidate.isFirst);
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() {
            _sessionActive = false;
            _plantsController.clear();
            _waterPerPlantController.clear();
            _tankCapacityController.clear();
            _selectedProduct = FertilizerProduct.npk202020;
            _selectedCustomFertilizer = null;
            _concentration = 2;
          });
        }
      });
    }
    final initial = widget.initialValues;

    _plantsController = TextEditingController(
      text: initial?.plantCount.toString() ?? '',
    );

    _waterPerPlantController = TextEditingController(
      text: initial == null ? '' : _inputNumber(initial.waterPerPlantMl),
    );

    _tankCapacityController = TextEditingController(
      text: initial == null ? '' : _inputNumber(initial.tankCapacityLitres),
    );

    _selectedProduct = widget.initialProduct;

    if (initial != null) {
      _concentration = initial.concentrationGramsPerLitre;
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _plantsController.dispose();
    _waterPerPlantController.dispose();
    _tankCapacityController.dispose();
    super.dispose();
  }

  FertilizerMixParameters? get _parameters {
    if (AppLocalizations.of(context).validationText(
              FertilizerMixValidator.plantCount(_plantsController.text),
            ) !=
            null ||
        AppLocalizations.of(context).validationText(
              FertilizerMixValidator.positiveDecimal(
                _waterPerPlantController.text,
                fieldName: 'water per plant',
              ),
            ) !=
            null ||
        AppLocalizations.of(context).validationText(
              FertilizerMixValidator.positiveDecimal(
                _tankCapacityController.text,
                fieldName: 'tank capacity',
              ),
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
    final repository = widget.recipeRepository;
    if (repository == null || _isSaving || !_sessionActive) return;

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
        customFertilizer: _selectedCustomFertilizer,
        parameters: parameters,
        calculation: calculation,
        savedAt: DateTime.now(),
      );

      await repository.save(recipe);

      if (!mounted || !_sessionActive) return;

      _showMessage(
        widget.isDevelopmentPreview
            ? AppLocalizations.of(context)
                .message('uiRecipeSavedInThisDemoSession')
            : AppLocalizations.of(context).message('uiRecipeSavedToCloud'),
      );
    } on Object {
      if (!mounted || !_sessionActive) return;

      _showMessage(
        AppLocalizations.of(context)
            .message('uiCouldNotSaveTheRecipePleaseTryAgain'),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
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
          customFertilizer: _selectedCustomFertilizer,
          calculation: FertilizerMixCalculation.calculate(parameters),
          isDevelopmentPreview: widget.isDevelopmentPreview,
        ),
      ),
    );
  }

  Future<void> _openSavedRecipes() async {
    final library = widget.recipeRepository;
    if (library is! FertilizerRecipeLibrary || !_sessionActive) return;
    final recipe = await Navigator.of(context).push<FertilizerRecipe>(
      MaterialPageRoute<FertilizerRecipe>(
        builder: (_) => SavedFertilizerRecipesPage(library: library),
      ),
    );
    if (!mounted ||
        !_sessionActive ||
        !library.isCurrentOwner ||
        recipe == null) {
      return;
    }
    setState(() {
      _plantsController.text = recipe.parameters.plantCount.toString();
      _waterPerPlantController.text =
          _inputNumber(recipe.parameters.waterPerPlantMl);
      _tankCapacityController.text =
          _inputNumber(recipe.parameters.tankCapacityLitres);
      _selectedProduct = recipe.product;
      _selectedCustomFertilizer = recipe.customFertilizer;
      _concentration = recipe.parameters.concentrationGramsPerLitre;
      _showValidation = false;
    });
  }

  void _showMessage(String message, {bool isError = false}) {
    GreenPlanPopupTheme.showSnackBar(
      context,
      message: message,
      tone:
          isError ? GreenPlanFeedbackTone.error : GreenPlanFeedbackTone.success,
      replaceCurrent: true,
    );
  }

  void _onInputsChanged(String _) {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_sessionActive) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            AppLocalizations.of(context).message('mixCalculator'),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              AppLocalizations.of(context)
                  .message('uiYourAccountChangedReturnToHomeAndOpenThe'),
            ),
          ),
        ),
      );
    }
    final calculation = _calculation;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Form(
                key: _formKey,
                autovalidateMode: _showValidation
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FertilizerPageBanner(
                      title:
                          AppLocalizations.of(context).message('mixCalculator'),
                      subtitle: AppLocalizations.of(context).message(
                        'uiCalculateTheRightFertilizerMixWaterAndBatchesFor',
                      ),
                      icon: Icons.science_outlined,
                    ),
                    if (widget.isDevelopmentPreview) ...[
                      const SizedBox(height: 16),
                      _InfoNote(
                        icon: Icons.science_outlined,
                        text: AppLocalizations.of(context).message(
                          'uiDEVELOPMENTPREVIEWDemoValuesRecipesStayInThisSession',
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildSummaryBanner(calculation),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final largeText =
                            MediaQuery.textScalerOf(context).scale(16) > 22;

                        final useColumns =
                            constraints.maxWidth >= 880 && !largeText;

                        final setupColumn = Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildSetupCard(),
                            const SizedBox(height: 20),
                            _buildFertilizerCard(),
                            const SizedBox(height: 20),
                            _buildRateCard(),
                          ],
                        );

                        final resultColumn = Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildMixResultCard(calculation),
                            const SizedBox(height: 20),
                            _buildMixingSteps(calculation),
                            const SizedBox(height: 20),
                            _WhiteCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _SectionHeading(
                                    icon: Icons.bookmarks_outlined,
                                    title: AppLocalizations.of(context)
                                        .message('uiKeepOrPrepareThisMix'),
                                    subtitle:
                                        AppLocalizations.of(context).message(
                                      'uiSaveYourInputsForNextTimeOrOpenThe',
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  _buildActions(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              AppLocalizations.of(context).message(
                                'uiSavingARecipeOrOpeningTheChecklistDoesNot',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ],
                        );

                        if (!useColumns) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              setupColumn,
                              const SizedBox(height: 20),
                              resultColumn,
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 11,
                              child: setupColumn,
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 10,
                              child: resultColumn,
                            ),
                          ],
                        );
                      },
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

  Widget _buildSummaryBanner(FertilizerMixCalculation? calculation) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_greenDark, _greenLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _greenDark.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.17),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.water_drop_outlined,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)
                      .message('uiPrepareYourFertilizerMix'),
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  calculation == null
                      ? AppLocalizations.of(context).message(
                          'uiEnterYourSetupToCalculateFertilizerWaterAndTank',
                        )
                      : AppLocalizations.of(context)
                          .message('uiGFertilizerInLWater', {
                          'value0': _formatNumber(calculation.fertilizerGrams),
                          'value1': _formatNumber(calculation.waterLitres),
                        }),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context)
                      .message('uiGramsLitresPerPlantDoses'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupCard() {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
            icon: Icons.tune_rounded,
            title: AppLocalizations.of(context).message('uiYourSetup'),
            subtitle: AppLocalizations.of(context)
                .message('uiEnterTheValuesForThisMix'),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final plants = _numberInput(
                key: const Key('plants-input'),
                controller: _plantsController,
                label: AppLocalizations.of(context).message('uiPlants'),
                suffix:
                    AppLocalizations.of(context).message('deepPlantsf17ded'),
                validator: (value) => AppLocalizations.of(context)
                    .validationText(FertilizerMixValidator.plantCount(value)),
                integerOnly: true,
                onChanged: _onInputsChanged,
              );

              final water = _numberInput(
                key: const Key('water-per-plant-input'),
                controller: _waterPerPlantController,
                label: AppLocalizations.of(context).message('uiWaterPerPlant'),
                suffix: 'ml',
                validator: (value) =>
                    AppLocalizations.of(context).validationText(
                  FertilizerMixValidator.positiveDecimal(
                    value,
                    fieldName: AppLocalizations.of(context)
                        .message('uiWaterPerPlant48cc7d'),
                  ),
                ),
                onChanged: _onInputsChanged,
              );

              final largeText = MediaQuery.textScalerOf(context).scale(16) > 22;

              if (constraints.maxWidth < 380 || largeText) {
                return Column(
                  children: [
                    plants,
                    const SizedBox(height: 16),
                    water,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: plants),
                  const SizedBox(width: 16),
                  Expanded(child: water),
                ],
              );
            },
          ),
        ],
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
      cursorColor: _green,
      style: const TextStyle(
        color: _text,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        filled: true,
        fillColor: const Color(0xFFF7FBF4),
        labelStyle: const TextStyle(
          color: _muted,
          fontSize: 13,
        ),
        floatingLabelStyle: const TextStyle(
          color: _greenDark,
          fontSize: 13,
        ),
        suffixStyle: const TextStyle(
          color: _muted,
          fontSize: 12,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _green, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFB3261E)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFB3261E),
            width: 1.6,
          ),
        ),
        errorMaxLines: 3,
      ),
    );
  }

  Widget _buildFertilizerCard() {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
            icon: Icons.eco_outlined,
            title: AppLocalizations.of(context).message('uiChooseFertilizer'),
            subtitle: AppLocalizations.of(context)
                .message('uiSelectTheProductYouArePreparing'),
          ),
          const SizedBox(height: 18),
          for (final product in FertilizerProduct.values) ...[
            _buildProductOption(product),
            if (product != FertilizerProduct.values.last)
              const SizedBox(height: 10),
          ],
          if (widget.recipeRepository is CustomFertilizerLibrary &&
              (widget.recipeRepository as CustomFertilizerLibrary)
                  .isCurrentOwner) ...[
            const SizedBox(height: 10),
            _buildCustomFertilizerSection(
              widget.recipeRepository as CustomFertilizerLibrary,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductOption(FertilizerProduct product) {
    final selected =
        _selectedCustomFertilizer == null && product == _selectedProduct;

    return Semantics(
      key: Key('fertilizer-option-${product.name}'),
      button: true,
      selected: selected,
      label: '${product.displayName}, ${product.description}',
      child: Material(
        color: selected ? _greenTint : const Color(0xFFFAFCF8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? _green : _border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() {
            _selectedProduct = product;
            _selectedCustomFertilizer = null;
          }),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : _greenTint,
                    borderRadius: BorderRadius.circular(12),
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
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.description,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? _green : const Color(0xFF9DAA98),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomFertilizerSection(CustomFertilizerLibrary library) =>
      StreamBuilder<List<CustomFertilizer>>(
        stream: library.watchCustomFertilizers(),
        builder: (context, snapshot) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (snapshot.hasError)
              Text(
                AppLocalizations.of(context)
                    .message('uiCouldNotLoadSavedFertilizersPleaseTryAgain'),
              ),
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData)
              const LinearProgressIndicator(minHeight: 2),
            if (snapshot.hasData && snapshot.data!.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  AppLocalizations.of(context)
                      .message('uiNoCustomFertilizersSavedYet'),
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ),
            for (final fertilizer
                in snapshot.data ?? const <CustomFertilizer>[])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _customFertilizerOption(library, fertilizer),
              ),
            OutlinedButton.icon(
              onPressed:
                  _sessionActive ? () => _editCustomFertilizer(library) : null,
              icon: const Icon(Icons.add_circle_outline),
              label: Text(
                AppLocalizations.of(context).message('uiAddNewFertilizer'),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _greenDark,
                side: const BorderSide(color: _green),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _customFertilizerOption(
    CustomFertilizerLibrary library,
    CustomFertilizer f,
  ) {
    final selected = _selectedCustomFertilizer?.id == f.id;
    return Semantics(
      label: AppLocalizations.of(context).message('uiGramsPerLitre', {
        'value0': f.name,
        'value1': f.description,
        'value2': f.mixingRateGramsPerLitre,
      }),
      child: Material(
        color: selected ? _greenTint : const Color(0xFFFAFCF8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? _green : _border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() {
            _selectedCustomFertilizer = f;
            _concentration = f.mixingRateGramsPerLitre
                .clamp(
                  FertilizerMixCalculation.minimumConcentrationGramsPerLitre,
                  FertilizerMixCalculation.maximumConcentrationGramsPerLitre,
                )
                .toDouble();
          }),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.eco_outlined, color: _green),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _text,
                        ),
                      ),
                      Text(
                        [
                          f.description,
                          if (f.npkComposition.isNotEmpty)
                            'NPK ${f.npkComposition}',
                          if (f.form.isNotEmpty) f.form,
                          AppLocalizations.of(context).message(
                            'deepSavedratevaluegl9a48b2',
                            {'value0': f.mixingRateGramsPerLitre},
                          ),
                        ].where((s) => s.isNotEmpty).join(' · '),
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: _green,
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context)
                      .message('uiEdit', {'value0': f.name}),
                  onPressed: () => _editCustomFertilizer(library, existing: f),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context)
                      .message('uiDelete', {'value0': f.name}),
                  onPressed: () => _deleteCustomFertilizer(library, f),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFB3261E),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _editCustomFertilizer(
    CustomFertilizerLibrary library, {
    CustomFertilizer? existing,
  }) async {
    final form = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.name ?? '');
    final description =
        TextEditingController(text: existing?.description ?? '');
    final npk = TextEditingController(text: existing?.npkComposition ?? '');
    final fertilizerForm = TextEditingController(text: existing?.form ?? '');
    final rate = TextEditingController(
      text: existing?.mixingRateGramsPerLitre.toString() ?? '2',
    );
    try {
      final result = await showDialog<CustomFertilizer>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            existing == null
                ? AppLocalizations.of(context).message('uiAddNewFertilizer')
                : AppLocalizations.of(context).message('uiEditFertilizer'),
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _fertilizerTextField(
                      name,
                      AppLocalizations.of(context).message('uiFertilizerName'),
                      required: true,
                    ),
                    _fertilizerTextField(
                      description,
                      AppLocalizations.of(context).message('description'),
                    ),
                    _fertilizerTextField(
                      npk,
                      AppLocalizations.of(context)
                          .message('uiNPKCompositionOptional'),
                    ),
                    _fertilizerTextField(
                      fertilizerForm,
                      AppLocalizations.of(context)
                          .message('uiFormTypeOptional'),
                    ),
                    _fertilizerTextField(
                      rate,
                      AppLocalizations.of(context)
                          .message('uiUserEnteredMixingRateGL'),
                      required: true,
                      numeric: true,
                      validator: (v) {
                        final n = double.tryParse(v?.trim() ?? '');
                        return n == null ||
                                !n.isFinite ||
                                n <
                                    FertilizerMixCalculation
                                        .minimumConcentrationGramsPerLitre ||
                                n >
                                    FertilizerMixCalculation
                                        .maximumConcentrationGramsPerLitre
                            ? AppLocalizations.of(context)
                                .message('uiEnterARateFromToGLToMatch')
                            : null;
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context).message(
                        'uiThisIsYourEnteredRateNotAnAgriculturalRecommendation',
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppLocalizations.of(context).message('cancel')),
            ),
            FilledButton(
              onPressed: () {
                if (!(form.currentState?.validate() ?? false)) return;
                Navigator.pop(
                  dialogContext,
                  CustomFertilizer(
                    id: existing?.id ?? '',
                    name: name.text.trim(),
                    description: description.text.trim(),
                    npkComposition: npk.text.trim(),
                    form: fertilizerForm.text.trim(),
                    mixingRateGramsPerLitre: double.parse(rate.text.trim()),
                  ),
                );
              },
              child: Text(
                existing == null
                    ? AppLocalizations.of(context).message('uiAddFertilizer')
                    : AppLocalizations.of(context).message('saveChanges'),
              ),
            ),
          ],
        ),
      );
      if (result == null || !mounted) return;
      if (existing == null) {
        await library.createCustomFertilizer(result);
      } else {
        await library.updateCustomFertilizer(result);
      }
      if (mounted)
        _showMessage(
          existing == null
              ? AppLocalizations.of(context).message('uiFertilizerAdded')
              : AppLocalizations.of(context).message('uiFertilizerUpdated'),
        );
    } on Object catch (error) {
      if (mounted)
        _showMessage(
          error is StateError
              ? error.message.toString()
              : AppLocalizations.of(context)
                  .message('uiCouldNotSaveFertilizerPleaseTryAgain'),
          isError: true,
        );
    } finally {
      name.dispose();
      description.dispose();
      npk.dispose();
      fertilizerForm.dispose();
      rate.dispose();
    }
  }

  Widget _fertilizerTextField(
    TextEditingController controller,
    String label, {
    bool required = false,
    bool numeric = false,
    String? Function(String?)? validator,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          keyboardType: numeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          inputFormatters: numeric
              ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
              : null,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          validator: validator ??
              (value) => required && (value?.trim().isEmpty ?? true)
                  ? AppLocalizations.of(context)
                      .message('fertilizerInventoryRequired')
                  : null,
        ),
      );

  Future<void> _deleteCustomFertilizer(
    CustomFertilizerLibrary library,
    CustomFertilizer f,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).message('uiDeleteFertilizer')),
        content: Text(
          AppLocalizations.of(context).message(
            'uiDeleteSavedRecipesWillKeepTheirExistingSnapshot',
            {'value0': f.name},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).message('delete')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await library.deleteCustomFertilizer(f.id);
      if (mounted) {
        if (_selectedCustomFertilizer?.id == f.id)
          setState(() => _selectedCustomFertilizer = null);
        _showMessage(
          AppLocalizations.of(context).message('uiFertilizerDeleted'),
        );
      }
    } on Object {
      if (mounted)
        _showMessage(
          AppLocalizations.of(context)
              .message('uiCouldNotDeleteFertilizerPleaseTryAgain'),
          isError: true,
        );
    }
  }

  IconData _productIcon(FertilizerProduct product) => switch (product) {
        FertilizerProduct.npk202020 => Icons.grass_rounded,
        FertilizerProduct.calciumNitrate => Icons.science_outlined,
        FertilizerProduct.potassiumSulfate => Icons.spa_outlined,
      };

  Widget _buildRateCard() {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
            icon: Icons.speed_rounded,
            title: AppLocalizations.of(context).message('uiMixRate'),
            subtitle: AppLocalizations.of(context)
                .message('uiSlideToAdjustGramsPerLitre'),
          ),
          const SizedBox(height: 20),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                _concentration.toStringAsFixed(1),
                key: const Key('concentration-value'),
                style: GoogleFonts.poppins(
                  color: _greenDark,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              Text(
                AppLocalizations.of(context).inlineText('g/L'),
                style: const TextStyle(
                  color: _muted,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _green,
              inactiveTrackColor: const Color(0xFFDCEBD8),
              thumbColor: _green,
              overlayColor: _green.withValues(alpha: 0.12),
              valueIndicatorColor: _greenDark,
              trackHeight: 5,
            ),
            child: Slider(
              key: const Key('concentration-slider'),
              min: FertilizerMixCalculation.minimumConcentrationGramsPerLitre,
              max: FertilizerMixCalculation.maximumConcentrationGramsPerLitre,
              divisions: 14,
              value: _concentration,
              label: '${_concentration.toStringAsFixed(2)} g/L',
              semanticFormatterCallback: (value) =>
                  AppLocalizations.of(context).message(
                'deepValuegramsperlitred58b5e',
                {'value0': value.toStringAsFixed(2)},
              ),
              onChanged: (value) {
                setState(() => _concentration = value);
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).inlineText('0.5 g/L'),
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).inlineText('4.0 g/L'),
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _InfoNote(
            icon: Icons.info_outline_rounded,
            text: AppLocalizations.of(context)
                .message('uiExampleRangeOnlyThisIsAUserEnteredRate'),
          ),
        ],
      ),
    );
  }

  Widget _buildMixResultCard(FertilizerMixCalculation? calculation) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
            icon: Icons.water_drop_outlined,
            title: AppLocalizations.of(context).message('uiYourMix2a37e3'),
            subtitle: AppLocalizations.of(context)
                .message('uiResultsUpdateWhenAllSetupValuesAreValid'),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final largeText = MediaQuery.textScalerOf(context).scale(16) > 22;

              final twoColumns = constraints.maxWidth >= 340 && !largeText;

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
                      icon: Icons.eco_outlined,
                      label:
                          AppLocalizations.of(context).message('uiFERTILIZER'),
                      value: calculation == null
                          ? '—'
                          : '${_formatNumber(calculation.fertilizerGrams)} g',
                      detail: AppLocalizations.of(context)
                          .message('deepTodissolve8f67b5'),
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _ResultTile(
                      icon: Icons.water_drop_outlined,
                      label: AppLocalizations.of(context).message('uiWATER'),
                      value: calculation == null
                          ? '—'
                          : '${_formatNumber(calculation.waterLitres)} L',
                      detail: AppLocalizations.of(context)
                          .message('deepFortheenteredplants80169c'),
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: _ResultTile(
                      icon: Icons.local_florist_outlined,
                      label: AppLocalizations.of(context).message('uiPERPLANT'),
                      value: calculation == null
                          ? '—'
                          : '${_formatNumber(calculation.solutionMillilitresPerPlant)} ml',
                      detail: AppLocalizations.of(context)
                          .message('deepOfsolution7c36f7'),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          const Divider(height: 1, color: _border),
          const SizedBox(height: 20),
          _numberInput(
            key: const Key('tank-capacity-input'),
            controller: _tankCapacityController,
            label: AppLocalizations.of(context).message('uiTankCapacity'),
            suffix: 'L',
            validator: (value) => AppLocalizations.of(context).validationText(
              FertilizerMixValidator.positiveDecimal(
                value,
                fieldName: AppLocalizations.of(context)
                    .message('uiTankCapacity650cb8'),
              ),
            ),
            onChanged: _onInputsChanged,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _greenTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.sync_rounded,
                  color: _green,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        calculation == null
                            ? AppLocalizations.of(context).message(
                                'uiBatchesAndRefillsAppearWhenValuesAreValid',
                              )
                            : '${_plural(calculation.totalBatches, 'batch')} | '
                                '${_plural(calculation.additionalRefills, 'additional refill')}',
                        key: const Key('batch-summary'),
                        style: const TextStyle(
                          color: _greenDark,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                      if (calculation != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context).message('uiLastBatchL', {
                            'value0': _formatNumber(
                              calculation.batches.last.waterLitres,
                            ),
                          }),
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (calculation == null) ...[
            const SizedBox(height: 14),
            Text(
              AppLocalizations.of(context)
                  .message('uiEnterPositiveValuesAboveToCalculateYourMix'),
              style: const TextStyle(
                color: _muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMixingSteps(FertilizerMixCalculation? calculation) {
    final steps = calculation == null
        ? <String>[
            AppLocalizations.of(context)
                .message('deepReadtheproductlabelandconfirm9ddf28'),
            AppLocalizations.of(context)
                .message('deepMeasurethefertilizerquantityafterentering1c79e3'),
            AppLocalizations.of(context)
                .message('deepFollowtheproductlabelfordissolving3e3d54'),
          ]
        : <String>[
            AppLocalizations.of(context).message(
              'deepReadtheproductlabelandconfirma7b89e',
              {'value0': _concentration.toStringAsFixed(1)},
            ),
            AppLocalizations.of(context)
                .message('deepMeasurevaluegofvaluefollowa3b48e', {
              'value0': _formatNumber(calculation.fertilizerGrams),
              'value1': _selectedName,
            }),
            AppLocalizations.of(context)
                .message('deepPreparevaluelinvaluethe62905a', {
              'value0': _formatNumber(calculation.waterLitres),
              'value1': _plural(calculation.totalBatches, 'batch'),
              'value2': _formatNumber(calculation.batches.last.waterLitres),
            }),
          ];

    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeading(
            icon: Icons.fact_check_outlined,
            title: AppLocalizations.of(context).message('uiStepByStepMixing'),
            subtitle: AppLocalizations.of(context)
                .message('uiReviewYourMixBeforeOpeningTheChecklist'),
          ),
          const SizedBox(height: 20),
          for (var index = 0; index < steps.length; index++) ...[
            _StepRow(
              number: index + 1,
              text: steps[index],
            ),
            if (index != steps.length - 1) const SizedBox(height: 16),
          ],
          const SizedBox(height: 20),
          _InfoNote(
            icon: Icons.schedule_outlined,
            text: AppLocalizations.of(context)
                .message('uiNoIrrigationRunTimeIsEstimatedUseVerifiedEmitter'),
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
          onPressed:
              _isSaving || widget.recipeRepository == null ? null : _saveRecipe,
          icon: _isSaving
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _green,
                  ),
                )
              : const Icon(Icons.bookmark_add_outlined, size: 20),
          label: Text(
            _isSaving
                ? AppLocalizations.of(context).message('uiSaving')
                : AppLocalizations.of(context).message('uiSaveRecipe'),
            textAlign: TextAlign.center,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: _greenDark,
            disabledForegroundColor: const Color(0xFF98A594),
            side: BorderSide(
              color: _isSaving || widget.recipeRepository == null
                  ? _border
                  : _green,
            ),
            backgroundColor: Colors.white,
            minimumSize: const Size(0, 52),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

        final startButton = FilledButton.icon(
          key: const Key('start-mixing-button'),
          onPressed: _isSaving ? null : _startMixing,
          icon: const Icon(Icons.checklist_rounded, size: 21),
          label: Text(
            AppLocalizations.of(context).message('uiStartMixing'),
            textAlign: TextAlign.center,
          ),
          style: FilledButton.styleFrom(
            backgroundColor: _green,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 52),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        );

        final largeText = MediaQuery.textScalerOf(context).scale(16) > 22;

        final stackButtons = constraints.maxWidth < 420 || largeText;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (stackButtons) ...[
              saveButton,
              const SizedBox(height: 12),
              startButton,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: saveButton),
                  const SizedBox(width: 12),
                  Expanded(child: startButton),
                ],
              ),
            if (_isSaving) ...[
              const SizedBox(height: 12),
              Text(
                widget.isDevelopmentPreview
                    ? AppLocalizations.of(context).message('uiSavingRecipe')
                    : AppLocalizations.of(context).message(
                        'uiWaitingForCloudConfirmationIfOfflineFirestoreQueuesThis',
                      ),
                style: const TextStyle(color: _muted, height: 1.5),
              ),
            ],
            if (widget.recipeRepository is FertilizerRecipeLibrary) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('saved-recipes-button'),
                onPressed: _openSavedRecipes,
                icon: const Icon(Icons.bookmarks_outlined),
                label: Text(
                  AppLocalizations.of(context).message('uiSavedRecipes'),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _greenDark,
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ],
            if (widget.recipeRepository == null) ...[
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context).message(
                  'uiRecipeSavingIsUnavailableUntilPersistentStorageIsConfigured',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // Input fields must not contain thousands separators because their
  // values are parsed with double.parse.
  static String _inputNumber(num value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  static String _formatNumber(num value) =>
      NumberFormat('#,##0.##').format(value);

  String _plural(int count, String singular) {
    final l10n = AppLocalizations.of(context);
    if (singular == 'batch') {
      return count == 1
          ? l10n.message('deepCountbatchc5648c', {'count': count})
          : l10n.message('deepCountbatchesa4e363', {'count': count});
    }
    if (singular == 'additional refill') {
      return count == 1
          ? l10n.message('deepCountadditionalrefilla3ccba', {'count': count})
          : l10n.message('deepCountadditionalrefills45f790', {'count': count});
    }
    return '$count $singular${count == 1 ? '' : 's'}';
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B5E20).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _greenTint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: _green,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  color: _text,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 142),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _greenTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFD6E9D0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: _green,
            size: 22,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: _greenDark,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            key: Key(
              'result-${label.toLowerCase().replaceAll(' ', '-')}',
            ),
            style: GoogleFonts.poppins(
              color: _greenDark,
              fontSize: 23,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            style: const TextStyle(
              color: _muted,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.text,
  });

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: _greenTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            AppLocalizations.of(context).inlineText('$number'),
            style: const TextStyle(
              color: _greenDark,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              text,
              style: const TextStyle(
                color: _text,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _amber,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: _amberText,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: _amberText,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
