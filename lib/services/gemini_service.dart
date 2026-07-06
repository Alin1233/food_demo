import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:food_demo/utils/debug_logger.dart';
import 'package:food_demo/models/ingredient.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  String get _apiKey {
    return dotenv.env['GEMINI_API_KEY'] ?? '';
  }

  static const String _modelId = 'gemini-2.5-flash';

  Future<({List<Ingredient> data, String logs})> identifyIngredients(
    File imageFile,
  ) async {
    final logger = DebugLogger();

    if (_apiKey.isEmpty) {
      return (
        data: <Ingredient>[],
        logs: "CRITICAL ERROR: GEMINI_API_KEY is empty.",
      );
    }

    try {
      final model = GenerativeModel(model: _modelId, apiKey: _apiKey);

      List<int> imageBytes = await imageFile.readAsBytes();

      logger.info("Image Size: ${imageBytes.length} bytes");
      logger.info("Using Key: Key ${_apiKey.substring(0, 4)}...");

      final prompt = TextPart(
        'Identify all the food ingredients in this image. '
        'Return a JSON list of objects, where each object has '
        'a "name" (string) representing the ingredient name, '
        'and a "value" (double) representing your confidence '
        'between 0.0 and 1.0. ONLY return the JSON list, nothing else.',
      );

      final imagePart = DataPart('image/jpeg', Uint8List.fromList(imageBytes));

      logger.logRequest(
        'Google Gemini API ($_modelId)',
        'generateContent',
        body: prompt.text,
      );

      final response = await model.generateContent([
        Content.multi([prompt, imagePart]),
      ]);

      logger.logResponse(200, response.text ?? 'Empty Response');

      if (response.text != null && response.text!.isNotEmpty) {
        String rawJson = response.text!;
        // Clean up markdown block if Gemini wraps it
        if (rawJson.startsWith('```json')) {
          rawJson = rawJson.replaceFirst('```json', '');
        }
        if (rawJson.startsWith('```')) {
          rawJson = rawJson.replaceFirst('```', '');
        }
        if (rawJson.endsWith('```')) {
          rawJson = rawJson.substring(0, rawJson.length - 3);
        }

        final List<dynamic> jsonList = jsonDecode(rawJson.trim());

        final ingredients = jsonList
            .map(
              (item) => Ingredient.fromJson({
                'name': item['name'],
                'value': item['value'],
              }),
            )
            .where((i) => i.confidence > 0.25)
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
