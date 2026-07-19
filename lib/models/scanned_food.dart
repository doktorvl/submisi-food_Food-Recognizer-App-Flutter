import 'dart:convert';

class ScannedFood {
  final int id;
  final String name;
  final double confidence;
  final String imagePath; // Local file path or base64 data
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final String recipe;
  final List<String> ingredients;
  final String instructions;
  final String date;

  ScannedFood({
    required this.id,
    required this.name,
    required this.confidence,
    required this.imagePath,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.recipe,
    required this.ingredients,
    required this.instructions,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'confidence': confidence,
      'imagePath': imagePath,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'recipe': recipe,
      'ingredients': ingredients,
      'instructions': instructions,
      'date': date,
    };
  }

  factory ScannedFood.fromMap(Map<String, dynamic> map) {
    return ScannedFood(
      id: map['id'] ?? 0,
      name: map['name'] ?? '',
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
      imagePath: map['imagePath'] ?? '',
      calories: map['calories'] ?? 0,
      protein: map['protein'] ?? 0,
      carbs: map['carbs'] ?? 0,
      fat: map['fat'] ?? 0,
      recipe: map['recipe'] ?? '',
      ingredients: List<String>.from(map['ingredients'] ?? []),
      instructions: map['instructions'] ?? '',
      date: map['date'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory ScannedFood.fromJson(String source) => ScannedFood.fromMap(json.decode(source));
}
