import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../models/recipe.dart';
import '../../models/recipe_collection.dart';
import '../../services/cookbook_service.dart';
import '../../widgets/collection_card.dart';
import '../../widgets/cookbook_sheets.dart';
import '../../widgets/saved_recipe_row.dart';
import '../recipes/recipe_detail_screen.dart';

class CookbookScreen extends StatefulWidget {
  const CookbookScreen({super.key});

  @override
  State<CookbookScreen> createState() => _CookbookScreenState();
}

class _CookbookScreenState extends State<CookbookScreen> {
  /// The collection currently filtering the saved list (null = show all).
  String? _selectedCollectionId;
  CookbookSort _sort = CookbookSort.newest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge(
            [CookbookService.saved, CookbookService.collections],
          ),
          builder: (context, _) {
            final saved = CookbookService.saved.value;
            final collections = CookbookService.collections.value;
            final selected = _selected(collections);
            final visible = _visible(saved, selected);

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(
                  child: _buildStats(saved.length, collections.length),
                ),
                SliverToBoxAdapter(
                  child: _buildCollections(collections, selected),
                ),
                SliverToBoxAdapter(child: _buildSavedHeader(selected)),
                if (visible.isEmpty)
                  SliverToBoxAdapter(child: _buildEmpty(selected != null))
                else
                  SliverList.separated(
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Divider(height: 1, color: AppColors.border),
                    ),
                    itemBuilder: (context, i) => _buildRow(context, visible[i]),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
    );
  }

  // ------------------------------------------------------------- logic

  RecipeCollection? _selected(List<RecipeCollection> collections) {
    for (final c in collections) {
      if (c.id == _selectedCollectionId) return c;
    }
    return null; // nothing selected, or the selected one was deleted
  }

  int _difficultyRank(String d) {
    switch (d.toLowerCase()) {
      case 'easy':
        return 0;
      case 'medium':
        return 1;
      case 'hard':
        return 2;
      default:
        return 3;
    }
  }

  List<Recipe> _visible(List<Recipe> saved, RecipeCollection? selected) {
    var list = [...saved]; // already newest first
    if (selected != null) {
      list = list.where((r) => selected.recipeTitles.contains(r.title)).toList();
    }
    switch (_sort) {
      case CookbookSort.newest:
        break;
      case CookbookSort.quickest:
        list.sort((a, b) => a.minutes.compareTo(b.minutes));
        break;
      case CookbookSort.easiest:
        list.sort((a, b) => _difficultyRank(a.difficulty)
            .compareTo(_difficultyRank(b.difficulty)));
        break;
    }
    return list;
  }

  void _createCollection() {
    showCollectionNameDialog(
      context,
      title: 'New collection',
      buttonLabel: 'Create',
      onSubmit: CookbookService.createCollection,
    );
  }

  Future<void> _openSort() async {
    final choice = await showSortSheet(context, _sort);
    if (choice != null && mounted) setState(() => _sort = choice);
  }

  // ---------------------------------------------------------------- UI

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR RECIPE LIBRARY',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'My Cookbook',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: AppColors.forest,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: IconButton(
              tooltip: 'New collection',
              icon: const Icon(Icons.add_rounded,
                  size: 28, color: AppColors.forest),
              onPressed: _createCollection,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(int savedCount, int collectionCount) {
    Widget stat(int value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 12, color: Colors.white70),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          stat(savedCount, 'Saved recipes'),
          Container(width: 1, height: 40, color: AppColors.forestLight),
          stat(collectionCount, 'Collections'),
        ],
      ),
    );
  }

  Widget _buildCollections(
      List<RecipeCollection> collections,
      RecipeCollection? selected,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Your collections',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppColors.forest,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => showManageCollectionsSheet(context),
                child: Text(
                  'Manage',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (collections.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text(
              'No collections yet. Tap the + button to create one.',
              style: GoogleFonts.inter(fontSize: 14, color: AppColors.textBody),
            ),
          )
        else
          SizedBox(
            height: CollectionCard.height + 8, // room for the shadow
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              itemCount: collections.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) {
                final c = collections[i];
                return CollectionCard(
                  collection: c,
                  recipes: CookbookService.recipesIn(c),
                  selected: selected?.id == c.id,
                  onTap: () => setState(() {
                    _selectedCollectionId = selected?.id == c.id ? null : c.id;
                  }),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildSavedHeader(RecipeCollection? selected) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Saved recipes',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppColors.forest,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _openSort,
                icon: const Icon(Icons.filter_list_rounded,
                    size: 20, color: AppColors.primaryDark),
                label: Text(
                  'Filter',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          if (selected != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Chip(
                label: Text('In ${selected.name}'),
                backgroundColor: AppColors.greenTint,
                side: BorderSide.none,
                onDeleted: () => setState(() => _selectedCollectionId = null),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, Recipe recipe) {
    return SavedRecipeRow(
      recipe: recipe,
      savedAt: CookbookService.savedAt(recipe),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipeDetailScreen(recipe: recipe),
          ),
        );
      },
      onAddToCollection: () => showAddToCollectionsSheet(context, recipe),
      onRemove: () {
        CookbookService.remove(recipe);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Removed ${recipe.title} from Cookbook')),
          );
      },
    );
  }

  Widget _buildEmpty(bool inCollection) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              color: AppColors.orangeTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bookmark_border_rounded,
                size: 38, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 16),
          Text(
            inCollection ? 'Nothing in this collection yet' : 'No saved recipes yet',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.forest,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            inCollection
                ? 'Tap the folder icon on a saved recipe to add it here.'
                : 'Tap the bookmark on any recipe to save it here.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textBody,
            ),
          ),
        ],
      ),
    );
  }
}