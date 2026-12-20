import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/app_colors.dart';
import '../../data/sample_recipes.dart';
import '../../models/recipe.dart';
import '../recipes/recipe_detail_screen.dart';

enum MealSlot { breakfast, lunch, dinner, snack }

String _slotLabel(MealSlot s) {
  switch (s) {
    case MealSlot.breakfast:
      return 'Breakfast';
    case MealSlot.lunch:
      return 'Lunch';
    case MealSlot.dinner:
      return 'Dinner';
    case MealSlot.snack:
      return 'Snack';
  }
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const List<String> _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday',
  ];
  static const List<String> _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  late DateTime _weekStart; // Monday of the week being shown
  late DateTime _selected;

  // The plan lives in memory for now. Key = 'yyyy-MM-dd'.
  final Map<String, Map<MealSlot, List<Recipe>>> _plan = {};

  // Items ticked off in the shopping list.
  final Set<String> _bought = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
    _weekStart = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  }

  // ---------------------------------------------------------------- helpers

  String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTime _dayOf(int i) =>
      DateTime(_weekStart.year, _weekStart.month, _weekStart.day + i);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _mealCount(DateTime d) {
    final day = _plan[_key(d)];
    if (day == null) return 0;
    return day.values.fold<int>(0, (sum, list) => sum + list.length);
  }

  String get _weekLabel {
    final end = _dayOf(6);
    if (_weekStart.month == end.month) {
      return '${_months[_weekStart.month - 1]} ${_weekStart.day} – ${end.day}';
    }
    return '${_months[_weekStart.month - 1]} ${_weekStart.day} – '
        '${_months[end.month - 1]} ${end.day}';
  }

  void _shiftWeek(int weeks) {
    setState(() {
      _weekStart = DateTime(
          _weekStart.year, _weekStart.month, _weekStart.day + 7 * weeks);
      _selected = _weekStart;
    });
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _addMeal(MealSlot slot, Recipe recipe) {
    final day = _plan.putIfAbsent(_key(_selected), () => {});
    final list = day.putIfAbsent(slot, () => []);
    if (list.any((r) => r.title == recipe.title)) {
      _snack('${recipe.title} is already in ${_slotLabel(slot)}');
      return;
    }
    setState(() => list.add(recipe));
    _snack('${recipe.title} added to ${_slotLabel(slot)}');
  }

  void _removeMeal(MealSlot slot, Recipe recipe) {
    setState(() {
      _plan[_key(_selected)]?[slot]?.remove(recipe);
    });
    _snack('${recipe.title} removed from the plan');
  }

  /// Every ingredient needed for the meals planned this week.
  /// Later this can subtract what the user already has.
  Map<String, List<String>> _shoppingItems() {
    final items = <String, List<String>>{};
    for (var i = 0; i < 7; i++) {
      final day = _plan[_key(_dayOf(i))];
      if (day == null) continue;
      for (final list in day.values) {
        for (final r in list) {
          for (final ing in r.ingredients) {
            final titles = items.putIfAbsent(ing, () => []);
            if (!titles.contains(r.title)) titles.add(r.title);
          }
        }
      }
    }
    return items;
  }

  // --------------------------------------------------------------- sheets

  Future<void> _openAddSheet() async {
    var slot = MealSlot.lunch;
    final picked = await showModalBottomSheet<(MealSlot, Recipe)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.75,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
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
                    'Add to your plan',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final s in MealSlot.values)
                        ChoiceChip(
                          label: Text(_slotLabel(s)),
                          selected: slot == s,
                          selectedColor: AppColors.forest,
                          labelStyle: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            color: slot == s
                                ? Colors.white
                                : AppColors.textDark,
                          ),
                          showCheckmark: false,
                          onSelected: (_) => setSheet(() => slot = s),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: allRecipes.length,
                      separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: AppColors.border),
                      itemBuilder: (_, i) {
                        final r = allRecipes[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: _Thumb(recipe: r, size: 48),
                          title: Text(
                            r.title,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          subtitle: Text(
                            '${r.minutes} min · ${r.difficulty}',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.textBody,
                            ),
                          ),
                          trailing: const Icon(Icons.add_circle_outline,
                              color: AppColors.forest),
                          onTap: () => Navigator.pop(ctx, (slot, r)),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (picked != null) _addMeal(picked.$1, picked.$2);
  }

  Future<void> _openShoppingList() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final items = _shoppingItems();
          final names = items.keys.toList();
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.7,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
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
                      'Shopping list',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.forest,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ingredients for the meals planned this week ($_weekLabel).',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textBody,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: names.isEmpty
                          ? Center(
                        child: Text(
                          'Plan a meal and its ingredients will appear here.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                              color: AppColors.textBody),
                        ),
                      )
                          : ListView.builder(
                        itemCount: names.length,
                        itemBuilder: (_, i) {
                          final name = names[i];
                          final done = _bought.contains(name);
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity:
                            ListTileControlAffinity.leading,
                            activeColor: AppColors.forest,
                            value: done,
                            onChanged: (v) {
                              setSheet(() {
                                if (v == true) {
                                  _bought.add(name);
                                } else {
                                  _bought.remove(name);
                                }
                              });
                              setState(() {});
                            },
                            title: Text(
                              name,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text(
                              'For ${items[name]!.join(', ')}',
                              style: GoogleFonts.inter(
                                fontSize: 12.5,
                                color: AppColors.textBody,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitleRow(),
              const SizedBox(height: 18),
              _buildWeekNav(),
              const SizedBox(height: 12),
              _buildDayStrip(),
              const SizedBox(height: 22),
              _buildDayHeader(),
              const SizedBox(height: 14),
              ..._buildMeals(),
              const SizedBox(height: 8),
              _buildAddButton(),
              const SizedBox(height: 22),
              _buildShoppingCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'THIS WEEK',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.3,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Meal planner',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: _openShoppingList,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.shopping_cart_outlined,
                color: AppColors.textDark, size: 24),
          ),
        ),
      ],
    );
  }

  Widget _buildWeekNav() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Previous week',
          onPressed: () => _shiftWeek(-1),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textBody),
        ),
        const SizedBox(width: 8),
        Text(
          _weekLabel,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Next week',
          onPressed: () => _shiftWeek(1),
          icon:
          const Icon(Icons.arrow_forward_rounded, color: AppColors.textBody),
        ),
      ],
    );
  }

  Widget _buildDayStrip() {
    return Row(
      children: [
        for (var i = 0; i < 7; i++) Expanded(child: _buildDayCell(i)),
      ],
    );
  }

  Widget _buildDayCell(int i) {
    final d = _dayOf(i);
    final selected = _isSameDay(d, _selected);
    final hasMeals = _mealCount(d) > 0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selected = d),
      child: Column(
        children: [
          Text(
            _dayLetters[i],
            style: GoogleFonts.inter(
              fontSize: 12.5,
              color: AppColors.textBody,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 42,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppColors.forest : Colors.transparent,
              borderRadius: BorderRadius.circular(21),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${d.day}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasMeals
                        ? (selected ? AppColors.gold : AppColors.primary)
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayHeader() {
    final count = _mealCount(_selected);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _weekdays[_selected.weekday - 1].toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${_months[_selected.month - 1]} ${_selected.day}',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
        Text(
          count == 1 ? '1 meal' : '$count meals',
          style: GoogleFonts.inter(fontSize: 13, color: AppColors.textBody),
        ),
      ],
    );
  }

  List<Widget> _buildMeals() {
    final day = _plan[_key(_selected)];
    final widgets = <Widget>[];
    if (_mealCount(_selected) == 0) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Text(
            'Nothing planned for this day yet. Tap "Add snack or meal" to plan something.',
            style: GoogleFonts.inter(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textBody,
            ),
          ),
        ),
      );
      return widgets;
    }
    for (final slot in MealSlot.values) {
      final list = day?[slot] ?? const <Recipe>[];
      if (list.isEmpty) continue;
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 8),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _slotLabel(slot).toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: AppColors.textBody,
                ),
              ),
            ],
          ),
        ),
      );
      for (final r in list) {
        widgets.add(_buildMealCard(slot, r));
        widgets.add(const SizedBox(height: 10));
      }
    }
    return widgets;
  }

  Widget _buildMealCard(MealSlot slot, Recipe r) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: r)),
        ),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _Thumb(recipe: r, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 15, color: AppColors.textBody),
                        const SizedBox(width: 4),
                        Text(
                          '${r.minutes} min',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textBody,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove from plan',
                onPressed: () => _removeMeal(slot, r),
                icon: const Icon(Icons.close_rounded,
                    color: AppColors.textBody, size: 22),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: _openAddSheet,
      child: CustomPaint(
        painter: _DashedBorderPainter(),
        child: Container(
          height: 54,
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, color: AppColors.forest),
              const SizedBox(width: 8),
              Text(
                'Add snack or meal',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShoppingCard() {
    final items = _shoppingItems();
    final names = items.keys.where((n) => !_bought.contains(n)).toList();
    final shown = names.take(3).toList();
    final more = names.length - shown.length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.forestLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shopping_cart_outlined,
                    color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SMART SHOPPING LIST',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      names.isEmpty
                          ? 'Nothing to buy yet'
                          : '${names.length} items needed',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (names.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final n in shown) _chip(n),
                if (more > 0) _chip('+$more more'),
              ],
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _openShoppingList,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.forest,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'View shopping list',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x66FFFFFF)),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(fontSize: 13, color: Colors.white),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small building blocks
// ---------------------------------------------------------------------------

class _Thumb extends StatelessWidget {
  final Recipe recipe;
  final double size;
  const _Thumb({required this.recipe, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          recipe.imagePath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppColors.greenTint,
            child: const Icon(Icons.restaurant_rounded,
                color: AppColors.forest),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD9CDB8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(14),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 11;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}