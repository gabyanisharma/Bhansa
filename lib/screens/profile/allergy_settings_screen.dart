import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';

class AllergySettingsScreen extends StatefulWidget {
  const AllergySettingsScreen({super.key});

  @override
  State<AllergySettingsScreen> createState() => _AllergySettingsScreenState();
}

class _AllergySettingsScreenState extends State<AllergySettingsScreen> {
  static const _common = [
    'Peanuts',
    'Tree nuts',
    'Milk',
    'Eggs',
    'Gluten',
    'Soy',
    'Fish',
    'Shellfish',
    'Sesame',
  ];

  final _ctrl = TextEditingController();
  late Set<String> _selected;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selected = {...AppSettings.allergies.value};
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get _changed {
    final saved = AppSettings.allergies.value;
    return saved.length != _selected.length || !saved.containsAll(_selected);
  }

  List<String> get _custom =>
      (_selected.where((a) => !_common.contains(a)).toList()..sort());

  void _toggleCommon(String name) {
    setState(() {
      if (!_selected.remove(name)) _selected.add(name);
    });
  }

  void _addCustom() {
    final raw = _ctrl.text.trim();

    if (raw.isEmpty) {
      setState(() => _error = 'Type an allergy to add');
      return;
    }
    if (raw.length < 2 || raw.length > 30) {
      setState(() => _error = 'Use 2 to 30 characters');
      return;
    }
    if (!RegExp(r"^[a-zA-Z][a-zA-Z\s\-']*$").hasMatch(raw)) {
      setState(() => _error = 'Use letters only');
      return;
    }

    final name = raw[0].toUpperCase() + raw.substring(1);
    final lower = name.toLowerCase();

    // Same as a common allergen? Just select that one.
    final preset = _common.where((c) => c.toLowerCase() == lower);
    if (preset.isNotEmpty) {
      setState(() {
        _selected.add(preset.first);
        _error = null;
        _ctrl.clear();
      });
      return;
    }

    if (_selected.any((a) => a.toLowerCase() == lower)) {
      setState(() => _error = 'Already in your list');
      return;
    }

    setState(() {
      _selected.add(name);
      _error = null;
      _ctrl.clear();
    });
  }

  void _removeCustom(String name) {
    setState(() => _selected.remove(name));
  }

  void _save() {
    AppSettings.allergies.value = {..._selected};
    Navigator.pop(context, true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _selected.isEmpty ? 'Allergies cleared' : 'Allergies saved',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.forest),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Allergy settings',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
        actions: [
          if (_selected.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _selected.clear()),
              child: Text(
                'Clear all',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  Text(
                    'Recipes with these ingredients will be hidden from your results.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.4,
                      color: AppColors.textBody,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel('COMMON ALLERGENS'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final name in _common)
                        _AllergyChip(
                          label: name,
                          selected: _selected.contains(name),
                          onTap: () => _toggleCommon(name),
                        ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  _sectionLabel('OTHER ALLERGIES'),
                  _buildAddRow(),
                  if (_custom.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final name in _custom)
                          _AllergyChip(
                            label: name,
                            selected: true,
                            onTap: () {},
                            onRemove: () => _removeCustom(name),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.orangeTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 20, color: AppColors.primaryDark),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Bhansa does its best to filter recipes, but always check ingredient labels if your allergy is serious.',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              height: 1.4,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _changed ? _save : null,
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
                  child: Text(
                    'Save allergies',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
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

  Widget _buildAddRow() {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _ctrl,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addCustom(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            style: GoogleFonts.inter(color: AppColors.textDark),
            decoration: InputDecoration(
              hintText: 'e.g. Mustard',
              hintStyle: GoogleFonts.inter(color: AppColors.textHint),
              errorText: _error,
              filled: true,
              fillColor: AppColors.white,
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              border: border(AppColors.border),
              enabledBorder: border(AppColors.border),
              focusedBorder: border(AppColors.primary),
              errorBorder: border(AppColors.error),
              focusedErrorBorder: border(AppColors.error),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 52,
          child: OutlinedButton(
            onPressed: _addCustom,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.forest,
              side: BorderSide(color: AppColors.forest),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              'Add',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: AppColors.textBody,
        ),
      ),
    );
  }
}

class _AllergyChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  const _AllergyChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.forest : AppColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.forest : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected && onRemove == null) ...[
              const Icon(Icons.check_rounded, size: 16, color: Colors.white),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textDark,
              ),
            ),
            if (onRemove != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onRemove,
                child: const Icon(Icons.close_rounded,
                    size: 18, color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }
}