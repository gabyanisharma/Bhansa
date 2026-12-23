import 'package:flutter/material.dart';
import '../core/allergen_flags.dart';
import '../core/app_colors.dart';
import '../core/app_settings.dart';
import '../models/recipe.dart';
import '../models/user_profile.dart';

/// The red warning icon. Icon only, no visible text (plan Section 7).
/// The hidden label is for screen readers.
class AllergyWarningIcon extends StatelessWidget {
  final double size;
  const AllergyWarningIcon({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'May contain your allergen',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.error, width: 2),
        ),
        child: Icon(Icons.warning_amber_rounded,
            color: AppColors.error, size: size * 0.6),
      ),
    );
  }
}

/// Shows the icon only if the recipe has one of the user's allergens.
/// Listens to the saved profile, so it updates after the user edits allergies.
/// [rightGap] adds space after the icon (for row layouts).
class AllergyWarningBadge extends StatelessWidget {
  final Recipe recipe;
  final double size;
  final double rightGap;

  const AllergyWarningBadge({
    super.key,
    required this.recipe,
    this.size = 36,
    this.rightGap = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserProfile>(
      valueListenable: AppSettings.profile,
      builder: (context, profile, _) {
        if (flaggedAllergens(recipe, profile).isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: EdgeInsets.only(right: rightGap),
          child: AllergyWarningIcon(size: size),
        );
      },
    );
  }
}