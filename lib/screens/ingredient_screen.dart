import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_demo/providers/auth_provider.dart';
import 'package:food_demo/providers/ingredient_provider.dart';
import 'package:food_demo/widgets/debug_logs_viewer.dart';
import 'package:image_picker/image_picker.dart';

class IngredientScreen extends ConsumerWidget {
  const IngredientScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the unified state provided by the IngredientNotifier
    final state = ref.watch(ingredientProvider);
    final notifier = ref.read(ingredientProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ingredient AI"),
        actions: [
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
            flex: 4,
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
            flex: 6,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Detected Ingredients (${state.ingredients.length})",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Content
                  if (state.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (state.ingredients.isEmpty && state.selectedImage != null)
                    const Text("No ingredients found.")
                  else if (state.ingredients.isEmpty && state.selectedImage == null)
                    const Text("Waiting for image...")
                  else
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
                              trailing: Text(
                                "${(ing.confidence * 100).toStringAsFixed(0)}%",
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ),
                          );
                        },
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
