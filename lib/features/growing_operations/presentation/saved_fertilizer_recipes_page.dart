import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';
import 'fertilizer_mix_calculator_page.dart';
import 'fertilizer_ui_components.dart';

enum _RecipeFilter { all, pending, confirmed }

class SavedFertilizerRecipesPage extends StatefulWidget {
  const SavedFertilizerRecipesPage({required this.library, super.key});
  final FertilizerRecipeLibrary library;

  @override
  State<SavedFertilizerRecipesPage> createState() => _SavedRecipesState();
}

class _SavedRecipesState extends State<SavedFertilizerRecipesPage> {
  StreamSubscription<String?>? _authSubscription;
  Stream<FertilizerRecipeListing>? _listing;
  bool _active = true;
  DialogRoute<bool>? _confirmationRoute;
  String? _confirming;
  final _submitting = <String>{};
  final _searchController = TextEditingController();
  String _searchQuery = '';
  _RecipeFilter _filter = _RecipeFilter.all;

  bool get _canAct => mounted && _active && widget.library.isCurrentOwner;

  @override
  void initState() {
    super.initState();
    _active = widget.library.isCurrentOwner;
    if (_active) _load();
    _authSubscription = widget.library.authChanges.listen((uid) {
      if (uid != widget.library.ownerUid && mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        setState(() {
          _active = false;
          _listing = null;
          _submitting.clear();
        });
        final dialog = _confirmationRoute;
        if (dialog != null && dialog.isActive) {
          dialog.navigator?.removeRoute(dialog);
        }
      }
    });
  }

  Future<void> _confirmDeletion(FertilizerRecipe recipe) async {
    if (!_canAct || _confirming != null || _submitting.contains(recipe.id)) {
      return;
    }
    setState(() => _confirming = recipe.id);
    var decisionMade = false;
    final dialog = DialogRoute<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(
          AppLocalizations.of(context)
              .message('uiDeleteThisRecipeThisCannotBeUndone'),
        ),
        content: Text(
          AppLocalizations.of(context).message('uiPlantsMlPerPlantGLLTank', {
            'value0': recipe.displayName,
            'value1': recipe.parameters.plantCount,
            'value2': NumberFormat('#,##0.##')
                .format(recipe.parameters.waterPerPlantMl),
            'value3': recipe.parameters.concentrationGramsPerLitre,
            'value4': NumberFormat('#,##0.##')
                .format(recipe.parameters.tankCapacityLitres),
            'value5': recipe.hasPendingWrites
                ? AppLocalizations.of(context)
                    .catalogText('Save pending cloud confirmation')
                : AppLocalizations.of(context).message('uiSaved', {
                    'value0': DateFormat.yMMMd(
                      Localizations.localeOf(context).languageCode,
                    ).add_jm().format(recipe.savedAt.toLocal()),
                  }),
          }),
        ),
        actions: [
          TextButton(
            key: const Key('cancel-delete-recipe'),
            autofocus: true,
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFF1B5E20)),
            onPressed: () {
              if (decisionMade) return;
              decisionMade = true;
              Navigator.of(dialogContext).pop(false);
            },
            child: Text(AppLocalizations.of(context).message('cancel')),
          ),
          FilledButton(
            key: const Key('confirm-delete-recipe'),
            style: FilledButton.styleFrom(
              backgroundColor: GreenPlanPopupTheme.destructiveSurface,
              foregroundColor: GreenPlanPopupTheme.error,
            ),
            onPressed: () {
              if (decisionMade) return;
              decisionMade = true;
              Navigator.of(dialogContext).pop(_canAct);
            },
            child: Text(AppLocalizations.of(context).message('delete')),
          ),
        ],
      ),
    );
    _confirmationRoute = dialog;
    final confirmed = await Navigator.of(context).push(dialog);
    if (identical(_confirmationRoute, dialog)) _confirmationRoute = null;
    if (!mounted) return;
    setState(() => _confirming = null);
    if (confirmed != true || !_canAct) return;

    setState(() => _submitting.add(recipe.id));
    try {
      await widget.library.delete(recipe);
      if (!mounted || !_canAct) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).message(
              'uiRecipeDeletedFromCloud',
              {'value0': recipe.displayName},
            ),
          ),
        ),
      );
    } on Object {
      if (!mounted || !_canAct) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).message(
              'uiCouldNotDeleteRecipe',
              {'value0': recipe.displayName},
            ),
          ),
          action: SnackBarAction(
            label: AppLocalizations.of(context).message('retry'),
            onPressed: () => _confirmDeletion(recipe),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting.remove(recipe.id));
    }
  }

  bool _isDeleting(FertilizerRecipe recipe, FertilizerRecipeListing listing) =>
      _submitting.contains(recipe.id) ||
      listing.deletions[recipe.id] == FertilizerRecipeDeletionState.pending;

  void _load() {
    // Turn synchronous account/permission errors into the same retryable UI.
    _listing = Stream<FertilizerRecipeListing>.multi((controller) {
      StreamSubscription<FertilizerRecipeListing>? subscription;
      try {
        subscription = widget.library.watch().listen(
              controller.add,
              onError: controller.addError,
              onDone: controller.close,
            );
      } on Object catch (error, stack) {
        controller
          ..addError(error, stack)
          ..close();
      }
      controller.onCancel = () => subscription?.cancel();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _createRecipe() async {
    if (!_canAct) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FertilizerMixCalculatorPage(
          recipeRepository: widget.library,
        ),
      ),
    );
  }

  bool _matchesSearch(FertilizerRecipe recipe) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return true;
    return [
      recipe.displayName,
      recipe.displayDescription,
      '${recipe.parameters.plantCount}',
      '${recipe.parameters.waterPerPlantMl}',
      '${recipe.parameters.concentrationGramsPerLitre}',
      '${recipe.parameters.tankCapacityLitres}',
    ].join(' ').toLowerCase().contains(query);
  }

  bool _matchesFilter(FertilizerRecipe recipe) => switch (_filter) {
        _RecipeFilter.all => true,
        _RecipeFilter.pending => recipe.hasPendingWrites,
        _RecipeFilter.confirmed => !recipe.hasPendingWrites,
      };

  Widget _toolbar() => LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760 &&
              MediaQuery.textScalerOf(context).scale(16) <= 22;
          final search = Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('recipe-search-input'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText:
                        AppLocalizations.of(context).message('uiSearchRecipes'),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            tooltip: AppLocalizations.of(context)
                                .message('clearSearch'),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 17,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: Color(0xFFD1E5D7)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: Color(0xFFD1E5D7)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              PopupMenuButton<_RecipeFilter>(
                key: const Key('recipe-filter-button'),
                tooltip:
                    AppLocalizations.of(context).message('uiFilterRecipes'),
                initialValue: _filter,
                onSelected: (value) => setState(() => _filter = value),
                icon: const Icon(Icons.tune_rounded),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _RecipeFilter.all,
                    child: Text(
                      AppLocalizations.of(context).message('uiAllRecipes'),
                    ),
                  ),
                  PopupMenuItem(
                    value: _RecipeFilter.pending,
                    child: Text(
                      AppLocalizations.of(context)
                          .message('uiPendingConfirmation'),
                    ),
                  ),
                  PopupMenuItem(
                    value: _RecipeFilter.confirmed,
                    child: Text(
                      AppLocalizations.of(context).message('uiCloudConfirmed'),
                    ),
                  ),
                ],
              ),
            ],
          );
          final create = FilledButton.icon(
            key: const Key('create-new-recipe-button'),
            onPressed: _canAct ? _createRecipe : null,
            icon: const Icon(Icons.add_rounded),
            label:
                Text(AppLocalizations.of(context).message('uiCreateNewRecipe')),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF078B08),
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: const StadiumBorder(),
            ),
          );
          if (wide) {
            return Row(
              children: [
                Expanded(child: search),
                const SizedBox(width: 20),
                create,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              search,
              const SizedBox(height: 12),
              Align(alignment: Alignment.centerRight, child: create),
            ],
          );
        },
      );

  Widget _fact(IconData icon, String value) => Padding(
        padding: const EdgeInsets.only(right: 18, bottom: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF087C20), size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                value,
                style: const TextStyle(color: Color(0xFF425565)),
              ),
            ),
          ],
        ),
      );

  Widget _recipeInfo(FertilizerRecipe recipe) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            recipe.displayName,
            style: GoogleFonts.poppins(
              color: const Color(0xFF06482B),
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFE4F8E3),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
              child: Text(
                recipe.displayDescription,
                style: const TextStyle(
                  color: Color(0xFF075C20),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            children: [
              _fact(
                Icons.spa_outlined,
                AppLocalizations.of(context).message('uiPlants83183f', {
                  'value0': NumberFormat('#,##0')
                      .format(recipe.parameters.plantCount),
                }),
              ),
              _fact(
                Icons.science_outlined,
                AppLocalizations.of(context).message('uiMlPlant', {
                  'value0': NumberFormat('#,##0.##')
                      .format(recipe.parameters.waterPerPlantMl),
                }),
              ),
              _fact(
                Icons.water_drop_outlined,
                '${NumberFormat('#,##0.##').format(recipe.parameters.concentrationGramsPerLitre)} g/L',
              ),
              _fact(
                Icons.inventory_2_outlined,
                AppLocalizations.of(context).message('uiLTank', {
                  'value0': NumberFormat('#,##0.##')
                      .format(recipe.parameters.tankCapacityLitres),
                }),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                color: Color(0xFF596B78),
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  recipe.hasPendingWrites
                      ? AppLocalizations.of(context)
                          .message('uiPendingCloudConfirmation')
                      : AppLocalizations.of(context).message('uiSaved', {
                          'value0': DateFormat.yMMMd(
                            Localizations.localeOf(context).languageCode,
                          ).add_jm().format(recipe.savedAt.toLocal()),
                        }),
                  style: const TextStyle(color: Color(0xFF526575)),
                ),
              ),
            ],
          ),
        ],
      );

  Widget _recipeCard(
    FertilizerRecipe recipe,
    FertilizerRecipeListing listing,
  ) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final textScale = MediaQuery.textScalerOf(context).scale(16);
          final desktop = constraints.maxWidth >= 940 && textScale <= 22;
          final stackedActions = constraints.maxWidth < 520 || textScale > 22;
          final deleting = _isDeleting(recipe, listing);
          final illustration = Container(
            width: desktop ? 180 : 76,
            height: desktop ? 180 : 76,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFFE0F5D9), Color(0xFFBDECB1)],
              ),
            ),
            child: Icon(
              Icons.eco_rounded,
              color: const Color(0xFF168A26),
              size: desktop ? 72 : 42,
            ),
          );
          final reopen = OutlinedButton.icon(
            key: Key('reopen-${recipe.id}'),
            onPressed: deleting || !_canAct
                ? null
                : () => Navigator.of(context).pop(recipe),
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(AppLocalizations.of(context).message('uiReopenRecipe')),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF096323),
              side: const BorderSide(color: Color(0xFF087C20)),
              minimumSize: const Size(0, 48),
              shape: const StadiumBorder(),
            ),
          );
          final delete = OutlinedButton.icon(
            key: Key('delete-${recipe.id}'),
            onPressed: deleting || _confirming != null || !_canAct
                ? null
                : () => _confirmDeletion(recipe),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(
              listing.deletions[recipe.id] ==
                      FertilizerRecipeDeletionState.failed
                  ? AppLocalizations.of(context).message('uiRetryDelete')
                  : AppLocalizations.of(context).message('uiDeleteRecipe'),
              semanticsLabel: AppLocalizations.of(context)
                  .message('uiDeleteRecipeForPlants', {
                'value0': recipe.displayName,
                'value1': recipe.parameters.plantCount,
              }),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFCE2118),
              side: const BorderSide(color: Color(0xFFFF3931)),
              minimumSize: const Size(0, 48),
              shape: const StadiumBorder(),
            ),
          );
          final actionColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (deleting) ...[
                LinearProgressIndicator(
                  key: Key('deleting-${recipe.id}'),
                  color: const Color(0xFF2E7D32),
                  semanticsLabel: AppLocalizations.of(context).message(
                    'uiDeletingRecipe',
                    {'value0': recipe.displayName},
                  ),
                ),
                const SizedBox(height: 6),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    AppLocalizations.of(context).message(
                      'uiDeletionPendingCloudConfirmationIfOfflineItWillWait',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (listing.deletions[recipe.id] ==
                  FertilizerRecipeDeletionState.failed)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      AppLocalizations.of(context).message(
                        'uiDeletionWasNotConfirmedYourRecipeIsStillShown',
                      ),
                      style: const TextStyle(color: Color(0xFFB3261E)),
                    ),
                  ),
                ),
              if (desktop) ...[
                reopen,
                const SizedBox(height: 10),
                delete,
              ] else if (stackedActions) ...[
                SizedBox(width: double.infinity, child: reopen),
                const SizedBox(height: 8),
                SizedBox(width: double.infinity, child: delete),
              ] else
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    SizedBox(width: 210, child: reopen),
                    SizedBox(width: 210, child: delete),
                  ],
                ),
            ],
          );

          return Card(
            margin: EdgeInsets.zero,
            elevation: 3,
            shadowColor: const Color(0x1F1B5E20),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: Color(0xFFE1EEE4)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: desktop
                  ? Row(
                      children: [
                        illustration,
                        const SizedBox(width: 28),
                        Expanded(child: _recipeInfo(recipe)),
                        Container(
                          width: 1,
                          height: 160,
                          margin: const EdgeInsets.symmetric(horizontal: 24),
                          color: const Color(0xFFD2E2D6),
                        ),
                        SizedBox(width: 220, child: actionColumn),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            illustration,
                            const SizedBox(width: 14),
                            Expanded(child: _recipeInfo(recipe)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        actionColumn,
                      ],
                    ),
            ),
          );
        },
      );

  Widget _emptyState(String title, String message) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 52),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: Color(0xFFE2F6DE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bookmark_outline_rounded,
                size: 40,
                color: Color(0xFF168A26),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: const Color(0xFF16452B),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF526575)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF1F8E9),
        body: SafeArea(
          child: Column(
            children: [
              FertilizerPageBanner(
                title: AppLocalizations.of(context).message('uiSavedRecipes'),
                subtitle: AppLocalizations.of(context).message(
                  'uiYourSavedFertilizerMixRecipesReopenToUseAdjust',
                ),
                icon: Icons.bookmark_outline_rounded,
              ),
              Expanded(
                child: !_active || !widget.library.isCurrentOwner
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            AppLocalizations.of(context).message(
                              'uiYourAccountChangedReturnToHomeAndOpenThe',
                            ),
                          ),
                        ),
                      )
                    : StreamBuilder<FertilizerRecipeListing>(
                        key: ValueKey(_listing),
                        stream: _listing,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Center(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context).message(
                                        'uiCouldNotLoadRecipesCheckYourConnectionAndTry',
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    FilledButton(
                                      onPressed: () => setState(_load),
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF2E7D32),
                                        foregroundColor: Colors.white,
                                        minimumSize: const Size(0, 48),
                                      ),
                                      child: Text(
                                        AppLocalizations.of(context)
                                            .message('retry'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          if (!snapshot.hasData) {
                            return Center(
                              child: CircularProgressIndicator(
                                semanticsLabel: AppLocalizations.of(context)
                                    .message('uiLoadingRecipes'),
                              ),
                            );
                          }
                          final listing = snapshot.data!;
                          final recipes = listing.recipes
                              .where(_matchesSearch)
                              .where(_matchesFilter)
                              .toList(growable: false);
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1120),
                              child: ListView(
                                padding:
                                    const EdgeInsets.fromLTRB(24, 28, 24, 40),
                                children: [
                                  _toolbar(),
                                  const SizedBox(height: 26),
                                  Text(
                                    listing.isFromCache
                                        ? AppLocalizations.of(context).message(
                                            'uiShowingCachedRecipesThisListMayBeIncompleteUntil',
                                          )
                                        : AppLocalizations.of(context).message(
                                            'uiRecipesFromYourAccountReopenToReviewOrAdjust',
                                          ),
                                    style: const TextStyle(
                                      color: Color(0xFF425A47),
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  if (recipes.isEmpty)
                                    _emptyState(
                                      listing.recipes.isEmpty &&
                                              _searchQuery.isEmpty &&
                                              _filter == _RecipeFilter.all
                                          ? (listing.isFromCache
                                              ? AppLocalizations.of(context)
                                                  .message(
                                                  'uiNoCachedRecipesAvailable',
                                                )
                                              : AppLocalizations.of(context)
                                                  .message(
                                                  'uiNoSavedRecipesYet',
                                                ))
                                          : AppLocalizations.of(context)
                                              .message(
                                              'uiNoRecipesMatchYourSearch',
                                            ),
                                      listing.recipes.isEmpty &&
                                              _searchQuery.isEmpty &&
                                              _filter == _RecipeFilter.all
                                          ? AppLocalizations.of(context)
                                              .message(
                                              'uiSaveAMixFromTheCalculatorToFindIt',
                                            )
                                          : AppLocalizations.of(context)
                                              .message(
                                              'uiTryAnotherSearchOrFilterToSeeMoreRecipes',
                                            ),
                                    ),
                                  for (final recipe in recipes) ...[
                                    _recipeCard(recipe, listing),
                                    const SizedBox(height: 20),
                                  ],
                                ],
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
