import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:food_demo/utils/debug_logger.dart';
import 'package:http/http.dart' as http;
import 'package:food_demo/models/ingredient.dart';

class ClarifaiService {
  static const String _hardcodedKey = '';

  String get _apiKey {
    if (_hardcodedKey.isNotEmpty) return _hardcodedKey;
    return dotenv.env['CLARIFAI_API_KEY'] ?? '';
  }

  static const String _modelId = 'food-item-recognition';
  static const String _apiUrl =
      'https://api.clarifai.com/v2/models/$_modelId/outputs';

  Future<({List<Ingredient> data, String logs})> identifyIngredients(
    File imageFile,
  ) async {
    final logger = DebugLogger();

    if (_apiKey.isEmpty) {
      return (data: <Ingredient>[], logs: "CRITICAL ERROR: API Key is empty.");
    }

    try {
      List<int> imageBytes = await imageFile.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      logger.info("Image Size: ${imageBytes.length} bytes");
      logger.info("Using Key: Key ${_apiKey.substring(0, 4)}...");

      final body = jsonEncode({
        "user_app_id": {"user_id": "clarifai", "app_id": "main"},
        "inputs": [
          {
            "data": {
              "image": {"base64": base64Image},
            },
          },
        ],
      });

      // 1. Log Request
      logger.logRequest(_apiUrl, "POST", body: "(Base64 Image Data)");

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Authorization': 'Key $_apiKey',
          'Content-Type': 'application/json',
        },
        body: body,
      );

      // 2. Log Response
      logger.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse['status']['code'] != 10000) {
          logger.info("Logic Error: ${jsonResponse['status']['description']}");
          return (data: <Ingredient>[], logs: logger.output);
        }

        final outputs = jsonResponse['outputs'] as List;
        if (outputs.isEmpty) return (data: <Ingredient>[], logs: logger.output);

        final concepts = outputs[0]['data']['concepts'] as List;
        final ingredients = concepts
            .map((c) => Ingredient.fromJson(c))
            .where(
              (i) =>
                  i.confidence >
                  0.25, //The trust the model has in the ingredient to change in function of desired accuracy
            )
            .toList();

        return (data: ingredients, logs: logger.output);
      } else {
        return (data: <Ingredient>[], logs: logger.output);
      }
    } catch (e) {
      logger.logError(e);
      return (data: <Ingredient>[], logs: logger.output);
    }
  }
}
