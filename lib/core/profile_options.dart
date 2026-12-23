/// Options and rules shared by the onboarding screens and the profile screens,
/// so both always show the same choices (plan Sections 3A, 4, 5, 6).

// ---------- Special ids used in the UI selection sets ----------
const String kNoneId = 'none';
const String kOtherId = 'other';

// ---------- Question 1: cooking level (single select, no default) ----------
class CookingLevelOption {
  final String id; // stored value
  final String description;
  const CookingLevelOption(this.id, this.description);
}

const List<CookingLevelOption> kCookingLevels = [
  CookingLevelOption(
      'Beginner', "I'm new to cooking and like clear, simple steps."),
  CookingLevelOption(
      'Intermediate', 'I cook regularly and can follow most recipes.'),
  // The plan says "Professional"; the team kept "Expert" because it is
  // already used in cooking_mode_screen.dart.
  CookingLevelOption('Expert',
      "I'm experienced and prefer exact measurements and fewer instructions."),
];

// ---------- Question 2: dietary preferences (multi select, no "Other") ----------
const List<String> kDietaryOptions = [
  'Vegetarian',
  'Vegan',
  'Pescatarian',
  'Halal',
];

// ---------- Question 3: allergies (multi select) ----------
class AllergenOption {
  final String id; // stored value, also used later for recipe tags
  final String label; // shown to the user
  const AllergenOption(this.id, this.label);
}

const List<AllergenOption> kAllergenOptions = [
  AllergenOption('gluten', 'Gluten (wheat, rye, barley, oats)'),
  AllergenOption('crustaceans', 'Crustaceans'),
  AllergenOption('molluscs', 'Molluscs'),
  AllergenOption('eggs', 'Eggs'),
  AllergenOption('fish', 'Fish'),
  AllergenOption('peanuts', 'Peanuts'),
  AllergenOption('tree_nuts', 'Tree nuts'),
  AllergenOption('soybeans', 'Soybeans'),
  AllergenOption('milk', 'Milk (dairy)'),
  AllergenOption('sesame', 'Sesame'),
  AllergenOption('mustard', 'Mustard'),
  AllergenOption('celery', 'Celery'),
  AllergenOption('lupin', 'Lupin'),
  AllergenOption('sulphites', 'Sulphites'),
];

/// Exact notice text from the plan (Section 6).
/// Open item 3: the team may change "contain" to "may contain".
const String kAllergyNotice =
    "We'll flag recipes that contain the allergens you select. "
    'These warnings may be incomplete, so always check each recipe\'s '
    'ingredients yourself.';

/// Prompt shown when "Other" is selected (plan Section 6).
const String kOtherAllergenPrompt =
    'Enter your allergen. You can add more than one.';

/// Display label for a stored allergen id. Falls back to the id itself.
String allergenLabel(String id) {
  for (final a in kAllergenOptions) {
    if (a.id == id) return a.label;
  }
  return id;
}

// ---------- "None" rule ----------

/// Toggles [id] in a multi-select [current] set and applies the "None" rule:
/// selecting None clears everything else, selecting anything else clears None.
/// Returns a new set (does not change [current]).
Set<String> toggleOption(Set<String> current, String id) {
  if (id == kNoneId) {
    return current.contains(kNoneId) ? <String>{} : <String>{kNoneId};
  }
  final next = {...current}..remove(kNoneId);
  if (!next.remove(id)) next.add(id);
  return next;
}

// ---------- Skipped vs. None (how selections are stored) ----------

/// UI selection -> stored value.
///   nothing selected   -> null  (skipped / not answered)
///   only "None"        -> []    (user said None)
///   anything else      -> list of the selected ids
List<String>? encodeSelection(Set<String> selection) {
  if (selection.isEmpty) return null;
  if (selection.contains(kNoneId)) return <String>[];
  final list = selection.toList()..sort();
  return list;
}

/// Stored value -> UI selection.
///   null -> {}      (nothing selected)
///   []   -> {none}
Set<String> decodeSelection(Set<String>? stored) {
  if (stored == null) return <String>{};
  if (stored.isEmpty) return <String>{kNoneId};
  return {...stored};
}

// ---------- "Other" allergen validation ----------

/// Same rules as the existing allergy screen. Returns an error message,
/// or null if the text is valid. [existing] are the already-added ones.
String? validateOtherAllergen(String raw, Iterable<String> existing) {
  final text = raw.trim();
  if (text.isEmpty) return 'Type an allergy to add';
  if (text.length < 2 || text.length > 30) return 'Use 2 to 30 characters';
  if (!RegExp(r"^[a-zA-Z][a-zA-Z\s\-']*$").hasMatch(text)) {
    return 'Use letters only';
  }
  final lower = text.toLowerCase();
  if (existing.any((a) => a.toLowerCase() == lower)) {
    return 'Already in your list';
  }
  return null;
}