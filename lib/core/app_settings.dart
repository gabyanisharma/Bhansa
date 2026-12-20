import 'package:flutter/material.dart';

/// Settings shared across screens.
/// Later these will be loaded from and saved to the backend.
class AppSettings {
  /// 'Beginner', 'Intermediate' or 'Expert'.
  static final ValueNotifier<String> cookingLevel =
  ValueNotifier<String>('Intermediate');

  /// Light or dark appearance.
  static final ValueNotifier<ThemeMode> themeMode =
  ValueNotifier<ThemeMode>(ThemeMode.light);

  /// Chosen dietary preferences, e.g. {'Vegetarian', 'Gluten-free'}.
  static final ValueNotifier<Set<String>> dietaryPreferences =
  ValueNotifier<Set<String>>(<String>{});

  /// Short text for the Profile row: 'None', 'Vegan' or 'Vegan +1'.
  static String get dietarySummary {
    final list = dietaryPreferences.value.toList()..sort();
    if (list.isEmpty) return 'None';
    if (list.length == 1) return list.first;
    return '${list.first} +${list.length - 1}';
  }
}