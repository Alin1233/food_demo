import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_demo/models/recipe.dart';
import 'package:food_demo/services/firestore_service.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

final favoritesStreamProvider = StreamProvider<List<RecipeDetail>>((ref) {
  final service = ref.watch(firestoreServiceProvider);
  return service.streamFavorites();
});
