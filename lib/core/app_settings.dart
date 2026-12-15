import 'package:flutter/foundation.dart';

/// Settings shared across screens.
/// Later this will be loaded from and saved to the backend.
class AppSettings {
  /// 'Beginner', 'Intermediate' or 'Expert'.
  static final ValueNotifier<String> cookingLevel =
  ValueNotifier<String>('Intermediate');
}