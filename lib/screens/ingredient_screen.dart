import 'dart:io';

import 'package:flutter/material.dart';
import 'package:food_demo/models/ingredient.dart';
import 'package:food_demo/services/firebase_auth_service.dart';
import 'package:food_demo/services/huggingface_service.dart';
import 'package:food_demo/widgets/debug_logs_viewer.dart';
import 'package:image_picker/image_picker.dart';

class IngredientScreen extends StatefulWidget {
  const IngredientScreen({super.key});

  @override
  State<IngredientScreen> createState() => _IngredientScreenState();
}

class _IngredientScreenState extends State<IngredientScreen> {
  final HuggingFaceService _apiService = HuggingFaceService();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  List<Ingredient> _ingredients = [];
  bool _isLoading = false;
  String _debugLogs = "";

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 50,
        maxWidth: 800,
      );

      if (photo == null) return;

      setState(() {
        _selectedImage = File(photo.path);
        _isLoading = true;
        _ingredients = [];
        _debugLogs = "Preparing request...";
      });

      final result = await _apiService.identifyIngredients(_selectedImage!);

      if (mounted) {
        setState(() {
          _ingredients = result.data;
          _debugLogs = result.logs;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _debugLogs += "\nUI Error: $e";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ingredient AI"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuthService().signOut();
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
              child: _selectedImage == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_search, size: 64, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("Select or take a photo"),
                      ],
                    )
                  : Image.file(_selectedImage!, fit: BoxFit.contain),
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
                    "Detected Ingredients (${_ingredients.length})",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Content
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_ingredients.isEmpty && _selectedImage != null)
                    const Text("No ingredients found.")
                  else if (_ingredients.isEmpty && _selectedImage == null)
                    const Text("Waiting for image...")
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: _ingredients.length,
                        itemBuilder: (context, index) {
                          final ing = _ingredients[index];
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
                  DebugLogsViewer(logs: _debugLogs),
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
              onPressed: () => _pickImage(ImageSource.gallery),
              label: const Text("Upload"),
              icon: const Icon(Icons.photo_library),
              backgroundColor: Colors.white,
              foregroundColor: Colors.deepOrange,
            ),
            FloatingActionButton.extended(
              heroTag: "btn2",
              onPressed: () => _pickImage(ImageSource.camera),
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
