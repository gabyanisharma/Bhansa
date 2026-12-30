import '../models/recipe.dart';
import '../models/user_profile.dart';
import 'profile_options.dart';

/// The user's dietary preferences that this recipe is NOT tagged for.
/// Empty when the user skipped, chose None, or the recipe fits them all.
List<String> unmetDiets(Recipe recipe, UserProfile profile) {
  final mine = profile.dietaryPreferences;
  if (mine == null || mine.isEmpty) return const [];
  return [
    for (final diet in kDietaryOptions)
      if (mine.contains(diet) && !recipe.dietaryTags.contains(diet)) diet,
  ];
}

/// True if the recipe fits ALL of the user's dietary preferences.
bool fitsDiet(Recipe recipe, UserProfile profile) =>
    unmetDiets(recipe, profile).isEmpty;

/// True if the user has at least one dietary preference selected.
bool hasDietPreference(UserProfile profile) =>
    profile.dietaryPreferences?.isNotEmpty ?? false;

/// "Not Vegetarian", or "Not Vegetarian +1" when more than one is unmet.
String dietFlagText(List<String> unmet) {
  final extra = unmet.length > 1 ? ' +${unmet.length - 1}' : '';
  return 'Not ${unmet.first}$extra';
}

/// TODO wording: team to confirm
const String kDietNotice =
    'Dietary labels are not verified. Filtering does not guarantee a recipe '
    'is allergen-free, so always check the ingredients.';