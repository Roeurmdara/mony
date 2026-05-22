import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/meal.dart';
import '../models/category.dart';
import '../repositories/meal_repository.dart';
import '../core/database_helper.dart';

// ─── Repository ───────────────────────────────────────────────────────────────

final mealRepositoryProvider = Provider<MealRepository>((ref) {
  return MealRepository();
});

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

// ─── Meal Providers ───────────────────────────────────────────────────────────

final allMealsProvider = FutureProvider<List<Meal>>((ref) async {
  return ref.watch(mealRepositoryProvider).getMeals();
});

final popularMealsProvider = FutureProvider<List<Meal>>((ref) async {
  final meals = await ref.watch(allMealsProvider.future);
  return meals.take(12).toList();
});

final randomMealProvider = FutureProvider<Meal?>((ref) async {
  return ref.watch(mealRepositoryProvider).getRandomMeal();
});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(mealRepositoryProvider).getCategories();
});

final areasProvider = FutureProvider<List<String>>((ref) async {
  final meals = await ref.watch(allMealsProvider.future);
  final areas = meals
      .where((m) => m.strArea != null && m.strArea!.isNotEmpty)
      .map((m) => m.strArea!)
      .toSet()
      .toList()
    ..sort();
  return areas;
});

// ─── Explore Filter ───────────────────────────────────────────────────────────

final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final searchQueryProvider = StateProvider<String>((ref) => '');

final exploreMealsProvider = FutureProvider<List<Meal>>((ref) async {
  final category = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final repo = ref.watch(mealRepositoryProvider);

  final meals = await repo.getMeals(category: category);

  if (query.isEmpty) return meals;
  return meals.where((m) => m.strMeal.toLowerCase().contains(query)).toList();
});

// ─── Category / Area Filtered Lists (for MealListScreen) ─────────────────────

final categoryMealsProvider = FutureProvider.family<List<Meal>, String>(
  (ref, category) => ref.watch(mealRepositoryProvider).getMeals(category: category),
);

final areaMealsProvider = FutureProvider.family<List<Meal>, String>(
  (ref, area) => ref.watch(mealRepositoryProvider).getMeals(area: area),
);

// ─── Favourites ───────────────────────────────────────────────────────────────

final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<Meal>>(FavoritesNotifier.new);

class FavoritesNotifier extends AsyncNotifier<List<Meal>> {
  DatabaseHelper get _db => ref.read(databaseHelperProvider);

  @override
  Future<List<Meal>> build() => _db.getFavorites();

  Future<void> toggle(Meal meal) async {
    final isFav = await _db.isFavorite(meal.id);
    if (isFav) {
      await _db.deleteFavorite(meal.id);
    } else {
      await _db.insertFavorite(meal);
    }
    ref.invalidateSelf();
  }

  Future<bool> isFavorite(String id) => _db.isFavorite(id);
}
