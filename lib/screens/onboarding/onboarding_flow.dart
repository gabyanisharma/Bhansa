import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/profile_options.dart';
import '../../services/profile_service.dart';

/// All screen text in one place.
/// Exact plan text is marked PLAN. Everything marked TODO wording is a
/// placeholder the team still has to confirm.
class _T {
  // PLAN: Question 1
  static const q1Prompt = 'How would you describe your cooking level?';
  static const q1Helper =
      "We'll use this to show recipes that suit you. You can change it anytime.";
  // PLAN: Question 2
  static const q2Prompt = 'Do you follow any dietary preferences?';
  static const q2Helper =
      "Select all that apply. We'll use this to suggest recipes you may like.";
  // PLAN: Question 3
  static const q3Prompt = 'Do you have any food allergies?';
  static const q3Helper = 'Select all that apply.';
  // PLAN
  static const skip = 'Skip for now';

  // TODO wording: team to confirm
  static const next = 'Next';
  static const review = 'Review';
  static const reviewTitle = 'Review your answers';
  static const reviewIntro = 'Check your answers. You can change any of them.';
  static const edit = 'Edit';
  static const skipped = 'Skipped';
  static const none = 'None';
  static const saveContinue = 'Save and continue';
  static const progress = 'Question'; // shown as "Question 1 of 3"
  static const otherHint = 'e.g. Mustard seed';
  static const add = 'Add';
  static const otherNeeded = 'Add at least one allergen, or unselect Other';
  static const saveFailed = 'Could not save. Please try again.';
  static const rowLevel = 'Cooking level';
  static const rowDiet = 'Dietary preferences';
  static const rowAllergy = 'Allergies';
}

class OnboardingFlow extends StatefulWidget {
  /// Called when onboarding is finished or closed. AuthGate then shows Home.
  final VoidCallback onFinished;
  const OnboardingFlow({super.key, required this.onFinished});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _service = ProfileService();
  final _otherCtrl = TextEditingController();

  int _step = 0; // 0,1,2 = questions, 3 = review
  bool _fromReview = false; // true while editing one answer from the review
  bool _busy = false;

  String? _level; // null = skipped
  Set<String> _diet = <String>{};
  Set<String> _allergies = <String>{};
  List<String> _others = <String>[];
  String? _otherError;

  @override
  void initState() {
    super.initState();
    // Onboarding counts as shown as soon as it appears (plan open item 4).
    _service.markOnboardingSeen().catchError((e) {
      debugPrint('Could not mark onboarding seen: $e');
    });
  }

  @override
  void dispose() {
    _otherCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- saving

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs a save with a loading state and a 10 second limit.
  Future<bool> _persist(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action().timeout(const Duration(seconds: 10));
      return true;
    } on ProfileException catch (e) {
      _toast(e.message);
      return false;
    } catch (_) {
      _toast(_T.saveFailed);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveQuestion(int q) {
    switch (q) {
      case 0:
        return _service.saveCookingLevel(_level);
      case 1:
        return _service.saveDietaryPreferences(_diet);
      default:
        return _service.saveAllergies(_allergies, _others);
    }
  }

  // ------------------------------------------------------------ navigation

  void _afterQuestion() {
    setState(() {
      if (_fromReview || _step == 2) {
        _step = 3;
        _fromReview = false;
      } else {
        _step++;
      }
    });
  }

  /// Adds the text in the "Other" field. Returns false if it is invalid.
  bool _addOther() {
    final raw = _otherCtrl.text;
    if (raw.trim().isEmpty) return true; // nothing to add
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

  Future<void> _onNext() async {
    if (_busy) return;
    if (_step == 2 && _allergies.contains(kOtherId)) {
      if (!_addOther()) return;
      if (_others.isEmpty) {
        setState(() => _otherError = _T.otherNeeded);
        return;
      }
    }
    final ok = await _persist(() => _saveQuestion(_step));
    if (ok && mounted) _afterQuestion();
  }

  Future<void> _onSkip() async {
    if (_busy) return;
    // Skipped = no answer stored for this question.
    setState(() {
      if (_step == 0) _level = null;
      if (_step == 1) _diet = <String>{};
      if (_step == 2) {
        _allergies = <String>{};
        _others = <String>[];
        _otherCtrl.clear();
        _otherError = null;
      }
    });
    final ok = await _persist(() => _saveQuestion(_step));
    if (ok && mounted) _afterQuestion();
  }

  void _onEdit(int question) {
    setState(() {
      _step = question;
      _fromReview = true;
    });
  }

  /// Saves the answers on the current question (if any), then leaves.
  Future<void> _close() async {
    if (_busy) return;
    if (_step < 3) {
      // Best effort: keep only what is valid.
      if (_step == 2) {
        _addOther();
        if (_allergies.contains(kOtherId) && _others.isEmpty) {
          _allergies = {..._allergies}..remove(kOtherId);
        }
      }
      final hasAnswer = _step == 0
          ? _level != null
          : _step == 1
          ? _diet.isNotEmpty
          : _allergies.isNotEmpty;
      if (hasAnswer) {
        await _persist(() => _saveQuestion(_step));
      }
    }
    try {
      await _service.markOnboardingSeen().timeout(const Duration(seconds: 5));
    } catch (_) {
      // Closing must never trap the user here.
    }
    if (mounted) widget.onFinished();
  }

  Future<void> _finish() async {
    if (_busy) return;
    final ok = await _persist(() async {
      await _service.saveCookingLevel(_level);
      await _service.saveDietaryPreferences(_diet);
      await _service.saveAllergies(_allergies, _others);
      await _service.markOnboardingSeen();
    });
    if (ok && mounted) widget.onFinished();
  }

  // -------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          backgroundColor: AppColors.cream,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded, color: AppColors.forest),
            onPressed: _busy ? null : _close,
          ),
          title: Text(
            _step < 3 ? '${_T.progress} ${_step + 1} of 3' : _T.reviewTitle,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.forest,
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    if (_step == 0) ..._buildQ1(),
                    if (_step == 1) ..._buildQ2(),
                    if (_step == 2) ..._buildQ3(),
                    if (_step == 3) ..._buildReview(),
                  ],
                ),
              ),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    final isReview = _step == 3;
    final canNext = switch (_step) {
      0 => _level != null,
      1 => _diet.isNotEmpty,
      2 => _allergies.isNotEmpty,
      _ => true,
    };
    final label = isReview
        ? _T.saveContinue
        : (_step == 2 && !_fromReview ? _T.review : _T.next);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: (_busy || !canNext) ? null : (isReview ? _finish : _onNext),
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
              child: _busy
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white),
              )
                  : Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (!isReview)
            TextButton(
              onPressed: _busy ? null : _onSkip,
              child: Text(
                _T.skip,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _heading(String prompt, String helper) => [
    Text(
      prompt,
      style: GoogleFonts.poppins(
        fontSize: 24,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: AppColors.forest,
      ),
    ),
    const SizedBox(height: 8),
    Text(
      helper,
      style: GoogleFonts.inter(
        fontSize: 14,
        height: 1.4,
        color: AppColors.textBody,
      ),
    ),
    const SizedBox(height: 20),
  ];

  // ---- Question 1: cooking level (single select, nothing pre-selected)
  List<Widget> _buildQ1() => [
    ..._heading(_T.q1Prompt, _T.q1Helper),
    for (final o in kCookingLevels)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _ChoiceTile(
          label: o.id,
          hint: o.description,
          selected: _level == o.id,
          multi: false,
          onTap: () => setState(() => _level = o.id),
        ),
      ),
  ];

  // ---- Question 2: dietary preferences (multi select, no "Other")
  List<Widget> _buildQ2() => [
    ..._heading(_T.q2Prompt, _T.q2Helper),
    for (final name in kDietaryOptions)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _ChoiceTile(
          label: name,
          selected: _diet.contains(name),
          multi: true,
          onTap: () => setState(() => _diet = toggleOption(_diet, name)),
        ),
      ),
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _ChoiceTile(
        label: _T.none,
        selected: _diet.contains(kNoneId),
        multi: true,
        onTap: () => setState(() => _diet = toggleOption(_diet, kNoneId)),
      ),
    ),
  ];

  // ---- Question 3: allergies (multi select, None, Other, notice)
  List<Widget> _buildQ3() => [
    ..._heading(_T.q3Prompt, _T.q3Helper),
    for (final a in kAllergenOptions)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _ChoiceTile(
          label: a.label,
          selected: _allergies.contains(a.id),
          multi: true,
          onTap: () => setState(
                  () => _allergies = toggleOption(_allergies, a.id)),
        ),
      ),
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _ChoiceTile(
        label: _T.none,
        selected: _allergies.contains(kNoneId),
        multi: true,
        onTap: () =>
            setState(() => _allergies = toggleOption(_allergies, kNoneId)),
      ),
    ),
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _ChoiceTile(
        label: 'Other',
        selected: _allergies.contains(kOtherId),
        multi: true,
        onTap: () =>
            setState(() => _allergies = toggleOption(_allergies, kOtherId)),
      ),
    ),
    if (_allergies.contains(kOtherId)) _buildOtherInput(),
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
  ];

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
                    hintText: _T.otherHint,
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
                    _T.add,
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

  // ---- Review screen
  List<Widget> _buildReview() {
    String dietText() {
      if (_diet.isEmpty) return _T.skipped;
      if (_diet.contains(kNoneId)) return _T.none;
      return (_diet.toList()..sort()).join(', ');
    }

    String allergyText() {
      if (_allergies.isEmpty) return _T.skipped;
      if (_allergies.contains(kNoneId)) return _T.none;
      final parts = <String>[
        for (final id in (_allergies.toList()..sort()))
          if (id != kOtherId) allergenLabel(id),
        if (_allergies.contains(kOtherId)) ..._others,
      ];
      return parts.join(', ');
    }

    return [
      Text(
        _T.reviewIntro,
        style: GoogleFonts.inter(
          fontSize: 14,
          height: 1.4,
          color: AppColors.textBody,
        ),
      ),
      const SizedBox(height: 20),
      _ReviewRow(
        label: _T.rowLevel,
        value: _level ?? _T.skipped,
        onEdit: () => _onEdit(0),
      ),
      _ReviewRow(
        label: _T.rowDiet,
        value: dietText(),
        onEdit: () => _onEdit(1),
      ),
      _ReviewRow(
        label: _T.rowAllergy,
        value: allergyText(),
        onEdit: () => _onEdit(2),
      ),
    ];
  }
}

// ---------------------------------------------------------------------------
// Small building blocks
// ---------------------------------------------------------------------------

class _ChoiceTile extends StatelessWidget {
  final String label;
  final String? hint;
  final bool selected;
  final bool multi; // true = check box look, false = radio look
  final VoidCallback onTap;

  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.multi,
    required this.onTap,
    this.hint,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  if (hint != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      hint!,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textBody,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: multi ? BoxShape.rectangle : BoxShape.circle,
                borderRadius: multi ? BorderRadius.circular(7) : null,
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

class _ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onEdit;

  const _ReviewRow({
    required this.label,
    required this.value,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBody,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            child: Text(
              _T.edit,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}