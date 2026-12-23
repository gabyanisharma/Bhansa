import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../models/recipe.dart';
import 'allergy_warning_badge.dart';

class RecipeListTile extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback? onTap;

  const RecipeListTile({super.key, required this.recipe, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 84,
                height: 84,
                child: Image.asset(
                  recipe.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.orangeTint,
                    child: const Icon(
                      Icons.restaurant_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (recipe.tag != null) ...[
                    Text(
                      recipe.tag!,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    recipe.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.schedule_rounded,
                          size: 16, color: AppColors.textBody),
                      const SizedBox(width: 5),
                      Text(
                        '${recipe.minutes} min · ${recipe.difficulty}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textBody,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Only appears for the user's allergens.
            AllergyWarningBadge(recipe: recipe, size: 32, rightGap: 8),
            const Icon(Icons.bookmark_border_rounded,
                color: AppColors.textHint),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}