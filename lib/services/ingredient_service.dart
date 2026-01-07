import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ingredient.dart';

class IngredientService {
  static const String _ingredientsKey = 'ingredients_list';

  // Save ingredients to SharedPreferences
  static Future<bool> saveIngredients(List<Ingredient> ingredients) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = ingredients.map((ingredient) => ingredient.toJson()).toList();
      return await prefs.setString(_ingredientsKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error saving ingredients: $e');
      return false;
    }
  }

  // Load ingredients from SharedPreferences
  static Future<List<Ingredient>> loadIngredients() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_ingredientsKey);
      
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => Ingredient.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error loading ingredients: $e');
      return [];
    }
  }

  // Clear all ingredients
  static Future<bool> clearIngredients() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_ingredientsKey);
    } catch (e) {
      print('Error clearing ingredients: $e');
      return false;
    }
  }
}

