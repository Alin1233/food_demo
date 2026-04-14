import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:food_demo/models/recipe.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get uid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? get _favoritesRef {
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('favorites');
  }

  Future<void> saveRecipe(RecipeDetail recipe) async {
    final ref = _favoritesRef;
    if (ref == null) throw Exception("User not logged in");

    await ref.doc(recipe.id.toString()).set(recipe.toJson());
  }

  Future<void> removeRecipe(int recipeId) async {
    final ref = _favoritesRef;
    if (ref == null) throw Exception("User not logged in");

    await ref.doc(recipeId.toString()).delete();
  }

  Stream<List<RecipeDetail>> streamFavorites() {
    final ref = _favoritesRef;
    if (ref == null) return Stream.value([]); // Return empty if signed out

    return ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => RecipeDetail.fromJson(doc.data())).toList();
    });
  }
}
