import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_demo/models/recipe.dart';
import 'package:food_demo/providers/recipes_provider.dart';
import 'package:food_demo/providers/favorites_provider.dart';

class RecipeScreen extends ConsumerWidget {
  final int recipeId;
  final RecipeDetail? cachedRecipe;

  const RecipeScreen({super.key, required this.recipeId, this.cachedRecipe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // If we loaded this from favorites, completely bypass the API call!
    if (cachedRecipe != null) {
      return _buildDetail(context, ref, cachedRecipe!);
    }

    // Otherwise, request detailed instructions and ingredients from Spoonacular
    final recipeAsync = ref.watch(recipeDetailsProvider(recipeId));

    return Scaffold(
      body: recipeAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text('Failed to load recipe: $err')),
        data: (recipe) => _buildDetail(context, ref, recipe),
      ),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    WidgetRef ref,
    RecipeDetail recipe,
  ) {
    final ingredients = recipe.extendedIngredients;

    List<dynamic> steps = [];
    if (recipe.analyzedInstructions.isNotEmpty) {
      steps = recipe.analyzedInstructions[0]['steps'] ?? [];
    }

    // Watch our live Firestore stream to see if this recipe exists in favorites
    final favoritesAsync = ref.watch(favoritesStreamProvider);
    final isFavorite = favoritesAsync.maybeWhen(
      data: (favs) => favs.any((f) => f.id == recipe.id),
      orElse: () => false,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280.0,
            pinned: true,
            // Give the appbar a deeper color when collapsed
            backgroundColor: Theme.of(context).colorScheme.primary,
            actions: [
              // Wrap the heart icon in a distinct, dark semi-transparent circle!
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 6.0,
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.redAccent : Colors.white,
                      size: 26,
                    ),
                    onPressed: () async {
                      final service = ref.read(firestoreServiceProvider);
                      try {
                        if (isFavorite) {
                          await service.removeRecipe(recipe.id);
                          if (context.mounted)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Removed from favorites'),
                              ),
                            );
                        } else {
                          await service.saveRecipe(recipe);
                          if (context.mounted)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Saved to favorites!'),
                              ),
                            );
                        }
                      } catch (e) {
                        if (context.mounted)
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text('Error: $e')));
                      }
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              // Align title to bottom left naturally so it sits on the gradient
              titlePadding: const EdgeInsets.only(
                left: 16.0,
                bottom: 16.0,
                right: 60.0,
              ),
              title: Text(
                recipe.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.5,
                  shadows: [
                    Shadow(
                      color: Colors.black,
                      blurRadius: 4,
                      offset: Offset(1, 1),
                    ),
                  ],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  recipe.image.isNotEmpty
                      ? Image.network(
                          recipe.image,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              _buildImagePlaceholder(),
                        )
                      : _buildImagePlaceholder(),

                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                        stops: [0.6, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.timer, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        "Ready in ${recipe.readyInMinutes} minutes",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Ingredients",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  if (ingredients.isEmpty)
                    const Text("No ingredients listed.")
                  else
                    ...ingredients.map(
                      (ing) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "• ",
                              style: TextStyle(
                                fontSize: 18,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                ing['original'] ??
                                    ing['name'] ??
                                    'Unknown ingredient',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 32),
                  Text(
                    "Instructions",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  if (steps.isEmpty)
                    const Text("No instructions provided by the API.")
                  else
                    ...steps.map(
                      (stepMap) => Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              child: Text(
                                "${stepMap['number'] ?? '?'}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                stepMap['step'] ?? '',
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: Colors.grey[300],
      child: const Center(
        child: Icon(Icons.restaurant, size: 50, color: Colors.grey),
      ),
    );
  }
}
