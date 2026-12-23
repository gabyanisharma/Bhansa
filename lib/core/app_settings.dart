import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/profile_service.dart';
import 'profile_options.dart';

/// TODO wording: team to confirm
const String kNotSet = 'Not set';

/// Settings shared across screens.
class AppSettings {
  /// 'Beginner', 'Intermediate' or 'Expert'.
  /// Used by cooking mode. If the user skipped the question (nothing saved),
  /// this stays 'Intermediate' as an internal fallback only. It is not saved.
  static final ValueNotifier<String> cookingLevel =
  ValueNotifier<String>('Intermediate');

  /// Light or dark appearance.
  static final ValueNotifier<ThemeMode> themeMode =
  ValueNotifier<ThemeMode>(ThemeMode.light);

  /// The saved answers (loaded from Firestore through ProfileService).
  static final ValueNotifier<UserProfile> profile =
  ValueNotifier<UserProfile>(UserProfile.empty);

  /// Stores a loaded profile and keeps [cookingLevel] in step with it.
  static void applyProfile(UserProfile p) {
    profile.value = p;
    cookingLevel.value = p.cookingLevel ?? 'Intermediate';
  }

  /// Loads the saved answers from Firestore and applies them.
  /// Throws ProfileException if loading fails.
  static Future<UserProfile> reloadProfile() async {
    final p = await ProfileService().load();
    applyProfile(p);
    return p;
  }

  /// Clears the in-memory profile (call on logout).
  static void reset() {
    profile.value = UserProfile.empty;
    cookingLevel.value = 'Intermediate';
  }

  /// Text for the Profile rows.
  static String get cookingLevelSummary =>
      profile.value.cookingLevel ?? kNotSet;

  static String get dietarySummary {
    final stored = profile.value.dietaryPreferences;
    return _summary(stored, stored?.toList() ?? const []);
  }

  static String get allergySummary {
    final p = profile.value;
    final stored = p.allergies;
    if (stored == null || stored.isEmpty) {
      return _summary(stored, const []);
    }
    final items = <String>[
      for (final id in stored)
        if (id != kOtherId) allergenLabel(id).split(' (').first,
      if (stored.contains(kOtherId))
        if (p.otherAllergens.isEmpty) 'Other' else ...p.otherAllergens,
    ];
    return _summary(stored, items);
  }

  /// null = skipped -> "Not set", empty = None, otherwise 'A' or 'A +2'.
  static String _summary(Set<String>? stored, List<String> items) {
    if (stored == null) return kNotSet;
    if (stored.isEmpty) return 'None';
    final list = items.toList()..sort();
    if (list.length == 1) return list.first;
    return '${list.first} +${list.length - 1}';
  }
}