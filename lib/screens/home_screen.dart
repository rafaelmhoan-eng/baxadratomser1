import 'package:baxadratomser/repositories/recipe_repositories.dart';
import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../repositories/api_recipe_repository.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Այստեղ կարող ես փոխել ApiRecipeRepository-ը FakeRecipeRepository-ով։
  final RecipeRepository _repository = ApiRecipeRepository();

  late Future<List<Recipe>> _recipesFuture;

  final TextEditingController _searchController = TextEditingController();

  String _selectedDifficulty = 'Բոլորը';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _recipesFuture = _repository.fetchRecipes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _recipesFuture = _searchQuery.isEmpty
          ? _repository.fetchRecipes()
          : _repository.searchRecipes(_searchQuery);
    });
  }

  Future<void> _refresh() async {
    final newFuture = _searchQuery.isEmpty
        ? _repository.fetchRecipes()
        : _repository.searchRecipes(_searchQuery);

    setState(() {
      _recipesFuture = newFuture;
    });

    try {
      await newFuture;
    } catch (_) {}
  }

  void _search(String value) {
    setState(() {
      _searchQuery = value.trim();
      _recipesFuture = _searchQuery.isEmpty
          ? _repository.fetchRecipes()
          : _repository.searchRecipes(_searchQuery);
    });
  }

  List<Recipe> _filterRecipes(List<Recipe> recipes) {
    if (_selectedDifficulty == 'Բոլորը') {
      return recipes;
    }

    return recipes.where((recipe) {
      return recipe.difficulty == _selectedDifficulty;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F6FB),
        title: const Text(
          'Բաղադրատոմսեր',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: _retry, icon: const Icon(Icons.refresh)),
        ],
      ),

      body: Column(
        children: [
          // Որոնում
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Որոնել բաղադրատոմս...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _search('');
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Ֆիլտրեր
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: ['Բոլորը', 'Easy', 'Medium'].map((difficulty) {
                return ChoiceChip(
                  label: Text(difficulty),
                  selected: _selectedDifficulty == difficulty,
                  onSelected: (selected) {
                    setState(() {
                      _selectedDifficulty = difficulty;
                    });
                  },
                );
              }).toList(),
            ),
          ),

          // Ցուցակ
          Expanded(
            child: FutureBuilder<List<Recipe>>(
              future: _recipesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 60,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Չհաջողվեց բեռնել տվյալները',
                          style: TextStyle(fontSize: 18),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _retry,
                          child: const Text('Կրկին փորձել'),
                        ),
                      ],
                    ),
                  );
                }

                final recipes = snapshot.data ?? [];

                if (recipes.isEmpty) {
                  return const Center(
                    child: Text(
                      'Ոչինչ չի գտնվել',
                      style: TextStyle(fontSize: 18),
                    ),
                  );
                }

                final filteredRecipes = _filterRecipes(recipes);

                if (filteredRecipes.isEmpty) {
                  return const Center(
                    child: Text('Այս դժվարությամբ բաղադրատոմսեր չկան'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = filteredRecipes[index];

                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DetailsScreen(id: recipe.id),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                                child: Image.network(
                                  recipe.image,
                                  height: 180,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 180,
                                      color: Colors.grey.shade200,
                                      child: const Center(
                                        child: Icon(
                                          Icons.image_not_supported,
                                          size: 50,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            recipe.name,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(
                                              255,
                                              147,
                                              77,
                                              227,
                                            ).withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            recipe.difficulty,
                                            style: const TextStyle(
                                              color: Color.fromARGB(
                                                255,
                                                91,
                                                0,
                                                133,
                                              ),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 12),

                                    Text(
                                      'Խոհանոց՝ ${recipe.cuisine}',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Row(
                                      children: [
                                        const Icon(Icons.access_time, size: 18),
                                        const SizedBox(width: 6),
                                        Text('${recipe.cookTimeMinutes} րոպե'),
                                        const Spacer(),
                                        const Icon(
                                          Icons.star,
                                          color: Colors.amber,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          recipe.rating.toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
