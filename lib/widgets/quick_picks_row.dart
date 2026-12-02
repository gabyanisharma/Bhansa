import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../models/quick_pick.dart';

const List<QuickPick> _picks = [
  QuickPick(
    label: 'Under 20 min',
    icon: Icons.schedule_rounded,
    background: AppColors.orangeTint,
    iconColor: AppColors.primaryDark,
  ),
  QuickPick(
    label: 'Healthy',
    icon: Icons.eco_outlined,
    background: AppColors.greenTint,
    iconColor: AppColors.forest,
  ),
  QuickPick(
    label: 'One pot',
    icon: Icons.soup_kitchen_outlined,
    background: AppColors.greenTint,
    iconColor: AppColors.forest,
  ),
  QuickPick(
    label: 'Snacks',
    icon: Icons.auto_awesome,
    background: AppColors.orangeTint,
    iconColor: AppColors.primaryDark,
  ),
];

class QuickPicksRow extends StatelessWidget {
  final ValueChanged<QuickPick>? onPickTap;

  const QuickPicksRow({super.key, this.onPickTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _picks
          .map((p) => _QuickPickItem(pick: p, onTap: () => onPickTap?.call(p)))
          .toList(),
    );
  }
}

class _QuickPickItem extends StatelessWidget {
  final QuickPick pick;
  final VoidCallback onTap;

  const _QuickPickItem({required this.pick, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: pick.background,
                shape: BoxShape.circle,
              ),
              child: Icon(pick.icon, size: 28, color: pick.iconColor),
            ),
            const SizedBox(height: 10),
            Text(
              pick.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.forest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}