import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../models/recipe_match.dart';

class RecipeMatchCard extends StatelessWidget {
  final RecipeMatch match;
  final VoidCallback? onTap;

  const RecipeMatchCard({super.key, required this.match, this.onTap});

  @override
  Widget build(BuildContext context) {
    final recipe = match.recipe;
    final strong = match.percent >= 75;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 130,
                  width: double.infinity,
                  child: Image.asset(
                    recipe.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.orangeTint,
                      child: const Icon(Icons.restaurant_rounded,
                          size: 40, color: AppColors.primary),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome,
                            size: 14,
                            color: strong
                                ? AppColors.forest
                                : AppColors.primaryDark),
                        const SizedBox(width: 5),
                        Text(
                          '${match.percent}% match',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: strong
                                ? AppColors.forest
                                : AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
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
                            fontSize: 13, color: AppColors.textBody),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: match.percent / 100,
                      minHeight: 8,
                      backgroundColor: AppColors.border,
                      color: strong ? AppColors.forest : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You have ${match.matched.length} of ${match.total} ingredients',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.forest,
                    ),
                  ),
                  if (match.leftoversUsed.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.recycling,
                            size: 16, color: AppColors.primaryDark),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Uses your leftover: ${match.leftoversUsed.join(', ')}',
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in match.matched)
                        _chip(m, have: true),
                      for (final m in match.missing)
                        _chip(m, have: false),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, {required bool have}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: have ? AppColors.greenTint : AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: have ? null : Border.all(color: AppColors.primary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            have ? Icons.check_rounded : Icons.add_rounded,
            size: 14,
            color: have ? AppColors.forest : AppColors.primaryDark,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: have ? AppColors.forest : AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}