import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../models/ingredient.dart';

class EditIngredientSheet extends StatefulWidget {
  final Ingredient ingredient;
  final List<String> otherNames; // names of the other items, for duplicate check

  const EditIngredientSheet({
    super.key,
    required this.ingredient,
    required this.otherNames,
  });

  @override
  State<EditIngredientSheet> createState() => _EditIngredientSheetState();
}

class _EditIngredientSheetState extends State<EditIngredientSheet> {
  static const _units = ['pcs', 'g', 'kg', 'ml', 'L', 'cup', 'tbsp', 'tsp'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _qtyCtrl;
  late String _unit;
  late bool _isLeftover;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.ingredient.name);
    _qtyCtrl = TextEditingController(text: widget.ingredient.quantityText);
    _unit = widget.ingredient.unit;
    _isLeftover = widget.ingredient.isLeftover;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter an ingredient name';
    if (v.length < 2) return 'Name is too short';
    if (v.length > 40) return 'Name is too long';
    if (!RegExp(r"^[a-zA-Z][a-zA-Z\s\-']*$").hasMatch(v)) {
      return 'Use letters only';
    }
    final exists = widget.otherNames
        .any((n) => n.toLowerCase() == v.toLowerCase());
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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameCtrl.text.trim();
    Navigator.pop(
      context,
      widget.ingredient.copyWith(
        name: name[0].toUpperCase() + name.substring(1),
        quantity: double.parse(_qtyCtrl.text.trim()),
        unit: _unit,
        isLeftover: _isLeftover,
      ),
    );
  }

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

  Widget _label(String text) => Text(
    text,
    style: GoogleFonts.inter(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.textDark,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Edit ingredient',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(height: 16),
              _label('Ingredient'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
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
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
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
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
                value: _isLeftover,
                onChanged: (v) => setState(() => _isLeftover = v),
                title: Text(
                  'Leftover ingredient',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                subtitle: Text(
                  'Use it up first when suggesting recipes',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textBody,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: AppColors.forest,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Save',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}