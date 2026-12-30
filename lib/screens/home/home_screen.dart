import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../core/dietary_flags.dart';
import '../../models/recipe.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../widgets/ai_assistant_card.dart';
import '../../widgets/dietary_widgets.dart';
import '../../widgets/home_header.dart';
import '../../widgets/home_search_bar.dart';
import '../../widgets/quick_picks_row.dart';
import '../../widgets/recipe_card.dart';
import '../../widgets/recipe_list_tile.dart';
import '../../widgets/recipe_loader.dart';
import '../../widgets/section_header.dart';
import '../ingredients/ingredients_screen.dart';
import '../recipes/recipe_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _pad = 20;
  static const _suggestedTitles = ['Creamy Masoor Dal', 'Veg Jhol Momo'];
  static const _popularTags = {
    'Dal Bhat Tarkari': 'WEEKDAY FAVOURITE',
    'Aloo Tama Bodi': 'NEWARI CLASSIC',
    'Chatamari': 'STREET FOOD',
  };

  final _authService = AuthService();
  // Listens to the signed-in user so the name updates automatically
  // (e.g. right after registration, when the name is saved a moment later).
  late final Stream<User?> _userStream = _authService.userChanges;

  /// Full name saved at registration, or null if there isn't one.
  String? _fullName(User? user) {
    final name = user?.displayName?.trim();
    if (name == null || name.isEmpty) return null;
    return name;
  }

  /// First name for the welcome text. Falls back to "there".
  String _firstName(String? fullName) {
    if (fullName == null) return 'there';
    return fullName.split(RegExp(r'\s+')).first;
  }

  /// Initials for the avatar, e.g. "Aarya Sharma" -> "AS". Falls back to "U".
  String _initials(String? fullName) {
    if (fullName == null) return 'U';
    final parts = fullName.split(RegExp(r'\s+'));
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  void _openRecipe(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeDetailScreen(recipe: recipe),
      ),
    );
  }

  /// Shown instead of a blank space when a section has nothing to show.
  Widget _emptySection(UserProfile profile) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          hasDietPreference(profile)
              ? 'Nothing here fits your dietary preferences. '
              'See all recipes in Explore.'
              : 'No recipes to show right now.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textBody),
        ),
      ),
    );
  }

  Widget _buildSuggestions(List<Recipe> recipes, double cardWidth) {
    return ValueListenableBuilder<UserProfile>(
      valueListenable: AppSettings.profile,
      builder: (context, profile, _) {
        final suggestions = [
          for (final r in recipes)
            if (_suggestedTitles.contains(r.title) && fitsDiet(r, profile))
              r.copyWith(matchPercent: 92),
        ];
        if (suggestions.isEmpty) return _emptySection(profile);

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: _pad),
          itemCount: suggestions.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, i) => RecipeCard(
            recipe: suggestions[i],
            width: cardWidth,
            onTap: () => _openRecipe(suggestions[i]),
          ),
        );
      },
    );
  }

  Widget _buildPopular(List<Recipe> recipes) {
    return ValueListenableBuilder<UserProfile>(
      valueListenable: AppSettings.profile,
      builder: (context, profile, _) {
        final popular = [
          for (final title in _popularTags.keys)
            for (final r in recipes)
              if (r.title == title && fitsDiet(r, profile))
                r.copyWith(tag: _popularTags[title]),
        ];
        if (popular.isEmpty) return _emptySection(profile);

        return Column(
          children: [
            for (final r in popular) ...[
              RecipeListTile(recipe: r, onTap: () => _openRecipe(r)),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }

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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _pad),
                child: StreamBuilder<User?>(
                  stream: _userStream,
                  initialData: _authService.currentUser,
                  builder: (context, snapshot) {
                    final fullName = _fullName(snapshot.data);
                    return HomeHeader(
                      name: _firstName(fullName),
                      initials: _initials(fullName),
                    );
                  },
                ),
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

              const DietaryNotice(
                padding: EdgeInsets.fromLTRB(_pad, 16, _pad, 0),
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
                child: RecipeLoader(
                  builder: (context, recipes) =>
                      _buildSuggestions(recipes, cardWidth),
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
                child: RecipeLoader(
                  builder: (context, recipes) => _buildPopular(recipes),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}