import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/allergen_flags.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../models/ingredient.dart';
import '../../widgets/edit_ingredient_sheet.dart';
import '../recipes/recipe_results_screen.dart';

class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  static const _common = [
    'Tomato',
    'Onion',
    'Garlic',
    'Lentils',
    'Spinach',
    'Potato',
    'Rice',
    'Cauliflower',
    'Paneer',
    'Eggs',
    'Carrot',
    'Cabbage',
    'Ginger',
    'Chili',
    'Cumin',
    'Turmeric',
    'Cilantro',
    'Flour',
    'Rice flour',
    'Sesame',
    'Bamboo shoots',
    'Black-eyed peas',
  ];

  final _searchCtrl = TextEditingController();
  final List<Ingredient> _items = [];
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ---------- Logic ----------
  bool _isSelected(String name) =>
      _items.any((i) => i.name.toLowerCase() == name.toLowerCase());

  List<String> get _suggestions {
    final q = _query.trim().toLowerCase();
    return _common
        .where((n) =>
    !_isSelected(n) && (q.isEmpty || n.toLowerCase().contains(q)))
        .toList();
  }

  bool get _hasBadCharacters =>
      RegExp(r"[^a-zA-Z\s\-']").hasMatch(_query.trim());

  /// A typed name that isn't in the common list yet, if it's valid.
  String? get _customCandidate {
    final raw = _query.trim();
    if (raw.length < 2 || raw.length > 40 || _hasBadCharacters) return null;
    final lower = raw.toLowerCase();
    if (_common.any((c) => c.toLowerCase() == lower)) return null;
    if (_isSelected(raw)) return null;
    return raw[0].toUpperCase() + raw.substring(1);
  }

  void _add(String name) {
    if (_isSelected(name)) return;
    setState(() {
      _items.add(Ingredient(name: name, quantity: 1, unit: 'pcs'));
      _query = '';
      _searchCtrl.clear();
    });
  }

  void _submitSearch() {
    final custom = _customCandidate;
    if (custom != null) {
      _add(custom);
      return;
    }
    final matches = _suggestions;
    if (_query.trim().isNotEmpty && matches.isNotEmpty) _add(matches.first);
  }

  void _remove(int index) => setState(() => _items.removeAt(index));

  void _clearAll() => setState(() => _items.clear());

  Future<void> _edit(int index) async {
    final updated = await showModalBottomSheet<Ingredient>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditIngredientSheet(
        ingredient: _items[index],
        otherNames: [
          for (var i = 0; i < _items.length; i++)
            if (i != index) _items[i].name,
        ],
      ),
    );
    if (updated != null) setState(() => _items[index] = updated);
  }

  void _generate() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeResultsScreen(ingredients: List.of(_items)),
      ),
    );
  }

  void _voiceSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Voice input is coming soon')),
      );
  }

  // ---------- UI ----------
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
              child: ListView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                children: [
                  Text(
                    'STEP 1 OF 2',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'What do you have?',
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Add everything you’d like to use. Pantry basics like salt and oil are already included.',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      height: 1.45,
                      color: AppColors.textBody,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSearchField(),
                  if (_hasBadCharacters)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, left: 4),
                      child: Text(
                        'Use letters only',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 26),
                  _buildSelected(),
                  const SizedBox(height: 22),
                  _buildSuggestions(),
                ],
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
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
                'Your ingredients',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ),
            SizedBox(
              width: 64,
              child: TextButton(
                onPressed: _items.isEmpty ? null : _clearAll,
                child: Text(
                  'Clear',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _items.isEmpty
                        ? AppColors.textHint
                        : AppColors.forest,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: AppColors.textDark, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (_) => _submitSearch(),
              textInputAction: TextInputAction.done,
              style: GoogleFonts.inter(fontSize: 16, color: AppColors.textDark),
              decoration: InputDecoration(
                hintText: 'Search ingredients...',
                hintStyle: GoogleFonts.inter(
                  fontSize: 16,
                  color: AppColors.textHint,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          GestureDetector(
            onTap: _voiceSoon,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(Icons.mic_none_rounded,
                  color: AppColors.primary, size: 26),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelected() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Selected',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.forest,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${_items.length}',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_items.isEmpty)
          Text(
            'Nothing selected yet. Tap + on an ingredient below.',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textBody,
            ),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < _items.length; i++)
                _SelectedChip(
                  ingredient: _items[i],
                  allergyNote: ingredientAllergyNote(
                      _items[i].name, AppSettings.profile.value),
                  onTap: () => _edit(i),
                  onRemove: () => _remove(i),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildSuggestions() {
    final list = _suggestions;
    final custom = _customCandidate;
    final searching = _query.trim().isNotEmpty;

    final rows = <Widget>[];
    if (custom != null) {
      rows.add(_IngredientRow(
        name: 'Add “$custom”',
        styleIndex: 0,
        onAdd: () => _add(custom),
        showDivider: list.isNotEmpty,
      ));
    }
    for (var i = 0; i < list.length; i++) {
      rows.add(_IngredientRow(
        name: list[i],
        styleIndex: i,
        onAdd: () => _add(list[i]),
        showDivider: i != list.length - 1,
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          searching ? 'Matching ingredients' : 'Common in your kitchen',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 14),
        if (rows.isEmpty)
          Text(
            searching
                ? 'No matches. Check the spelling or try another name.'
                : 'You’ve added everything on our list.',
            style: GoogleFonts.inter(fontSize: 14, color: AppColors.textBody),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: rows),
          ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final count = _items.length;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      count == 0
                          ? 'No ingredients yet'
                          : '$count ${count == 1 ? 'ingredient' : 'ingredients'}',
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      count == 0 ? 'Add a few to begin' : 'Ready to discover',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textBody,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: count == 0 ? null : _generate,
                icon: const Icon(Icons.auto_awesome, size: 20),
                label: Text(
                  'Generate recipes',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.border,
                  disabledForegroundColor: AppColors.textHint,
                  elevation: 0,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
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

class _SelectedChip extends StatelessWidget {
  final Ingredient ingredient;
  final String? allergyNote;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _SelectedChip({
    required this.ingredient,
    required this.onTap,
    required this.onRemove,
    this.allergyNote,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 9, 9, 9),
        decoration: BoxDecoration(
          color: AppColors.greenTint,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: allergyNote != null
                ? AppColors.error
                : AppColors.forest.withOpacity(0.28),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ingredient.isLeftover) ...[
              Icon(Icons.recycling, size: 16, color: AppColors.primaryDark),
              const SizedBox(width: 6),
            ],
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ingredient.name,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.forest,
                  ),
                ),
                // Short note only. The search is never blocked.
                if (allergyNote != null)
                  Text(
                    allergyNote!,
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: onRemove,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppColors.forest,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded,
                    size: 15, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final String name;
  final int styleIndex;
  final VoidCallback onAdd;
  final bool showDivider;

  const _IngredientRow({
    required this.name,
    required this.styleIndex,
    required this.onAdd,
    required this.showDivider,
  });

  ({Color bg, Color fg, IconData icon}) _style() {
    final styles = [
      (
      bg: AppColors.orangeTint,
      fg: AppColors.primaryDark,
      icon: Icons.soup_kitchen_outlined,
      ),
      (
      bg: AppColors.greenTint,
      fg: AppColors.forest,
      icon: Icons.eco_outlined,
      ),
      (
      bg: AppColors.greenTint,
      fg: AppColors.forest,
      icon: Icons.soup_kitchen_outlined,
      ),
      (
      bg: AppColors.orangeTint,
      fg: AppColors.primaryDark,
      icon: Icons.eco_outlined,
      ),
    ];
    return styles[styleIndex % styles.length];
  }

  @override
  Widget build(BuildContext context) {
    final s = _style();
    return InkWell(
      onTap: onAdd,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: AppColors.border))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: s.bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(s.icon, color: s.fg, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                name,
                style: GoogleFonts.inter(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.greenTint,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_rounded, color: AppColors.forest, size: 26),
            ),
          ],
        ),
      ),
    );
  }
}