import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/allergen_flags.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../core/dietary_flags.dart';
import '../../models/ingredient.dart';
import '../../models/recipe_match.dart';
import '../../models/user_profile.dart';
import '../../services/recipe_matcher.dart';
import '../../widgets/allergy_warning_badge.dart';
import '../../widgets/dietary_widgets.dart';
import '../../widgets/recipe_loader.dart';
import 'recipe_detail_screen.dart';

class RecipeResultsScreen extends StatefulWidget {
  final List<Ingredient> ingredients;

  const RecipeResultsScreen({super.key, required this.ingredients});

  @override
  State<RecipeResultsScreen> createState() => _RecipeResultsScreenState();
}

class _RecipeResultsScreenState extends State<RecipeResultsScreen> {
  static const _filters = ['Best match', 'Under 30 min', 'Vegetarian'];

  List<RecipeMatch> _all = [];
  String _filter = 'Best match';
  final Set<String> _saved = {};

  List<RecipeMatch> get _visible {
    switch (_filter) {
      case 'Under 30 min':
        return _all.where((m) => m.recipe.minutes <= 30).toList();
      case 'Vegetarian':
        return _all
            .where((m) => m.recipe.dietaryTags.contains('Vegetarian'))
            .toList();
      default:
        return _all;
    }
  }

  void _toggleSaved(String title) {
    setState(() {
      if (!_saved.remove(title)) _saved.add(title);
    });
  }

  void _filterSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('More filters are coming soon')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Divider(height: 1, color: AppColors.border),
            Expanded(
              child: RecipeLoader(
                builder: (context, recipes) =>
                    ValueListenableBuilder<UserProfile>(
                      valueListenable: AppSettings.profile,
                      builder: (context, profile, _) {
                        final matches =
                        RecipeMatcher.match(recipes, widget.ingredients);
                        _all = matches
                            .where((m) => fitsDiet(m.recipe, profile))
                            .toList();
                        if (_all.isEmpty) {
                          // Matches existed, but the preferences hid them all.
                          return _buildNoMatch(hiddenByDiet: matches.isNotEmpty);
                        }
                        return _buildResults();
                      },
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            _CircleButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.pop(context),
            ),
            Expanded(
              child: Text(
                'Recipe matches',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ),
            _CircleButton(icon: Icons.tune_rounded, onTap: _filterSoon),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    final list = _visible;
    final count = list.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        // Summary banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.forestLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.auto_awesome, color: AppColors.gold),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count delicious ${count == 1 ? 'possibility' : 'possibilities'}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Using ${widget.ingredients.length} ${widget.ingredients.length == 1 ? 'ingredient' : 'ingredients'} from your kitchen',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFFD4DDD9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const DietaryNotice(padding: EdgeInsets.only(top: 12)),
        const SizedBox(height: 18),

        // Filter chips
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final label = _filters[i];
              final selected = label == _filter;
              return GestureDetector(
                onTap: () => setState(() => _filter = label),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.forest : AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: selected ? AppColors.forest : AppColors.border,
                    ),
                  ),
                  child: Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: selected ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Text(
              'No recipes match this filter. Try another one.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: AppColors.textBody,
              ),
            ),
          )
        else
          for (final m in list) ...[
            _MatchCard(
              match: m,
              saved: _saved.contains(m.recipe.title),
              onSave: () => _toggleSaved(m.recipe.title),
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
            const SizedBox(height: 20),
          ],
      ],
    );
  }

  Widget _buildNoMatch({required bool hiddenByDiet}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.orangeTint,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_off_rounded,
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
              hiddenByDiet
                  ? 'Recipes with these ingredients don’t fit your dietary preferences. Try other ingredients, or see all recipes in Explore.'
                  : 'We couldn’t find a recipe with these ingredients. Try adding a few more staples like onion, rice or potato.',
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

// ---------------------------------------------------------------------------
// Pieces
// ---------------------------------------------------------------------------

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.textDark, size: 24),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final RecipeMatch match;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onTap;

  const _MatchCard({
    required this.match,
    required this.saved,
    required this.onSave,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final recipe = match.recipe;
    final missing = match.missing.length;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: Image.asset(
                    recipe.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.orangeTint,
                      child: Icon(Icons.restaurant_rounded,
                          size: 48, color: AppColors.primary),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  top: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.forest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${match.percent}% match',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: ValueListenableBuilder<UserProfile>(
                    valueListenable: AppSettings.profile,
                    builder: (context, profile, _) {
                      final flagged =
                          flaggedAllergens(recipe, profile).isNotEmpty;
                      return Stack(
                        children: [
                          if (flagged)
                            const Positioned(
                              right: 16,
                              top: 16,
                              child: AllergyWarningIcon(size: 44),
                            ),
                          Positioned(
                            right: 16,
                            // Slides down when the warning takes the corner.
                            top: flagged ? 68 : 16,
                            child: GestureDetector(
                              onTap: onSave,
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  saved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: AppColors.forest,
                                  size: 26,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded,
                          size: 20, color: AppColors.textBody),
                      const SizedBox(width: 8),
                      Text(
                        '${recipe.minutes} min · ${recipe.difficulty}',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: AppColors.textBody,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(Icons.check_rounded,
                          size: 20, color: AppColors.forest),
                      const SizedBox(width: 8),
                      Text(
                        '${match.matched.length} available',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: AppColors.forest,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Text(
                        missing == 0 ? 'Nothing missing' : '$missing missing',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: AppColors.primaryDark,
                        ),
                      ),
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
}