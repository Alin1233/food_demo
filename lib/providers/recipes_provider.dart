import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_demo/models/recipe.dart';
import 'package:food_demo/services/spoonacular_service.dart';

final spoonacularServiceProvider = Provider<SpoonacularService>((ref) {
  return SpoonacularService();
});

final recipesSuggestionsProvider = FutureProvider.family<List<RecipeSummary>, String>((ref, query) async {
  if (query.isEmpty) return [];
  
  final service = ref.watch(spoonacularServiceProvider);
  return service.findByIngredients(query.split(','));
});

final recipeDetailsProvider = FutureProvider.family<RecipeDetail, int>((ref, recipeId) async {
  final service = ref.watch(spoonacularServiceProvider);
  return service.getRecipeInformation(recipeId);
});
