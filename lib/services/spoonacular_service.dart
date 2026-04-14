import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:food_demo/models/recipe.dart';

class SpoonacularService {
  final String _baseUrl = 'https://api.spoonacular.com/recipes';
  
  String get _apiKey {
    final key = dotenv.env['SPOONACULAR_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception("SPOONACULAR_KEY is missing from .env");
    }
    return key;
  }

  Future<List<RecipeSummary>> findByIngredients(List<String> ingredients) async {
    final query = ingredients.map((i) => Uri.encodeComponent(i)).join(',+');
    final url = Uri.parse('$_baseUrl/findByIngredients?ingredients=$query&number=10&apiKey=$_apiKey');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => RecipeSummary.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load recipes: ${response.statusCode} - ${response.body}');
    }
  }

  Future<RecipeDetail> getRecipeInformation(int id) async {
    final url = Uri.parse('$_baseUrl/$id/information?apiKey=$_apiKey');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return RecipeDetail.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load recipe details: ${response.statusCode} - ${response.body}');
    }
  }
}
