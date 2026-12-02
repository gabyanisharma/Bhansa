import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';

class AiAssistantCard extends StatelessWidget {
  final VoidCallback? onAddIngredients;

  const AiAssistantCard({super.key, this.onAddIngredients});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        color: AppColors.forest,
        child: Stack(
          children: [
            // Big soft circle behind the plate
            Positioned(
              right: -36,
              top: -28,
              child: Container(
                width: 190,
                height: 190,
                decoration: const BoxDecoration(
                  color: AppColors.forestLight,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Plate
            const Positioned(
              right: 22,
              top: 30,
              child: _Plate(),
            ),
            // Text content
            Padding(
              padding: EdgeInsets.fromLTRB(20, 24, width * 0.3, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome,
                          size: 14, color: AppColors.gold),
                      const SizedBox(width: 6),
                      Text(
                        'AI KITCHEN ASSISTANT',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'What’s in your\nkitchen?',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Add your ingredients and get recipes made for you.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.35,
                      color: const Color(0xFFD4DDD9),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: onAddIngredients,
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(
                      'Add ingredients',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple plate illustration made from shapes.
class _Plate extends StatelessWidget {
  const _Plate();

  Widget _leaf(double w, double h, double angle) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: const Color(0xFF4F8A57),
          borderRadius: BorderRadius.circular(h),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: const BoxDecoration(
        color: Color(0xFFF4E6D2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 82,
          height: 82,
          decoration: const BoxDecoration(
            color: Color(0xFFFDF6EC),
            shape: BoxShape.circle,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: -0.5,
                child: Container(
                  width: 52,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              Positioned(left: 18, top: 24, child: _leaf(16, 9, -0.5)),
              Positioned(right: 16, top: 34, child: _leaf(14, 8, 0.6)),
              Positioned(left: 30, bottom: 20, child: _leaf(16, 9, 0.2)),
            ],
          ),
        ),
      ),
    );
  }
}