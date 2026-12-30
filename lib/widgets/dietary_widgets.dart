import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../core/app_settings.dart';
import '../core/dietary_flags.dart';
import '../models/recipe.dart';
import '../models/user_profile.dart';

/// Text flag shown only if the recipe doesn't fit the user's preferences.
class DietaryFlagBadge extends StatelessWidget {
  final Recipe recipe;

  const DietaryFlagBadge({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserProfile>(
      valueListenable: AppSettings.profile,
      builder: (context, profile, _) {
        final unmet = unmetDiets(recipe, profile);
        if (unmet.isEmpty) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primaryDark),
          ),
          child: Text(
            dietFlagText(unmet),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
        );
      },
    );
  }
}

/// Short notice shown only when a dietary preference is selected.
class DietaryNotice extends StatelessWidget {
  final EdgeInsets padding;

  const DietaryNotice({super.key, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserProfile>(
      valueListenable: AppSettings.profile,
      builder: (context, profile, _) {
        if (!hasDietPreference(profile)) return const SizedBox.shrink();
        return Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 16, color: AppColors.textBody),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  kDietNotice,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textBody,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}