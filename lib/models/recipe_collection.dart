/// A named group of saved recipes, e.g. "Favorites" or "Healthy".
/// Recipes have no id yet, so a collection stores recipe titles.
class RecipeCollection {
  final String id;
  final String name;
  final List<String> recipeTitles;

  const RecipeCollection({
    required this.id,
    required this.name,
    this.recipeTitles = const [],
  });

  int get count => recipeTitles.length;

  String get countLabel => '$count ${count == 1 ? 'recipe' : 'recipes'}';

  RecipeCollection copyWith({String? name, List<String>? recipeTitles}) {
    return RecipeCollection(
      id: id,
      name: name ?? this.name,
      recipeTitles: recipeTitles ?? this.recipeTitles,
    );
  }
}