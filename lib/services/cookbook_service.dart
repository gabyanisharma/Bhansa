import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../models/recipe_collection.dart';

/// Holds the recipes the user has saved and their collections.
/// In-memory for now. Swap the internals for Firebase later;
/// the screens only use the methods below.
class CookbookService {
  CookbookService._();

  /// The saved recipes, newest first. Screens listen to this.
  static final ValueNotifier<List<Recipe>> saved =
  ValueNotifier<List<Recipe>>([]);

  /// The user's collections. Starts with one default: Favorites.
  static final ValueNotifier<List<RecipeCollection>> collections =
  ValueNotifier<List<RecipeCollection>>([
    const RecipeCollection(id: 'favorites', name: 'Favorites'),
  ]);

  /// When each recipe was saved (keyed by title).
  static final Map<String, DateTime> _savedAt = {};

  // ---------------------------------------------------------------- saved

  /// Recipes have no id yet, so the title identifies a recipe.
  static bool isSaved(Recipe recipe) =>
      saved.value.any((r) => r.title == recipe.title);

  static DateTime? savedAt(Recipe recipe) => _savedAt[recipe.title];

  /// Saves the recipe if it isn't saved, removes it if it is.
  /// Returns true if the recipe is saved after the call.
  static bool toggle(Recipe recipe) {
    if (isSaved(recipe)) {
      remove(recipe);
      return false;
    }
    _savedAt[recipe.title] = DateTime.now();
    saved.value = [recipe, ...saved.value]; // no duplicates possible here
    return true;
  }

  /// Removes the recipe from the Cookbook AND from every collection,
  /// so the counts on the page always agree.
  static void remove(Recipe recipe) {
    _savedAt.remove(recipe.title);
    saved.value = saved.value.where((r) => r.title != recipe.title).toList();
    collections.value = [
      for (final c in collections.value)
        c.copyWith(
          recipeTitles:
          c.recipeTitles.where((t) => t != recipe.title).toList(),
        ),
    ];
  }

  // ---------------------------------------------------------- collections

  /// Returns an error message to show the user, or null on success.
  static String? createCollection(String name) {
    final error = _validateName(name);
    if (error != null) return error;
    collections.value = [
      ...collections.value,
      RecipeCollection(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim(),
      ),
    ];
    return null;
  }

  /// Returns an error message to show the user, or null on success.
  static String? renameCollection(String id, String newName) {
    final error = _validateName(newName, ignoreId: id);
    if (error != null) return error;
    collections.value = [
      for (final c in collections.value)
        c.id == id ? c.copyWith(name: newName.trim()) : c,
    ];
    return null;
  }

  /// Deletes only the collection. The recipes stay in the Cookbook.
  static void deleteCollection(String id) {
    collections.value =
        collections.value.where((c) => c.id != id).toList();
  }

  static bool isInCollection(String collectionId, Recipe recipe) {
    for (final c in collections.value) {
      if (c.id == collectionId) return c.recipeTitles.contains(recipe.title);
    }
    return false;
  }

  /// Adds the recipe to the collection, or removes it if already there.
  /// Only saved recipes can be in a collection.
  static void toggleInCollection(String collectionId, Recipe recipe) {
    if (!isSaved(recipe)) return;
    collections.value = [
      for (final c in collections.value)
        if (c.id != collectionId)
          c
        else
          c.copyWith(
            recipeTitles: c.recipeTitles.contains(recipe.title)
                ? c.recipeTitles.where((t) => t != recipe.title).toList()
                : [...c.recipeTitles, recipe.title],
          ),
    ];
  }

  /// The saved recipes in a collection, newest saved first.
  static List<Recipe> recipesIn(RecipeCollection collection) => saved.value
      .where((r) => collection.recipeTitles.contains(r.title))
      .toList();

  static String? _validateName(String raw, {String? ignoreId}) {
    final name = raw.trim();
    if (name.isEmpty) return 'Enter a collection name.';
    if (name.length > 30) return 'Use 30 characters or fewer.';
    final exists = collections.value.any((c) =>
    c.id != ignoreId && c.name.toLowerCase() == name.toLowerCase());
    if (exists) return 'You already have a collection with this name.';
    return null;
  }
}