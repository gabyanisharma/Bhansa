import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../data/sample_recipes.dart';
import '../../widgets/ai_assistant_card.dart';
import '../../widgets/home_header.dart';
import '../../widgets/home_search_bar.dart';
import '../../widgets/quick_picks_row.dart';
import '../../widgets/recipe_card.dart';
import '../../widgets/recipe_list_tile.dart';
import '../../widgets/section_header.dart';
import '../ingredients/ingredients_screen.dart';
import '../recipes/recipe_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const double _pad = 20;

  @override
  Widget build(BuildContext context) {
    final cardWidth = MediaQuery.of(context).size.width * 0.72;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 16, bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: _pad),
                child: HomeHeader(name: 'Aarya', initials: 'AS'),
              ),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: _pad),
                child: HomeSearchBar(),
              ),
              const SizedBox(height: 20),

              // AI assistant card -> opens Enter Ingredients
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _pad),
                child: AiAssistantCard(
                  onAddIngredients: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const IngredientsScreen(),
                      ),
                    );
                  },
                ),
              ),

              // AI recipe suggestions
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _pad),
                child: SectionHeader(
                  eyebrow: 'MADE FOR YOU',
                  title: 'AI recipe suggestions',
                  actionLabel: 'View all',
                  onAction: () {},
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 232,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: _pad),
                  itemCount: sampleSuggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (_, i) => RecipeCard(
                    recipe: sampleSuggestions[i],
                    width: cardWidth,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecipeDetailScreen(
                            recipe: sampleSuggestions[i],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Quick picks
              const SizedBox(height: 28),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: _pad),
                child: SectionHeader(title: 'Quick picks'),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _pad),
                child: QuickPicksRow(
                  onPickTap: (pick) {
                    // Will filter recipes by this pick later
                  },
                ),
              ),

              // Popular in Kathmandu
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _pad),
                child: SectionHeader(
                  title: 'Popular in Kathmandu',
                  actionLabel: 'See all',
                  onAction: () {},
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _pad),
                child: Column(
                  children: [
                    for (final r in samplePopular) ...[
                      RecipeListTile(
                        recipe: r,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecipeDetailScreen(recipe: r),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}