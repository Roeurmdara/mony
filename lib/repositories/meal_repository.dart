import '../core/api_client.dart';
import '../models/meal.dart';
import '../models/category.dart';

class MealRepository {
  final _dio = ApiClient().dio;

  Future<List<Meal>> getMeals({String? category, String? area}) async {
    final query = <String, dynamic>{};
    if (category != null && category.isNotEmpty) query['category'] = category;
    if (area != null && area.isNotEmpty) query['area'] = area;

    final response = await _dio.get(
      '/meals',
      queryParameters: query.isNotEmpty ? query : null,
    );

    final data = response.data as List<dynamic>;
    return data
        .map((json) => Meal.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> getCategories() async {
    final response = await _dio.get('/categories');
    final data = response.data as List<dynamic>;
    return data
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Meal?> getMealById(String id) async {
    try {
      final response = await _dio.get('/meals/$id');
      if (response.data == null) return null;
      return Meal.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<Meal?> getRandomMeal() async {
    final meals = await getMeals();
    if (meals.isEmpty) return null;
    meals.shuffle();
    return meals.first;
  }
}
