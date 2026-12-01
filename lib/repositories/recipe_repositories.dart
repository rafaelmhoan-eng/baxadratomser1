import '../models/recipe.dart';

abstract class RecipeRepository {
  Future<List<Recipe>> fetchRecipes();

  Future<Recipe> fetchRecipeById(int id);

  Future<List<Recipe>> searchRecipes(String query);
}
