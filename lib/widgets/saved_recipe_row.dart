import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../models/recipe.dart';

/// One row in "Saved recipes": photo, title, "30 min · Easy", "Saved 2 days ago".
class SavedRecipeRow extends StatelessWidget {
  final Recipe recipe;
  final DateTime? savedAt;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final VoidCallback onAddToCollection;

  const SavedRecipeRow({
    super.key,
    required this.recipe,
    required this.savedAt,
    required this.onTap,
    required this.onRemove,
    required this.onAddToCollection,
  });

  String _savedAgo() {
    final t = savedAt;
    if (t == null) return 'Saved';
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'Saved just now';
    if (d.inMinutes < 60) return 'Saved ${d.inMinutes} min ago';
    if (d.inHours < 24) {
      return 'Saved ${d.inHours} ${d.inHours == 1 ? 'hour' : 'hours'} ago';
    }
    return 'Saved ${d.inDays} ${d.inDays == 1 ? 'day' : 'days'} ago';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 72,
                height: 72,
                child: Image.asset(
                  recipe.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.orangeTint,
                    child: const Icon(Icons.restaurant_rounded,
                        color: AppColors.primary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${recipe.minutes} min · ${recipe.difficulty}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textBody,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _savedAgo(),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Add to collection',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.create_new_folder_outlined,
                  color: AppColors.textHint),
              onPressed: onAddToCollection,
            ),
            IconButton(
              tooltip: 'Remove from Cookbook',
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.bookmark_rounded,
                  color: AppColors.forest),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}