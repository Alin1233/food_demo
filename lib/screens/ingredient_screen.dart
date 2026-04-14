import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_demo/providers/auth_provider.dart';
import 'package:food_demo/providers/ingredient_provider.dart';
import 'package:food_demo/screens/recipes_screen.dart';
import 'package:food_demo/screens/favorites_screen.dart';
import 'package:food_demo/widgets/debug_logs_viewer.dart';
import 'package:image_picker/image_picker.dart';

class IngredientScreen extends ConsumerWidget {
  const IngredientScreen({super.key});

  void _showEditDialog(BuildContext context, WidgetRef ref, int index, String currentName) {
    final TextEditingController controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Ingredient'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Ingredient Name"),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                ref.read(ingredientProvider.notifier).updateIngredientName(index, controller.text);
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Ingredient'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: "Enter new ingredient"),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                ref.read(ingredientProvider.notifier).addManualIngredient(controller.text);
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ingredientProvider);
    final notifier = ref.read(ingredientProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ingredient AI"),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FavoritesScreen()),
              );
            },
            tooltip: 'My Favorites',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
            },
            tooltip: 'Sign out',
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Image Preview
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              color: Colors.black12,
              child: state.selectedImage == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_search, size: 64, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("Select or take a photo"),
                      ],
                    )
                  : Image.file(state.selectedImage!, fit: BoxFit.contain),
            ),
          ),

          // 2. Results Area
          Expanded(
            flex: 7,
            child: Container(
              padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Ingredients (${state.ingredients.length})",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showAddDialog(context, ref),
                        icon: const Icon(Icons.add),
                        label: const Text("Add"),
                      )
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Content
                  if (state.isLoading)
                    const Expanded(child: Center(child: CircularProgressIndicator()))
                  else if (state.ingredients.isEmpty && state.selectedImage == null)
                    const Expanded(child: Center(child: Text("Waiting for image...")))
                  else
                    Expanded(
                      child: Column(
                        children: [
                          if (state.ingredients.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Text("No ingredients added yet."),
                            ),
                          Expanded(
                            child: ListView.builder(
                              itemCount: state.ingredients.length,
                              itemBuilder: (context, index) {
                                final ing = state.ingredients[index];
                                return Card(
                                  elevation: 0,
                                  color: Colors.deepOrange.withOpacity(0.05),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.check_circle,
                                      color: Colors.deepOrange,
                                    ),
                                    title: Text(ing.name),
                                    subtitle: Text(
                                      "Confidence: ${(ing.confidence * 100).toStringAsFixed(0)}%",
                                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, size: 20, color: Colors.blueGrey),
                                          onPressed: () => _showEditDialog(context, ref, index, ing.name),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, size: 20, color: Colors.redAccent),
                                          onPressed: () => notifier.removeIngredient(index),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          // Find Recipes Button
                          if (state.ingredients.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12.0),
                              child: SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const RecipesScreen()),
                                    );
                                  },
                                  icon: const Icon(Icons.restaurant),
                                  label: const Text(
                                    "Find Recipes",
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepOrange,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 80), // Prevent FAB overlap
                        ],
                      ),
                    ),
                  DebugLogsViewer(logs: state.debugLogs),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            FloatingActionButton.extended(
              heroTag: "btn1",
              onPressed: () => notifier.pickImage(ImageSource.gallery),
              label: const Text("Upload"),
              icon: const Icon(Icons.photo_library),
              backgroundColor: Colors.white,
              foregroundColor: Colors.deepOrange,
            ),
            FloatingActionButton.extended(
              heroTag: "btn2",
              onPressed: () => notifier.pickImage(ImageSource.camera),
              label: const Text("Camera"),
              icon: const Icon(Icons.camera_alt),
              backgroundColor: Colors.deepOrange,
              foregroundColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
