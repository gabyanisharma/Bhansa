import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/profile_options.dart';
import '../models/user_profile.dart';

/// A friendly, user-facing error message.
class ProfileException implements Exception {
  final String message;
  ProfileException(this.message);

  @override
  String toString() => message;
}

/// Loads and saves onboarding answers in users/{uid} in Cloud Firestore.
/// Both the onboarding screens and the profile screen use this one service,
/// so there is only one saved copy of the answers.
class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  DocumentReference<Map<String, dynamic>> _doc() {
    final user = _auth.currentUser;
    if (user == null) {
      throw ProfileException('Please sign in again.');
    }
    return _db.collection('users').doc(user.uid);
  }

  /// Loads the profile. A missing document or missing fields mean
  /// "nothing saved yet", never an error.
  Future<UserProfile> load() async {
    try {
      final snap = await _doc().get();
      final data = snap.data();
      if (data == null) return UserProfile.empty;

      final level = data['cookingLevel'];
      final validLevel =
          level is String && kCookingLevels.any((l) => l.id == level);

      return UserProfile(
        onboardingSeen: data['onboardingSeen'] == true,
        cookingLevel: validLevel ? level as String : null,
        dietaryPreferences: _readSet(data['dietaryPreferences']),
        allergies: _readSet(data['allergies']),
        otherAllergens: _readSet(data['otherAllergens'])?.toList() ?? const [],
      );
    } on ProfileException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('Could not load profile: ${e.code}');
      throw ProfileException('Could not load your profile. Please try again.');
    }
  }

  /// Only the onboarding status. Used by AuthGate at login.
  Future<bool> hasSeenOnboarding() async => (await load()).onboardingSeen;

  /// Counts onboarding as shown (finished, skipped or closed midway).
  Future<void> markOnboardingSeen() => _write({'onboardingSeen': true});

  /// [level] null = not set (the field is removed).
  Future<void> saveCookingLevel(String? level) {
    if (level != null && !kCookingLevels.any((l) => l.id == level)) {
      throw ProfileException('Choose a valid cooking level.');
    }
    return _write({'cookingLevel': level ?? FieldValue.delete()});
  }

  /// [selection] is the UI set (may contain 'none').
  /// Empty set = skipped (field removed).
  Future<void> saveDietaryPreferences(Set<String> selection) {
    final encoded = encodeSelection(selection);
    return _write({'dietaryPreferences': encoded ?? FieldValue.delete()});
  }

  /// [selection] is the UI set (may contain 'none' or 'other').
  /// [otherAllergens] are the typed allergens; they are only kept when
  /// 'other' is selected.
  Future<void> saveAllergies(
      Set<String> selection,
      List<String> otherAllergens,
      ) {
    final encoded = encodeSelection(selection);
    final keepOthers = selection.contains(kOtherId) && otherAllergens.isNotEmpty;
    return _write({
      'allergies': encoded ?? FieldValue.delete(),
      'otherAllergens': keepOthers ? otherAllergens : FieldValue.delete(),
    });
  }

  // merge: true creates the document if it is missing and keeps other
  // fields (name, email, createdAt) untouched.
  Future<void> _write(Map<String, Object?> fields) async {
    try {
      await _doc().set(fields, SetOptions(merge: true));
    } on ProfileException {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint('Could not save profile: ${e.code}');
      throw ProfileException('Could not save. Please try again.');
    }
  }

  /// Reads a Firestore list as a set of strings, or null if missing/invalid.
  Set<String>? _readSet(Object? value) {
    if (value is! List) return null;
    return value.whereType<String>().toSet();
  }
}