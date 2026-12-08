import 'recipe.dart';

class RecipeMatch {
  final Recipe recipe;
  final List<String> matched;
  final List<String> missing;
  final List<String> leftoversUsed;

  const RecipeMatch({
    required this.recipe,
    required this.matched,
    required this.missing,
    required this.leftoversUsed,
  });

  int get total => matched.length + missing.length;

  int get percent => total == 0 ? 0 : (matched.length * 100 / total).round();
}