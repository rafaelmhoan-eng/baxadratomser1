import 'dart:convert';

import 'package:baxadratomser/repositories/recipe_repositories.dart';
import 'package:http/http.dart' as http;

import '../models/recipe.dart';

class ApiRecipeRepository implements RecipeRepository {
  final http.Client client;

  ApiRecipeRepository({http.Client? client}) : client = client ?? http.Client();

  static const String baseUrl = 'https://dummyjson.com/recipes';

  @override
  Future<List<Recipe>> fetchRecipes() async {
    final response = await client
        .get(Uri.parse(baseUrl))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Չհաջողվեց բեռնել բաղադրատոմսերը');
    }

    final data = jsonDecode(response.body);

    final List recipesJson = data['recipes'];

    return recipesJson.map((json) => Recipe.fromJson(json)).toList();
  }

  @override
  Future<Recipe> fetchRecipeById(int id) async {
    final response = await client
        .get(Uri.parse('$baseUrl/$id'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Բաղադրատոմսը չի գտնվել');
    }

    final data = jsonDecode(response.body);

    return Recipe.fromJson(data);
  }

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    final uri = Uri.parse(
      '$baseUrl/search',
    ).replace(queryParameters: {'q': query});

    final response = await client.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Որոնումը չհաջողվեց');
    }

    final data = jsonDecode(response.body);

    final List recipesJson = data['recipes'];

    return recipesJson.map((json) => Recipe.fromJson(json)).toList();
  }
}
