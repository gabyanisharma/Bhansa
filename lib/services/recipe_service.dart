import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/recipe.dart';

/// Loads recipes from the Firestore `recipes` collection.
class RecipeService {
  RecipeService._();

  // Loaded once and shared by all screens.
  static Future<List<Recipe>>? _cache;

  static Future<List<Recipe>> getRecipes() => _cache ??= _load();

  static Future<List<Recipe>> _load() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('recipes')
          .get()
          .timeout(const Duration(seconds: 10));

      final recipes = <Recipe>[];
      for (final doc in snapshot.docs) {
        final recipe = _parse(doc.data());
        if (recipe != null) recipes.add(recipe);
      }
      recipes.sort((a, b) => a.title.compareTo(b.title));

      if (recipes.isEmpty) _cache = null; // allow a retry
      return recipes;
    } catch (e) {
      _cache = null; // don't remember a failed load
      debugPrint('Loading recipes failed: $e');
      rethrow;
    }
  }

  /// Returns null for recipes missing required data, so they aren't shown.
  static Recipe? _parse(Map<String, dynamic> data) {
    try {
      final title = (data['title'] as String).trim();
      final ingredients = List<String>.from(data['ingredients'] as List);
      final amounts = Map<String, String>.from(data['amounts'] as Map);
      final steps = List<String>.from(data['steps'] as List);

      final incomplete = title.isEmpty ||
          ingredients.isEmpty ||
          ingredients.any((i) => (amounts[i] ?? '').trim().isEmpty) ||
          steps.isEmpty ||
          steps.any((s) => s.trim().isEmpty);
      if (incomplete) return null;

      final tips = data['beginnerTips'] as Map? ?? {};

      return Recipe(
        title: title,
        imagePath: data['imagePath'] as String? ?? '',
        minutes: (data['minutes'] as num).toInt(),
        difficulty: data['difficulty'] as String,
        servings: (data['servings'] as num?)?.toInt() ?? 2,
        description: data['description'] as String? ?? '',
        ingredients: ingredients,
        amounts: amounts,
        steps: steps,
        quickSteps: List<String>.from(data['quickSteps'] as List? ?? []),
        beginnerTips: {
          for (final e in tips.entries)
            int.parse(e.key as String): e.value as String,
        },
        allergens: List<String>.from(data['allergens'] as List? ?? []),
        dietaryTags: List<String>.from(data['dietaryTags'] as List? ?? []),
      );
    } catch (e) {
      debugPrint('Skipped a badly formed recipe: $e');
      return null;
    }
  }
}