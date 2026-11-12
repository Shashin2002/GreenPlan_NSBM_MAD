import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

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
        title: Text(AppLocalizations.of(context)
            .inlineText('Delete this recipe? This cannot be undone.')),
        content: Text(AppLocalizations.of(context)
                .inlineText('${recipe.product.displayName}\n') +
            '${recipe.parameters.plantCount} plants, '
                '${NumberFormat('#,##0.##').format(recipe.parameters.waterPerPlantMl)} ml per plant\n'
                '${recipe.parameters.concentrationGramsPerLitre} g/L, '
                '${NumberFormat('#,##0.##').format(recipe.parameters.tankCapacityLitres)} L tank\n'
                '${recipe.hasPendingWrites ? 'Save pending cloud confirmation' : 'Saved ${DateFormat.yMMMd().add_jm().format(recipe.savedAt.toLocal())}'}'),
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
            child: Text(AppLocalizations.of(context).inlineText('Cancel')),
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
            child: Text(AppLocalizations.of(context).inlineText('Delete')),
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
          content: Text(AppLocalizations.of(context).inlineText(
              '${recipe.product.displayName} recipe deleted from cloud.')),
        ),
      );
    } on Object {
      if (!mounted || !_canAct) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).inlineText(
              'Could not delete ${recipe.product.displayName} recipe.')),
          action: SnackBarAction(
            label: 'Retry',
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF1F8E9),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          toolbarHeight:
              MediaQuery.textScalerOf(context).scale(16) > 22 ? 128 : 76,
          title: Text(
            AppLocalizations.of(context).inlineText('Saved recipes'),
            style:
                GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ),
        body: !_active || !widget.library.isCurrentOwner
            ? Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    AppLocalizations.of(context).inlineText(
                        'Your account changed. Return to Home and open the calculator again.'),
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
                              AppLocalizations.of(context).inlineText(
                                  'Could not load recipes. Check your connection and try again.'),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () => setState(_load),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 48),
                              ),
                              child: Text(AppLocalizations.of(context)
                                  .inlineText('Retry')),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: 'Loading recipes',
                      ),
                    );
                  }
                  final listing = snapshot.data!;
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            listing.isFromCache
                                ? 'Showing cached recipes. This list may be incomplete until you reconnect.'
                                : 'Recipes from your account. Reopen to review or adjust the mix.',
                            style: const TextStyle(
                              color: Color(0xFF425A47),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (listing.recipes.isEmpty) ...[
                            const Icon(
                              Icons.bookmarks_outlined,
                              size: 48,
                              color: Color(0xFF2E7D32),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              listing.isFromCache
                                  ? 'No cached recipes available.'
                                  : 'No saved recipes yet.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(context).inlineText(
                                  'Save a recipe from the calculator to find it here.'),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          for (final recipe in listing.recipes)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Card(
                                margin: EdgeInsets.zero,
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  side: const BorderSide(
                                    color: Color(0xFFDDEBDD),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        recipe.product.displayName,
                                        style: GoogleFonts.poppins(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(
                                            0xFF1B5E20,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(AppLocalizations.of(context).inlineText(
                                              '${recipe.parameters.plantCount} plants · ') +
                                          '${NumberFormat('#,##0.##').format(recipe.parameters.waterPerPlantMl)} ml per plant'),
                                      Text(AppLocalizations.of(context).inlineText(
                                              '${recipe.parameters.concentrationGramsPerLitre} g/L · ') +
                                          '${NumberFormat('#,##0.##').format(recipe.parameters.tankCapacityLitres)} L tank'),
                                      const SizedBox(height: 12),
                                      Text(
                                        recipe.hasPendingWrites
                                            ? 'Pending cloud confirmation'
                                            : 'Saved ${DateFormat.yMMMd().add_jm().format(recipe.savedAt.toLocal())}',
                                        style: const TextStyle(
                                          color: Color(
                                            0xFF425A47,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      OutlinedButton.icon(
                                        key: Key(
                                          'reopen-${recipe.id}',
                                        ),
                                        onPressed: _isDeleting(recipe, listing)
                                            ? null
                                            : () {
                                                if (widget
                                                    .library.isCurrentOwner) {
                                                  Navigator.of(context)
                                                      .pop(recipe);
                                                }
                                              },
                                        icon: const Icon(
                                          Icons.open_in_new,
                                        ),
                                        label: Text(
                                          AppLocalizations.of(context)
                                              .inlineText('Reopen recipe'),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: const Color(
                                            0xFF1B5E20,
                                          ),
                                          minimumSize: const Size(
                                            0,
                                            48,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      if (_isDeleting(recipe, listing)) ...[
                                        LinearProgressIndicator(
                                          key: Key('deleting-${recipe.id}'),
                                          color: const Color(0xFF2E7D32),
                                          semanticsLabel:
                                              'Deleting ${recipe.product.displayName} recipe',
                                        ),
                                        const SizedBox(height: 8),
                                        Semantics(
                                          liveRegion: true,
                                          child: Text(
                                            AppLocalizations.of(context).inlineText(
                                                    'Deletion pending cloud confirmation. ') +
                                                'If offline, it will wait for reconnection.',
                                          ),
                                        ),
                                      ],
                                      if (listing.deletions[recipe.id] ==
                                          FertilizerRecipeDeletionState.failed)
                                        Semantics(
                                          liveRegion: true,
                                          child: Text(
                                            AppLocalizations.of(context).inlineText(
                                                'Deletion was not confirmed. Your recipe is still shown; retry when ready.'),
                                            style: TextStyle(
                                              color: Color(0xFFB3261E),
                                            ),
                                          ),
                                        ),
                                      TextButton.icon(
                                        key: Key('delete-${recipe.id}'),
                                        onPressed:
                                            _isDeleting(recipe, listing) ||
                                                    _confirming != null
                                                ? null
                                                : () =>
                                                    _confirmDeletion(recipe),
                                        icon: const Icon(Icons.delete_outline),
                                        label: Text(
                                          listing.deletions[recipe.id] ==
                                                  FertilizerRecipeDeletionState
                                                      .failed
                                              ? 'Retry delete'
                                              : 'Delete recipe',
                                          semanticsLabel:
                                              'Delete ${recipe.product.displayName} recipe for '
                                              '${recipe.parameters.plantCount} plants',
                                        ),
                                        style: TextButton.styleFrom(
                                          foregroundColor:
                                              const Color(0xFFB3261E),
                                          minimumSize: const Size(0, 48),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 16,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      );
}
