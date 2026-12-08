class Recipe {
  final String title;
  final String imagePath;
  final int minutes;
  final String difficulty;
  final int matchPercent;
  final String? tag;
  final String description;
  final int servings;

  /// Ingredient names, used by the matcher.
  final List<String> ingredients;

  /// Quantity text per ingredient name, e.g. {'Lentils': '1 cup'}.
  final Map<String, String> amounts;

  /// Cooking instructions, one string per step.
  final List<String> steps;

  const Recipe({
    required this.title,
    required this.imagePath,
    required this.minutes,
    required this.difficulty,
    this.matchPercent = 0,
    this.tag,
    this.description = '',
    this.servings = 2,
    this.ingredients = const [],
    this.amounts = const {},
    this.steps = const [],
  });

  Recipe copyWith({int? matchPercent, String? tag}) {
    return Recipe(
      title: title,
      imagePath: imagePath,
      minutes: minutes,
      difficulty: difficulty,
      matchPercent: matchPercent ?? this.matchPercent,
      tag: tag ?? this.tag,
      description: description,
      servings: servings,
      ingredients: ingredients,
      amounts: amounts,
      steps: steps,
    );
  }
}