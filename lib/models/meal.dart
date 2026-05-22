class Meal {
  final String id;
  final String strMeal;
  final String? strCategory;
  final String? strArea;
  final String? strInstructions;
  final String? strMealThumb;
  final String? strTags;
  final String? strYoutube;
  final List<String> ingredients;
  final List<String> measures;

  const Meal({
    required this.id,
    required this.strMeal,
    this.strCategory,
    this.strArea,
    this.strInstructions,
    this.strMealThumb,
    this.strTags,
    this.strYoutube,
    this.ingredients = const [],
    this.measures = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <String>[];
    final measures = <String>[];

    final ingredientList = json['ingredients'];
    if (ingredientList is List) {
      for (final item in ingredientList) {
        if (item is Map) {
          final ingredient = item['ingredient']?.toString().trim();
          final measure = item['measure']?.toString().trim();
          if (ingredient != null && ingredient.isNotEmpty) {
            ingredients.add(ingredient);
            measures.add(measure ?? '');
          }
        }
      }
    }

    if (ingredients.isEmpty) {
      for (int i = 1; i <= 20; i++) {
        final ingredient = json['strIngredient$i']?.toString().trim();
        final measure = json['strMeasure$i']?.toString().trim();
        if (ingredient != null && ingredient.isNotEmpty) {
          ingredients.add(ingredient);
          measures.add(measure ?? '');
        }
      }
    }

    return Meal(
      id: json['id']?.toString() ?? json['idMeal']?.toString() ?? '',
      strMeal: json['strMeal']?.toString() ??
          json['meal']?.toString() ??
          'Unknown Meal',
      strCategory:
          json['strCategory']?.toString() ?? json['category']?.toString(),
      strArea: json['strArea']?.toString() ?? json['area']?.toString(),
      strInstructions: json['strInstructions']?.toString() ??
          json['instructions']?.toString(),
      strMealThumb:
          json['strMealThumb']?.toString() ?? json['meal_thumb']?.toString(),
      strTags: json['strTags']?.toString() ?? json['tags']?.toString(),
      strYoutube: json['strYoutube']?.toString() ?? json['youtube']?.toString(),
      ingredients: ingredients,
      measures: measures,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'strMeal': strMeal,
      'strCategory': strCategory ?? '',
      'strArea': strArea ?? '',
      'strInstructions': strInstructions ?? '',
      'strMealThumb': strMealThumb ?? '',
      'strTags': strTags ?? '',
      'strYoutube': strYoutube ?? '',
      'ingredients': ingredients.join('||'),
      'measures': measures.join('||'),
    };
  }

  static Meal fromDbMap(Map<String, dynamic> map) {
    return Meal(
      id: map['id']?.toString() ?? '',
      strMeal: map['strMeal']?.toString() ?? '',
      strCategory: _nullIfEmpty(map['strCategory']),
      strArea: _nullIfEmpty(map['strArea']),
      strInstructions: _nullIfEmpty(map['strInstructions']),
      strMealThumb: _nullIfEmpty(map['strMealThumb']),
      strTags: _nullIfEmpty(map['strTags']),
      strYoutube: _nullIfEmpty(map['strYoutube']),
      ingredients: _splitList(map['ingredients']),
      measures: _splitList(map['measures']),
    );
  }

  static String? _nullIfEmpty(dynamic value) {
    final s = value?.toString() ?? '';
    return s.isEmpty ? null : s;
  }

  static List<String> _splitList(dynamic value) {
    final s = value?.toString() ?? '';
    if (s.isEmpty) return [];
    return s.split('||').where((e) => e.isNotEmpty).toList();
  }

  List<MapEntry<String, String>> get ingredientMeasurePairs {
    final result = <MapEntry<String, String>>[];
    for (int i = 0; i < ingredients.length; i++) {
      result.add(
        MapEntry(ingredients[i], i < measures.length ? measures[i] : ''),
      );
    }
    return result;
  }
}
