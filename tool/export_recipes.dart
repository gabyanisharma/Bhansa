import 'dart:convert';
import 'dart:io';

import 'package:bhansa/data/sample_recipes.dart';

/// Writes the recipes in sample_recipes.dart to a JSON file for uploading.
/// Run from the project root: dart run tool/export_recipes.dart
void main() {
  final data = [
    for (final r in allRecipes)
      {
        'title': r.title,
        'imagePath': r.imagePath,
        'minutes': r.minutes,
        'difficulty': r.difficulty,
        'servings': r.servings,
        'description': r.description,
        'ingredients': r.ingredients,
        'amounts': r.amounts,
        'steps': r.steps,
        'quickSteps': r.quickSteps,
        // Firestore map keys must be strings, so 0 becomes "0".
        'beginnerTips': {
          for (final e in r.beginnerTips.entries) '${e.key}': e.value,
        },
        'allergens': r.allergens,
        'dietaryTags': r.dietaryTags,
      },
  ];

  File('bhansa_backend/recipes.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(data));

  stdout.writeln('Exported ${data.length} recipes.');
}