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
      final model = GenerativeModel(
        model: _modelId,
        apiKey: _apiKey,
        // Force valid, schema-shaped JSON instead of parsing free text.
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: Schema.array(
            items: Schema.object(
              properties: {
                'name': Schema.string(),
                'confidence': Schema.number(),
              },
              requiredProperties: ['name', 'confidence'],
            ),
          ),
        ),
      );

      List<int> imageBytes = await imageFile.readAsBytes();

      logger.info("Image Size: ${imageBytes.length} bytes");
      logger.info("Using Key: Key ${_apiKey.substring(0, 4)}...");

      final prompt = TextPart(
        'Identify the distinct food ingredients visible in this image. '
        'Use common, singular ingredient names (e.g. "tomato", "garlic"). '
        'Only include raw ingredients, not prepared dishes. '
        'Deduplicate the list. If no food is visible, return an empty list. '
        'For each ingredient include a "confidence" from 0.0 to 1.0 '
        'reflecting how clearly it can be identified.',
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
        // The schema guarantees a JSON array of {name, confidence}.
        final List<dynamic> jsonList = jsonDecode(response.text!);

        final ingredients = jsonList
            .map(
              (item) => Ingredient(
                name: (item['name'] ?? 'Unknown') as String,
                confidence: (item['confidence'] as num?)?.toDouble() ?? 0.0,
              ),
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
