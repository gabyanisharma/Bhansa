import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/recipe_match.dart';

class RecipeMatcher {
  /// Makes "Tomatoes" and "tomato" compare as equal.
  static String _norm(String s) {
    final t = s.toLowerCase().trim();
    if (t.endsWith('ies') && t.length > 4) {
      return '${t.substring(0, t.length - 3)}y';
    }
    if (t.endsWith('oes') && t.length > 4) {
      return t.substring(0, t.length - 2);
    }
    if (t.endsWith('s') && !t.endsWith('ss') && t.length > 3) {
      return t.substring(0, t.length - 1);
    }
    return t;
  }

  /// Returns recipes with at least one matching ingredient, best first.
  /// Ranked by coverage %, then by leftovers used, then by fewest missing.
  static List<RecipeMatch> match(
      List<Recipe> recipes,
      List<Ingredient> have,
      ) {
    final haveMap = {for (final i in have) _norm(i.name): i};
    final results = <RecipeMatch>[];

    for (final recipe in recipes) {
      final matched = <String>[];
      final missing = <String>[];
      final leftoversUsed = <String>[];

      for (final ing in recipe.ingredients) {
        final owned = haveMap[_norm(ing)];
        if (owned != null) {
          matched.add(ing);
          if (owned.isLeftover) leftoversUsed.add(ing);
        } else {
          missing.add(ing);
        }
      }

      if (matched.isEmpty) continue;

      results.add(RecipeMatch(
        recipe: recipe,
        matched: matched,
        missing: missing,
        leftoversUsed: leftoversUsed,
      ));
    }

    results.sort((a, b) {
      final byPercent = b.percent.compareTo(a.percent);
      if (byPercent != 0) return byPercent;
      final byLeftover = b.leftoversUsed.length.compareTo(a.leftoversUsed.length);
      if (byLeftover != 0) return byLeftover;
      return a.missing.length.compareTo(b.missing.length);
    });

    return results;
  }
}