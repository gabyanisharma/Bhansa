import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../data/sample_recipes.dart';
import '../../models/ingredient.dart';
import '../../models/recipe_match.dart';
import '../../services/recipe_matcher.dart';
import '../../widgets/recipe_match_card.dart';
import 'recipe_detail_screen.dart';

class RecipeResultsScreen extends StatelessWidget {
  final List<Ingredient> ingredients;

  const RecipeResultsScreen({super.key, required this.ingredients});

  @override
  Widget build(BuildContext context) {
    final List<RecipeMatch> results =
    RecipeMatcher.match(allRecipes, ingredients);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.forest),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Recipes for you',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
      ),
      body: SafeArea(
        child: results.isEmpty
            ? _buildNoMatch(context)
            : _buildResults(context, results),
      ),
    );
  }

  Widget _buildResults(BuildContext context, List<RecipeMatch> results) {
    final leftoverCount = ingredients.where((i) => i.isLeftover).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        // Match summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${results.length} ${results.length == 1 ? 'recipe' : 'recipes'} found',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'From ${ingredients.length} ingredients'
                          '${leftoverCount > 0 ? ' · $leftoverCount leftover' : ''}'
                          ' · best match first',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFFD4DDD9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final m in results) ...[
          RecipeMatchCard(
            match: m,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RecipeDetailScreen(
                    recipe: m.recipe,
                    match: m,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _buildNoMatch(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.orangeTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.search_off_rounded,
                  size: 38, color: AppColors.primaryDark),
            ),
            const SizedBox(height: 16),
            Text(
              'No matching recipes',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'We couldn’t find a recipe with these ingredients. Try adding a few more staples like onion, rice or potato.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textBody,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Edit ingredients',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}