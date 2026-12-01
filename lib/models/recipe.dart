class Recipe {
  final int id;
  final String name;
  final String cuisine;
  final int cookTimeMinutes;
  final String difficulty;
  final double rating;
  final String image;
  final List<String> ingredients;
  final List<String> instructions;

  const Recipe({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.cookTimeMinutes,
    required this.difficulty,
    required this.rating,
    required this.image,
    required this.ingredients,
    required this.instructions,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      name: json['name'],
      cuisine: json['cuisine'],
      cookTimeMinutes: json['cookTimeMinutes'],
      difficulty: json['difficulty'],
      rating: (json['rating'] as num).toDouble(),
      image: json['image'],
      ingredients: List<String>.from(json['ingredients']),
      instructions: List<String>.from(json['instructions']),
    );
  }
}
