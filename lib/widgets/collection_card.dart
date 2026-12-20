import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../models/recipe.dart';
import '../models/recipe_collection.dart';

/// A collection card: 3-photo collage, name and recipe count.
class CollectionCard extends StatelessWidget {
  final RecipeCollection collection;

  /// The saved recipes in this collection (the first 3 photos are used).
  final List<Recipe> recipes;
  final bool selected;
  final VoidCallback onTap;

  const CollectionCard({
    super.key,
    required this.collection,
    required this.recipes,
    required this.selected,
    required this.onTap,
  });

  static const double width = 230;
  static const double height = 172;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        // Orange border shows which collection is filtering the list.
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border:
          selected ? Border.all(color: AppColors.primary, width: 3) : null,
        ),
        child: Stack(
          children: [
            Positioned.fill(child: _collage()),
            // Dark gradient so the white text is readable on any photo.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xB3000000)],
                    stops: [0.45, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    collection.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    collection.countLabel,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white70,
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

  /// One big photo on the left, two stacked on the right.
  Widget _collage() {
    Recipe? at(int i) => i < recipes.length ? recipes[i] : null;
    return Row(
      children: [
        Expanded(flex: 3, child: _tile(at(0))),
        const SizedBox(width: 2),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Expanded(child: _tile(at(1))),
              const SizedBox(height: 2),
              Expanded(child: _tile(at(2))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(Recipe? recipe) {
    final placeholder = Container(
      color: AppColors.orangeTint,
      alignment: Alignment.center,
      child: const Icon(Icons.restaurant_rounded,
          size: 22, color: AppColors.primary),
    );
    if (recipe == null) return placeholder;
    return SizedBox.expand(
      child: Image.asset(
        recipe.imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      ),
    );
  }
}