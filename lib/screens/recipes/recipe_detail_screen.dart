import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/allergen_flags.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../models/recipe.dart';
import '../../models/recipe_match.dart';
import '../../services/cookbook_service.dart';
import '../../widgets/section_header.dart';
import '../cooking/cooking_mode_screen.dart';

class RecipeDetailScreen extends StatelessWidget {
  final Recipe recipe;

  /// Pass this when opening from the results screen so we can show
  /// which ingredients you have and which are missing.
  final RecipeMatch? match;

  const RecipeDetailScreen({super.key, required this.recipe, this.match});

  bool _have(String name) =>
      match?.matched.any((m) => m.toLowerCase() == name.toLowerCase()) ??
          false;

  @override
  Widget build(BuildContext context) {
    final flagged = flaggedAllergens(recipe, AppSettings.profile.value);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (flagged.isNotEmpty) ...[
                    _buildAllergyBanner(flagged),
                    const SizedBox(height: 16),
                  ],
                  _buildTitleBlock(),
                  if (match != null) ...[
                    const SizedBox(height: 18),
                    _buildMatchBanner(),
                  ],
                  const SizedBox(height: 26),
                  const SectionHeader(title: 'Ingredients'),
                  const SizedBox(height: 12),
                  ..._buildIngredients(),
                  const SizedBox(height: 26),
                  const SectionHeader(title: 'Instructions'),
                  const SizedBox(height: 12),
                  ..._buildSteps(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CookingModeScreen(recipe: recipe),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded, size: 24),
              label: Text(
                'Start cooking',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 280,
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.cream,
      surfaceTintColor: Colors.transparent,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: CircleAvatar(
          backgroundColor: AppColors.white,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded,
                color: AppColors.forest, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      // Bookmark button: saves / removes this recipe from the Cookbook.
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: AppColors.white,
            child: ValueListenableBuilder<List<Recipe>>(
              valueListenable: CookbookService.saved,
              builder: (context, _, __) {
                final isSaved = CookbookService.isSaved(recipe);
                return IconButton(
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: AppColors.forest,
                    size: 22,
                  ),
                  onPressed: () {
                    final nowSaved = CookbookService.toggle(recipe);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(nowSaved
                              ? 'Saved to Cookbook'
                              : 'Removed from Cookbook'),
                        ),
                      );
                  },
                );
              },
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Image.asset(
          recipe.imagePath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.orangeTint,
            child: const Icon(Icons.restaurant_rounded,
                size: 64, color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  /// Shown at the top of the recipe, only for the user's own allergens.
  Widget _buildAllergyBanner(List<String> ids) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.error, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              allergenBannerText(ids),
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recipe.tag != null) ...[
          Text(
            recipe.tag!,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text(
          recipe.title,
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _metaChip(Icons.schedule_rounded, '${recipe.minutes} min'),
            _metaChip(Icons.bolt_rounded, recipe.difficulty),
            _metaChip(Icons.people_outline_rounded,
                '${recipe.servings} servings'),
          ],
        ),
        if (recipe.description.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            recipe.description,
            style: GoogleFonts.inter(
              fontSize: 15,
              height: 1.45,
              color: AppColors.textBody,
            ),
          ),
        ],
      ],
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.forest),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.forest,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchBanner() {
    final m = match!;
    final complete = m.missing.isEmpty;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: complete ? AppColors.greenTint : AppColors.orangeTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            complete ? Icons.check_circle_rounded : Icons.info_outline_rounded,
            color: complete ? AppColors.forest : AppColors.primaryDark,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  complete
                      ? 'You have everything you need'
                      : 'You have ${m.matched.length} of ${m.total} ingredients',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: complete ? AppColors.forest : AppColors.primaryDark,
                  ),
                ),
                if (!complete) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Missing: ${m.missing.join(', ')}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textBody,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildIngredients() {
    return [
      for (final name in recipe.ingredients)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _ingredientRow(name),
        ),
    ];
  }

  Widget _ingredientRow(String name) {
    final hasMatchInfo = match != null;
    final have = _have(name);

    IconData icon = Icons.circle;
    Color iconColor = AppColors.textHint;
    double iconSize = 8;
    if (hasMatchInfo) {
      icon = have ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded;
      iconColor = have ? AppColors.forest : AppColors.primaryDark;
      iconSize = 22;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: hasMatchInfo && !have
            ? Border.all(color: AppColors.primary.withOpacity(0.5))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Center(child: Icon(icon, size: iconSize, color: iconColor)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
          Text(
            recipe.amounts[name] ?? '',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textBody,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSteps() {
    return [
      for (var i = 0; i < recipe.steps.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.forest,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${i + 1}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    recipe.steps[i],
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      height: 1.45,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
    ];
  }
}