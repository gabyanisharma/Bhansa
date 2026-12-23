import '../models/recipe.dart';
import '../models/user_profile.dart';
import 'profile_options.dart';

/// "Milk (dairy)" -> "Milk"
String shortAllergenLabel(String id) => allergenLabel(id).split(' (').first;

/// The recipe's allergen tags that the user selected.
/// Empty when the user skipped, chose None, or nothing matches.
/// A recipe with no flag is NOT shown as safe anywhere in the app.
List<String> flaggedAllergens(Recipe recipe, UserProfile profile) {
  final mine = profile.allergies;
  if (mine == null || mine.isEmpty) return const [];
  return [
    for (final id in recipe.allergens)
      if (mine.contains(id)) id,
  ];
}

/// "This recipe may contain Peanuts." / "... Peanuts and Milk."
String allergenBannerText(List<String> ids) {
  final names = ids.map(shortAllergenLabel).toList();
  final list = names.length == 1
      ? names.first
      : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
  return 'This recipe may contain $list.';
}

/// TODO wording: team to confirm
const String kIngredientAllergyNote = 'Matches your allergy';

String _norm(String s) {
  final t = s.toLowerCase().trim();
  if (t.endsWith('s') && !t.endsWith('ss') && t.length > 3) {
    return t.substring(0, t.length - 1);
  }
  return t;
}

/// If an ingredient the user typed matches one of their allergens by name,
/// returns the note to show next to it. Otherwise null.
/// Simple name matching only (no synonyms or Nepali names; deferred in plan).
String? ingredientAllergyNote(String ingredient, UserProfile profile) {
  final mine = profile.allergies;
  if (mine == null || mine.isEmpty) return null;
  final name = _norm(ingredient);
  final names = <String>[
    for (final id in mine)
      if (id != kOtherId && id != kNoneId) shortAllergenLabel(id),
    if (mine.contains(kOtherId)) ...profile.otherAllergens,
  ];
  for (final n in names) {
    if (_norm(n) == name) return kIngredientAllergyNote;
  }
  return null;
}