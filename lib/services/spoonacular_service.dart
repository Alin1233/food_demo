import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:food_demo/models/recipe.dart';

class SpoonacularService {
  final String _baseUrl = 'https://api.spoonacular.com/recipes';

  // Spoonacular returns HTTP 402 (Payment Required) once the daily point
  // quota for a key is exhausted, and keeps returning it until the quota
  // resets. 429 (Too Many Requests) / 401 (invalid) mean the key is
  // unusable right now too. On any of these we rotate to the next key.
  static const Set<int> _blockedCodes = {401, 402, 429};

  // Which key we're currently using. Static so the choice is remembered
  // across the whole app session (the service is a singleton provider,
  // but this also survives hot reloads / new instances).
  static int _keyIndex = 0;

  static List<String>? _cachedKeys;

  /// Collects every Spoonacular key present in .env.
  /// Supports `SPOONACULAR_KEY` plus `SPOONACULAR_KEY_2`..`SPOONACULAR_KEY_N`.
  List<String> get _apiKeys {
    if (_cachedKeys != null) return _cachedKeys!;

    final keys = <String>[];
    void add(String? v) {
      final k = v?.trim();
      if (k != null && k.isNotEmpty && !keys.contains(k)) keys.add(k);
    }

    add(dotenv.env['SPOONACULAR_KEY']);
    // Pick up numbered variants: SPOONACULAR_KEY_1 ... SPOONACULAR_KEY_10
    for (var i = 1; i <= 10; i++) {
      add(dotenv.env['SPOONACULAR_KEY_$i']);
    }

    if (keys.isEmpty) {
      throw Exception(
        'No Spoonacular key found in .env '
        '(expected SPOONACULAR_KEY and/or SPOONACULAR_KEY_2..N).',
      );
    }

    _cachedKeys = keys;
    return keys;
  }

  /// Performs a GET, rotating through the available API keys whenever the
  /// current key is blocked/out of quota (402). Throws only when *every*
  /// key has been exhausted.
  Future<http.Response> _getWithKeyRotation(
    Uri Function(String apiKey) buildUrl,
  ) async {
    final keys = _apiKeys;

    // Try each key at most once, starting from the last known good index.
    for (var attempt = 0; attempt < keys.length; attempt++) {
      final key = keys[_keyIndex];
      final response = await http.get(buildUrl(key));

      if (_blockedCodes.contains(response.statusCode)) {
        // Current key is out of quota / blocked -> advance and retry.
        _keyIndex = (_keyIndex + 1) % keys.length;
        continue;
      }

      // Usable response (2xx or a non-quota error) -> return as-is.
      return response;
    }

    throw Exception(
      'All ${keys.length} Spoonacular API key(s) are out of quota or blocked '
      '(HTTP 402). Try again after the daily quota resets or add more keys.',
    );
  }

  Future<List<RecipeSummary>> findByIngredients(List<String> ingredients) async {
    final query = ingredients.map((i) => Uri.encodeComponent(i)).join(',+');

    final response = await _getWithKeyRotation(
      (apiKey) => Uri.parse(
        '$_baseUrl/findByIngredients?ingredients=$query&number=10&apiKey=$apiKey',
      ),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => RecipeSummary.fromJson(json)).toList();
    } else {
      throw Exception(
        'Failed to load recipes: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<RecipeDetail> getRecipeInformation(int id) async {
    final response = await _getWithKeyRotation(
      (apiKey) => Uri.parse('$_baseUrl/$id/information?apiKey=$apiKey'),
    );

    if (response.statusCode == 200) {
      return RecipeDetail.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Failed to load recipe details: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
