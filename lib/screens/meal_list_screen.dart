import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/meal.dart';
import '../providers/app_providers.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

enum FilterType { category, area, none }

class MealListScreen extends ConsumerWidget {
  final String title;
  final FilterType filterType;
  final String? filterValue;

  const MealListScreen({
    super.key,
    required this.title,
    this.filterType = FilterType.none,
    this.filterValue,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealsAsync = switch (filterType) {
      FilterType.category => ref.watch(categoryMealsProvider(filterValue ?? '')),
      FilterType.area => ref.watch(areaMealsProvider(filterValue ?? '')),
      FilterType.none => ref.watch(allMealsProvider),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: mealsAsync.when(
        data: (meals) {
          if (meals.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('🍽️', style: TextStyle(fontSize: 60)),
                  SizedBox(height: 12),
                  Text('No meals found',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: meals.length,
            itemBuilder: (context, index) {
              return MealCard(
                meal: meals[index],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MealDetailScreen(meal: meals[index]),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Error: $e', textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
