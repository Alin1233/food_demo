import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:food_demo/utils/debug_logger.dart';
import 'package:http/http.dart' as http;
import 'package:food_demo/models/ingredient.dart';

class HuggingFaceService {
  String get _apiKey {
    return dotenv.env['HUGGINGFACE_API_KEY'] ?? '';
  }

  static const String _modelUrl =
      'https://router.huggingface.co/hf-inference/models/nateraw/food';

  Future<({List<Ingredient> data, String logs})> identifyIngredients(
    File imageFile,
  ) async {
    final logger = DebugLogger();

    if (_apiKey.isEmpty) {
      return (
        data: <Ingredient>[],
        logs: "CRITICAL ERROR: HUGGINGFACE_API_KEY is empty.",
      );
    }

    try {
      List<int> imageBytes = await imageFile.readAsBytes();

      logger.info("Image Size: ${imageBytes.length} bytes");
      logger.info("Using Key: Bearer ${_apiKey.substring(0, 4)}...");

      logger.logRequest(_modelUrl, "POST", body: "(Binary Image Data)");

      final response = await http.post(
        Uri.parse(_modelUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/octet-stream',
        },
        body: imageBytes,
      );

      logger.logResponse(response.statusCode, response.body);

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);

        final ingredients = jsonList
            .map(
              (item) => Ingredient.fromJson({
                'name': item['label'],
                'value': item['score'],
              }),
            )
            .where((i) => i.confidence > 0.25)
            .toList();

        return (data: ingredients, logs: logger.output);
      } else if (response.statusCode == 503) {
        logger.info(
          "Model is currently loading on HF servers. Please try again in ~10 seconds.",
        );
        return (data: <Ingredient>[], logs: logger.output);
      } else {
        return (data: <Ingredient>[], logs: logger.output);
      }
    } catch (e) {
      logger.logError(e);
      return (data: <Ingredient>[], logs: logger.output);
    }
  }
}
