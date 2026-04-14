import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_demo/models/ingredient.dart';
import 'package:food_demo/services/huggingface_service.dart';
import 'package:image_picker/image_picker.dart';

class IngredientState {
  final File? selectedImage;
  final List<Ingredient> ingredients;
  final bool isLoading;
  final String debugLogs;

  IngredientState({
    this.selectedImage,
    this.ingredients = const [],
    this.isLoading = false,
    this.debugLogs = "",
  });

  IngredientState copyWith({
    File? selectedImage,
    List<Ingredient>? ingredients,
    bool? isLoading,
    String? debugLogs,
  }) {
    return IngredientState(
      selectedImage: selectedImage ?? this.selectedImage,
      ingredients: ingredients ?? this.ingredients,
      isLoading: isLoading ?? this.isLoading,
      debugLogs: debugLogs ?? this.debugLogs,
    );
  }
}

class IngredientNotifier extends Notifier<IngredientState> {
  final HuggingFaceService _apiService = HuggingFaceService();
  final ImagePicker _picker = ImagePicker();

  @override
  IngredientState build() {
    return IngredientState();
  }

  void updateIngredientName(int index, String newName) {
    if (index < 0 || index >= state.ingredients.length) return;
    
    final updatedList = List<Ingredient>.from(state.ingredients);
    updatedList[index] = updatedList[index].copyWith(name: newName);
    
    state = state.copyWith(ingredients: updatedList);
  }

  void addManualIngredient(String name) {
    if (name.trim().isEmpty) return;
    
    final newIngredient = Ingredient(name: name.trim(), confidence: 1.0);
    final updatedList = List<Ingredient>.from(state.ingredients)..add(newIngredient);
    
    state = state.copyWith(ingredients: updatedList);
  }

  void removeIngredient(int index) {
    if (index < 0 || index >= state.ingredients.length) return;
    
    final updatedList = List<Ingredient>.from(state.ingredients)..removeAt(index);
    
    state = state.copyWith(ingredients: updatedList);
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 50,
        maxWidth: 800,
      );

      if (photo == null) return;

      final imageFile = File(photo.path);

      state = state.copyWith(
        selectedImage: imageFile,
        isLoading: true,
        ingredients: [],
        debugLogs: "Preparing request...",
      );

      final result = await _apiService.identifyIngredients(imageFile);

      state = state.copyWith(
        ingredients: result.data,
        debugLogs: result.logs,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        debugLogs: state.debugLogs + "\nUI Error: $e",
      );
    }
  }
}

final ingredientProvider = NotifierProvider<IngredientNotifier, IngredientState>(() {
  return IngredientNotifier();
});
