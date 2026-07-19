import 'dart:convert';
import 'package:http/http.dart' as http;

class MealDBService {
  Future<Map<String, dynamic>?> fetchRecipe(String mealName) async {
    try {
      final query = Uri.encodeComponent(mealName);
      final url = Uri.parse('https://www.themealdb.com/api/json/v1/1/search.php?s=$query');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] != null && data['meals'].isNotEmpty) {
          final meal = data['meals'][0];
          
          final List<String> ingredients = [];
          for (int i = 1; i <= 20; i++) {
            final ingredient = meal['strIngredient$i'];
            final measure = meal['strMeasure$i'];
            if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
              final cleanMeasure = (measure != null && measure.toString().trim().isNotEmpty) 
                  ? ' ($measure)' 
                  : '';
              ingredients.add('${ingredient.toString().trim()}$cleanMeasure');
            }
          }

          return {
            'recipe_title': meal['strMeal'],
            'ingredients': ingredients,
            'instructions': meal['strInstructions'] ?? '',
            'thumbnail': meal['strMealThumb'] ?? '',
          };
        }
      }
    } catch (_) {
      // Graceful fallback to null
    }
    return null;
  }
}
