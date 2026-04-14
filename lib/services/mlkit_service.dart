import 'dart:io';
import 'package:food_demo/utils/debug_logger.dart';
import 'package:food_demo/models/ingredient.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

class MLKitService {
  Future<({List<Ingredient> data, String logs})> identifyIngredients(
    File imageFile,
  ) async {
    final logger = DebugLogger();

    try {
      logger.info("Image Path: ${imageFile.path}");
      logger.info("Using Key: Built-in Offline Model");

      final inputImage = InputImage.fromFile(imageFile);

      // We use the default, built-in model (Base model)
      // It returns up to ~400 standard categories, which includes many foods.
      final options = ImageLabelerOptions(confidenceThreshold: 0.25);
      final imageLabeler = ImageLabeler(options: options);

      logger.logRequest(
        'Google ML Kit (Offline)',
        'processImage',
        body: "(Local Image Reference)",
      );

      final List<ImageLabel> labels = await imageLabeler.processImage(
        inputImage,
      );

      logger.logResponse(200, "Found ${labels.length} labels on-device.");

      final ingredients = labels.map((label) {
        return Ingredient.fromJson({
          'name': label.label,
          'value': label.confidence,
        });
      }).toList();

      // Clean up the labeler resource once done
      imageLabeler.close();

      return (data: ingredients, logs: logger.output);
    } catch (e) {
      logger.logError(e);
      return (data: <Ingredient>[], logs: logger.output);
    }
  }
}
