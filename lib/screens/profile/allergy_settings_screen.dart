import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../core/profile_options.dart';
import '../../services/profile_service.dart';

class AllergySettingsScreen extends StatefulWidget {
  const AllergySettingsScreen({super.key});

  @override
  State<AllergySettingsScreen> createState() => _AllergySettingsScreenState();
}

class _AllergySettingsScreenState extends State<AllergySettingsScreen> {
  // PLAN: Question 3 helper line
  static const _helper = 'Select all that apply.';
  // TODO wording: team to confirm
  static const _saveLabel = 'Save';
  static const _savedMsg = 'Saved';
  static const _failedMsg = 'Could not save. Please try again.';
  static const _otherHint = 'e.g. Mustard seed';
  static const _otherNeeded =
      'Add at least one allergen, or unselect Other';

  final _service = ProfileService();
  final _otherCtrl = TextEditingController();

  late final Set<String> _initial;
  late final List<String> _initialOthers;
  late Set<String> _selected;
  late List<String> _others;
  String? _otherError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = AppSettings.profile.value;
    _initial = decodeSelection(p.allergies);
    _initialOthers = [...p.otherAllergens];
    _selected = {..._initial};
    _others = [...p.otherAllergens];
  }

  @override
  void dispose() {
    _otherCtrl.dispose();
    super.dispose();
  }

  bool get _changed {
    if (!setEquals(_selected, _initial)) return true;
    // Typed "Other" allergens only count while "Other" is selected.
    final a = _selected.contains(kOtherId) ? ([..._others]..sort()) : <String>[];
    final b = _initial.contains(kOtherId) ? ([..._initialOthers]..sort()) : <String>[];
    return !listEquals(a, b);
  }

  /// Adds the text in the "Other" box. Returns false if it is invalid.
  bool _addOther() {
    final raw = _otherCtrl.text;
    if (raw.trim().isEmpty) return true;
    final error = validateOtherAllergen(raw, _others);
    if (error != null) {
      setState(() => _otherError = error);
      return false;
    }
    final text = raw.trim();
    setState(() {
      _others = [..._others, text[0].toUpperCase() + text.substring(1)];
      _otherError = null;
      _otherCtrl.clear();
    });
    return true;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_selected.contains(kOtherId)) {
      if (!_addOther()) return;
      if (_others.isEmpty) {
        setState(() => _otherError = _otherNeeded);
        return;
      }
    }
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await _service
          .saveAllergies(_selected, _others)
          .timeout(const Duration(seconds: 10));
      try {
        await AppSettings.reloadProfile();
      } catch (_) {
        // Saved already; the Profile screen refreshes next time it opens.
      }
      if (!mounted) return;
      nav.pop(true);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(_savedMsg)));
    } on ProfileException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text(_failedMsg)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.forest),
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
              onPressed: () => setState(() {
                _selected = <String>{};
                _others = <String>[];
                _otherCtrl.clear();
                _otherError = null;
              }),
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
                    _helper,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.4,
                      color: AppColors.textBody,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final a in kAllergenOptions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _OptionTile(
                        label: a.label,
                        selected: _selected.contains(a.id),
                        onTap: () => setState(
                                () => _selected = toggleOption(_selected, a.id)),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionTile(
                      label: 'None',
                      selected: _selected.contains(kNoneId),
                      onTap: () => setState(
                              () => _selected = toggleOption(_selected, kNoneId)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionTile(
                      label: 'Other',
                      selected: _selected.contains(kOtherId),
                      onTap: () => setState(
                              () => _selected = toggleOption(_selected, kOtherId)),
                    ),
                  ),
                  if (_selected.contains(kOtherId)) _buildOtherInput(),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.orangeTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            size: 20, color: AppColors.primaryDark),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            kAllergyNotice,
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
                  onPressed: (_changed && !_saving) ? _save : null,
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
                  child: _saving
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white),
                  )
                      : Text(
                    _saveLabel,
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

  Widget _buildOtherInput() {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            kOtherAllergenPrompt,
            style: GoogleFonts.inter(fontSize: 13, color: AppColors.textBody),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _otherCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addOther(),
                  onChanged: (_) {
                    if (_otherError != null) setState(() => _otherError = null);
                  },
                  style: GoogleFonts.inter(color: AppColors.textDark),
                  decoration: InputDecoration(
                    hintText: _otherHint,
                    hintStyle: GoogleFonts.inter(color: AppColors.textHint),
                    errorText: _otherError,
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 16),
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
                  onPressed: _addOther,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.forest,
                    side: const BorderSide(color: AppColors.forest),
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
          ),
          if (_others.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final name in _others)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.forest,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => setState(() => _others =
                              _others.where((o) => o != name).toList()),
                          child: const Icon(Icons.close_rounded,
                              size: 18, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.greenTint : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.forest : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                color: selected ? AppColors.forest : Colors.transparent,
                border: Border.all(
                  color: selected ? AppColors.forest : AppColors.textHint,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded,
                  size: 18, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}