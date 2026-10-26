import 'fertilizer_recipe.dart';

// A contract keeps preview persistence replaceable by a real storage adapter.
// ignore: one_member_abstracts
abstract interface class FertilizerRecipeRepository {
  Future<void> save(FertilizerRecipe recipe);
}
