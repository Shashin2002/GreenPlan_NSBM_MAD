import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';

/// Preview-only repository. Saved recipes last only for the current session.
class InMemoryDemoFertilizerRecipeRepository
    implements FertilizerRecipeRepository {
  final List<FertilizerRecipe> _recipes = [];

  List<FertilizerRecipe> get recipes => List.unmodifiable(_recipes);

  @override
  Future<void> save(FertilizerRecipe recipe) async {
    _recipes.add(recipe);
  }
}
