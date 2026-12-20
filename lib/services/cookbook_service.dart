import 'package:flutter/foundation.dart';
import '../models/recipe.dart';

/// Holds the recipes the user has saved to their Cookbook.
/// In-memory for now. Swap the internals for Firebase later;
/// the screens only use the methods below.
class CookbookService {
  CookbookService._();

  /// The saved recipes, newest first. Screens listen to this.
  static final ValueNotifier<List<Recipe>> saved =
  ValueNotifier<List<Recipe>>([]);

  /// Recipes have no id yet, so the title identifies a recipe.
  static bool isSaved(Recipe recipe) =>
      saved.value.any((r) => r.title == recipe.title);

  /// Saves the recipe if it isn't saved, removes it if it is.
  /// Returns true if the recipe is saved after the call.
  static bool toggle(Recipe recipe) {
    if (isSaved(recipe)) {
      remove(recipe);
      return false;
    }
    saved.value = [recipe, ...saved.value]; // no duplicates possible here
    return true;
  }

  static void remove(Recipe recipe) {
    saved.value =
        saved.value.where((r) => r.title != recipe.title).toList();
  }
}