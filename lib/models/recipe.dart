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

  /// Cooking instructions, one string per step (Intermediate level).
  final List<String> steps;

  /// Extra help shown to Beginners, keyed by step index (0-based).
  final Map<int, String> beginnerTips;

  /// Short version of each step for Experts. Same length as [steps].
  final List<String> quickSteps;

  /// Allergen ids (same ids as profile_options.dart, e.g. 'eggs', 'sesame').
  /// Used to flag recipes for users with those allergies.
  final List<String> allergens;

  /// Diets this recipe suits (same names as kDietaryOptions).
  final List<String> dietaryTags;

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
    this.beginnerTips = const {},
    this.quickSteps = const [],
    this.allergens = const [],
    this.dietaryTags = const [],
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
      beginnerTips: beginnerTips,
      quickSteps: quickSteps,
      allergens: allergens,
      dietaryTags: dietaryTags,
    );
  }
}