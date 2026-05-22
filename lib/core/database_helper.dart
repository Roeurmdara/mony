import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class DatabaseHelper {
  static const _favoritesKey = 'favorite_meals';

  static DatabaseHelper? _instance;

  DatabaseHelper._();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._();
    return _instance!;
  }

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> insertFavorite(Meal meal) async {
    final prefs = await _prefs;
    final meals = await getFavorites();
    final updated = [
      for (final favorite in meals)
        if (favorite.id != meal.id) favorite,
      meal,
    ]..sort((a, b) => a.strMeal.compareTo(b.strMeal));

    await prefs.setString(
      _favoritesKey,
      jsonEncode(updated.map((meal) => meal.toDbMap()).toList()),
    );
  }

  Future<void> deleteFavorite(String id) async {
    final prefs = await _prefs;
    final meals = await getFavorites();
    final updated = meals.where((meal) => meal.id != id).toList();

    await prefs.setString(
      _favoritesKey,
      jsonEncode(updated.map((meal) => meal.toDbMap()).toList()),
    );
  }

  Future<List<Meal>> getFavorites() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_favoritesKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      final meals = decoded
          .whereType<Map>()
          .map((map) => Meal.fromDbMap(Map<String, dynamic>.from(map)))
          .where((meal) => meal.id.isNotEmpty)
          .toList()
        ..sort((a, b) => a.strMeal.compareTo(b.strMeal));

      return meals;
    } catch (_) {
      return [];
    }
  }

  Future<bool> isFavorite(String id) async {
    final meals = await getFavorites();
    return meals.any((meal) => meal.id == id);
  }
}
