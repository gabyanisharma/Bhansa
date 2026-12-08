import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../models/ingredient.dart';
import '../../widgets/edit_ingredient_sheet.dart';
import '../recipes/recipe_results_screen.dart';

class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _nameFocus = FocusNode();

  static const _units = ['pcs', 'g', 'kg', 'ml', 'L', 'cup', 'tbsp', 'tsp'];
  String _unit = 'pcs';

  final List<Ingredient> _items = [];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  // ---------- Validation ----------
  String? _validateName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter an ingredient name';
    if (v.length < 2) return 'Name is too short';
    if (v.length > 40) return 'Name is too long';
    if (!RegExp(r"^[a-zA-Z][a-zA-Z\s\-']*$").hasMatch(v)) {
      return 'Use letters only';
    }
    final exists = _items.any((i) => i.name.toLowerCase() == v.toLowerCase());
    if (exists) return 'Already in your list';
    return null;
  }

  String? _validateQty(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter quantity';
    final n = double.tryParse(v);
    if (n == null) return 'Numbers only';
    if (n <= 0) return 'Must be above 0';
    if (n > 10000) return 'Too large';
    return null;
  }

  // ---------- Actions ----------
  String _capitalize(String s) {
    final t = s.trim();
    return t[0].toUpperCase() + t.substring(1);
  }

  void _addIngredient() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _items.add(Ingredient(
        name: _capitalize(_nameCtrl.text),
        quantity: double.parse(_qtyCtrl.text.trim()),
        unit: _unit,
      ));
    });

    _formKey.currentState!.reset();
    _nameCtrl.clear();
    _qtyCtrl.clear();
    _nameFocus.requestFocus();
  }

  void _removeIngredient(int index) {
    setState(() => _items.removeAt(index));
  }

  Future<void> _editIngredient(int index) async {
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

    if (updated != null) {
      setState(() => _items[index] = updated);
    }
  }

  void _findRecipes() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeResultsScreen(ingredients: List.of(_items)),
      ),
    );
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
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
          'Your ingredients',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: _buildInputCard(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _items.isEmpty ? _buildEmptyState() : _buildList(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _items.isEmpty ? null : _findRecipes,
                  icon: const Icon(Icons.auto_awesome, size: 20),
                  label: Text(
                    _items.isEmpty
                        ? 'Find recipes'
                        : 'Find recipes (${_items.length})',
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Ingredient'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameCtrl,
              focusNode: _nameFocus,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: _validateName,
              decoration: _decoration('e.g. Tomatoes'),
            ),
            const SizedBox(height: 14),
            _label('Quantity'),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _qtyCtrl,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _addIngredient(),
                    validator: _validateQty,
                    decoration: _decoration('e.g. 2'),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _unit,
                      items: _units
                          .map((u) => DropdownMenuItem(
                        value: u,
                        child: Text(u, style: GoogleFonts.inter()),
                      ))
                          .toList(),
                      onChanged: (v) => setState(() => _unit = v!),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _addIngredient,
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Add ingredient',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.forest,
                  side: const BorderSide(color: AppColors.forest),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: GoogleFonts.inter(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.textDark,
    ),
  );

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(color: AppColors.textHint),
      filled: true,
      fillColor: AppColors.white,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary),
      errorBorder: border(const Color(0xFFD64545)),
      focusedErrorBorder: border(const Color(0xFFD64545)),
    );
  }

  Widget _buildEmptyState() {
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
              child: const Icon(Icons.kitchen_outlined,
                  size: 38, color: AppColors.primaryDark),
            ),
            const SizedBox(height: 16),
            Text(
              'No ingredients yet',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Add what’s in your kitchen and we’ll find recipes you can cook right now.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final item = _items[i];
        return GestureDetector(
          onTap: () => _editIngredient(i),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: item.isLeftover
                        ? AppColors.orangeTint
                        : AppColors.greenTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.isLeftover ? Icons.recycling : Icons.eco_outlined,
                    size: 20,
                    color: item.isLeftover
                        ? AppColors.primaryDark
                        : AppColors.forest,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.name,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          if (item.isLeftover) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.orangeTint,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'LEFTOVER',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        '${item.quantityText} ${item.unit}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textBody,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      size: 20, color: AppColors.textHint),
                  onPressed: () => _editIngredient(i),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.textHint),
                  onPressed: () => _removeIngredient(i),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}