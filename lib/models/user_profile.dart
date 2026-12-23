/// The saved onboarding answers for one user.
///
/// For [dietaryPreferences] and [allergies]:
///   null      = not answered (skipped)
///   empty set = the user chose "None"
///   otherwise = the selected ids (allergies may include 'other')
class UserProfile {
  final bool onboardingSeen;
  final String? cookingLevel; // null = not set (show all levels)
  final Set<String>? dietaryPreferences;
  final Set<String>? allergies;
  final List<String> otherAllergens;

  const UserProfile({
    this.onboardingSeen = false,
    this.cookingLevel,
    this.dietaryPreferences,
    this.allergies,
    this.otherAllergens = const [],
  });

  /// Used when a user has no profile data yet (or the document is missing).
  static const UserProfile empty = UserProfile();
}