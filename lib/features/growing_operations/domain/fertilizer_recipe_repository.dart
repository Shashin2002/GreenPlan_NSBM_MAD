import 'fertilizer_recipe.dart';

// ignore: one_member_abstracts
abstract interface class FertilizerRecipeRepository {
  Future<void> save(FertilizerRecipe recipe);
}

/// A library is bound to one authenticated account for its entire lifetime.
abstract interface class FertilizerRecipeLibrary
    implements FertilizerRecipeRepository {
  String get ownerUid;
  bool get isCurrentOwner;
  Stream<String?> get authChanges;
  Stream<FertilizerRecipeListing> watch();

  /// Completes only after cloud acknowledgement, and never changes owner paths.
  Future<void> delete(FertilizerRecipe recipe);
}

enum FertilizerRecipeDeletionState { pending, failed }

class FertilizerRecipeListing {
  const FertilizerRecipeListing({
    required this.recipes,
    required this.isFromCache,
    this.deletions = const {},
  });
  final List<FertilizerRecipe> recipes;
  final bool isFromCache;
  final Map<String, FertilizerRecipeDeletionState> deletions;
}
