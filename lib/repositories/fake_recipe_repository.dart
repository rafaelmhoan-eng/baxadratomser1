import 'dart:math';

import 'package:baxadratomser/repositories/recipe_repositories.dart';

import '../models/recipe.dart';

class FakeRecipeRepository implements RecipeRepository {
  final Random _random = Random();

  final List<Recipe> _recipes = const [
    Recipe(
      id: 1,
      name: 'Սպագետտի',
      cuisine: 'Իտալական',
      cookTimeMinutes: 30,
      difficulty: 'Easy',
      rating: 4.8,
      image: 'https://cdn.dummyjson.com/recipe-images/1.webp',
      ingredients: ['Մակարոն', 'Միս', 'Տոմատի սոուս'],
      instructions: ['Եփել մակարոնը', 'Պատրաստել սոուսը', 'Միացնել իրար'],
    ),
    Recipe(
      id: 2,
      name: 'Մարգարիտա պիցցա',
      cuisine: 'Իտալական',
      cookTimeMinutes: 20,
      difficulty: 'Easy',
      rating: 4.7,
      image: 'https://cdn.dummyjson.com/recipe-images/2.webp',
      ingredients: ['Խմոր', 'Պանիր', 'Լոլիկ'],
      instructions: ['Պատրաստել խմորը', 'Ավելացնել բաղադրիչները', 'Թխել'],
    ),
  ];

  @override
  Future<List<Recipe>> fetchRecipes() async {
    await Future.delayed(const Duration(seconds: 2));

    if (_random.nextInt(3) == 0) {
      throw Exception('Չհաջողվեց բեռնել բաղադրատոմսերը');
    }

    return _recipes;
  }

  @override
  Future<Recipe> fetchRecipeById(int id) async {
    await Future.delayed(const Duration(seconds: 1));

    return _recipes.firstWhere((recipe) => recipe.id == id);
  }

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return _recipes
        .where(
          (recipe) => recipe.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }
}
