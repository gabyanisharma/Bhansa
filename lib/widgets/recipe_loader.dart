import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';

/// Shows loading, error and empty states, then builds with the recipes.
class RecipeLoader extends StatefulWidget {
  final Widget Function(BuildContext context, List<Recipe> recipes) builder;

  const RecipeLoader({super.key, required this.builder});

  @override
  State<RecipeLoader> createState() => _RecipeLoaderState();
}

class _RecipeLoaderState extends State<RecipeLoader> {
  late Future<List<Recipe>> _future = RecipeService.getRecipes();

  void _retry() {
    setState(() {
      _future = RecipeService.getRecipes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Recipe>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Material(
            color: AppColors.cream,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
          );
        }

        final recipes = snapshot.data ?? [];
        if (snapshot.hasError || recipes.isEmpty) {
          return Material(
            color: AppColors.cream,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.hasError
                          ? 'Could not load recipes. Check your connection.'
                          : 'No recipes available yet.',
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: _retry,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return widget.builder(context, recipes);
      },
    );
  }
}