import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../core/app_settings.dart';
import '../../models/recipe.dart';

/// Finds a duration in a step, e.g. "simmer for 15 minutes" -> 900.
/// For ranges like "10 to 12 minutes" it uses the longer time.
int? parseStepSeconds(String text) {
  final m = RegExp(
    r'(\d+)(?:\s*(?:to|-)\s*(\d+))?\s*(minutes?|mins?|seconds?|secs?)',
    caseSensitive: false,
  ).firstMatch(text);
  if (m == null) return null;
  final n = int.parse(m.group(2) ?? m.group(1)!);
  final unit = m.group(3)!.toLowerCase();
  return unit.startsWith('s') ? n : n * 60;
}

String _formatClock(int seconds) {
  final m = (seconds ~/ 60).toString().padLeft(2, '0');
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

String _formatLabel(int seconds) {
  if (seconds >= 60 && seconds % 60 == 0) return '${seconds ~/ 60} min';
  return '$seconds sec';
}

class CookingModeScreen extends StatefulWidget {
  final Recipe recipe;

  const CookingModeScreen({super.key, required this.recipe});

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  int _index = 0;
  bool _finished = false;
  String _level = AppSettings.cookingLevel.value;

  // Timer state
  Timer? _ticker;
  int? _timerStep; // which step the timer belongs to
  int _total = 0;
  int _remaining = 0;
  bool _running = false;

  List<String> get _steps => widget.recipe.steps;
  bool get _isLast => _index == _steps.length - 1;
  bool get _hasTimer => _timerStep != null;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // ---------- Navigation ----------
  void _next() {
    if (_isLast) {
      _clearTimer();
      setState(() => _finished = true);
    } else {
      setState(() => _index++);
    }
  }

  void _back() {
    if (_index > 0) setState(() => _index--);
  }

  // ---------- Timer ----------
  void _startTimer(int stepIndex, int seconds) {
    _ticker?.cancel();
    setState(() {
      _timerStep = stepIndex;
      _total = seconds;
      _remaining = seconds;
      _running = true;
    });
    _runTicker(stepIndex);
  }

  void _runTicker(int stepIndex) {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        setState(() {
          _remaining = 0;
          _running = false;
        });
        _alert(stepIndex);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _togglePause() {
    if (_timerStep == null || _remaining <= 0) return;
    if (_running) {
      _ticker?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _runTicker(_timerStep!);
    }
  }

  void _clearTimer() {
    _ticker?.cancel();
    if (!mounted) return;
    setState(() {
      _timerStep = null;
      _total = 0;
      _remaining = 0;
      _running = false;
    });
  }

  Future<void> _alert(int stepIndex) async {
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    if (!mounted) return;

    final addMore = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.alarm_on_rounded,
            size: 40, color: AppColors.primaryDark),
        title: Text(
          'Time’s up!',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
        content: Text(
          'The timer for step ${stepIndex + 1} has finished.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(color: AppColors.textBody),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Add 1 min',
                style: GoogleFonts.inter(color: AppColors.textBody)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Done',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (addMore == true) {
      _startTimer(stepIndex, 60);
    } else {
      _clearTimer();
    }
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
          icon: const Icon(Icons.close_rounded, color: AppColors.forest),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.recipe.title,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.forest,
          ),
        ),
      ),
      body: SafeArea(
        child: _steps.isEmpty
            ? _buildNoSteps()
            : (_finished ? _buildFinished() : _buildStep()),
      ),
    );
  }

  Widget _buildStep() {
    final progress = (_index + 1) / _steps.length;
    final stepSeconds = parseStepSeconds(_steps[_index]);
    final timerHere = _timerStep == _index;
    final tip = _level == 'Beginner' ? widget.recipe.beginnerTips[_index] : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STEP ${_index + 1} OF ${_steps.length}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
        _buildLevelBar(),
        if (_hasTimer)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: _buildTimerBanner(),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.forest,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${_index + 1}',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        _stepText(_index),
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ),
                  if (tip != null) ...[
                    const SizedBox(height: 14),
                    _buildTipBox(tip),
                  ],
                  if (stepSeconds != null && !timerHere) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: () => _startTimer(_index, stepSeconds),
                        icon: const Icon(Icons.timer_outlined, size: 22),
                        label: Text(
                          _hasTimer
                              ? 'Start timer here (${_formatLabel(stepSeconds)})'
                              : 'Start ${_formatLabel(stepSeconds)} timer',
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
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _index == 0 ? null : _back,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    foregroundColor: AppColors.forest,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Back',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _isLast ? 'Finish' : 'Next step',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Expert gets the short version. Beginner and Intermediate get the full step.
  String _stepText(int i) {
    if (_level == 'Expert' && widget.recipe.quickSteps.length == _steps.length) {
      return widget.recipe.quickSteps[i];
    }
    return _steps[i];
  }

  Widget _buildLevelBar() {
    const levels = ['Beginner', 'Intermediate', 'Expert'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          for (var i = 0; i < levels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _level = levels[i]);
                  AppSettings.cookingLevel.value = levels[i];
                },
                child: Container(
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _level == levels[i]
                        ? AppColors.forest
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _level == levels[i]
                          ? AppColors.forest
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    levels[i],
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _level == levels[i]
                          ? Colors.white
                          : AppColors.forest,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTipBox(String tip) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orangeTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline_rounded,
              size: 20, color: AppColors.primaryDark),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tip,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerBanner() {
    final fraction = _total == 0 ? 0.0 : _remaining / _total;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STEP ${(_timerStep ?? 0) + 1} TIMER'
                          '${_running ? '' : ' · PAUSED'}',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: AppColors.gold,
                      ),
                    ),
                    Text(
                      _formatClock(_remaining),
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _togglePause,
                icon: Icon(
                  _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              IconButton(
                onPressed: _clearTimer,
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white70, size: 24),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 6,
                backgroundColor: AppColors.forestLight,
                color: AppColors.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinished() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppColors.greenTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  size: 52, color: AppColors.forest),
            ),
            const SizedBox(height: 20),
            Text(
              'Enjoy your meal!',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You finished ${widget.recipe.title}.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: AppColors.textBody,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Back to recipe',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSteps() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Text(
          'This recipe has no steps yet.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 15, color: AppColors.textBody),
        ),
      ),
    );
  }
}