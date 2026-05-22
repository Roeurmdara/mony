import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/meal.dart';
import '../providers/app_providers.dart';
import 'meal_detail_screen.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favAsync = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favourites ❤️'),
        automaticallyImplyLeading: false,
      ),
      body: favAsync.when(
        data: (meals) {
          if (meals.isEmpty) {
            return const _EmptyFavourites();
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: meals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _FavouriteTile(meal: meals[index]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _FavouriteTile extends ConsumerWidget {
  final Meal meal;
  const _FavouriteTile({required this.meal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: Key(meal.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline, color: Colors.red, size: 28),
            SizedBox(height: 4),
            Text('Remove', style: TextStyle(color: Colors.red, fontSize: 12)),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Remove Favourite?'),
            content:
                Text('Remove "${meal.strMeal}" from your favourites?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                style:
                    TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Remove'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref.read(favoritesProvider.notifier).toggle(meal);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${meal.strMeal} removed'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
      },
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MealDetailScreen(meal: meal),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              // Image
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(16)),
                child: CachedNetworkImage(
                  imageUrl: meal.strMealThumb ?? '',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      Container(color: Colors.grey.shade100),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey.shade100,
                    child: const Icon(Icons.restaurant, color: Colors.grey),
                  ),
                ),
              ),
              // Info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.strMeal,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      if (meal.strCategory != null)
                        Row(
                          children: [
                            const Icon(Icons.local_dining,
                                size: 13, color: AppTheme.textGray),
                            const SizedBox(width: 4),
                            Text(
                              meal.strCategory!,
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textGray),
                            ),
                          ],
                        ),
                      if (meal.strArea != null)
                        Row(
                          children: [
                            const Icon(Icons.flag_outlined,
                                size: 13, color: AppTheme.textGray),
                            const SizedBox(width: 4),
                            Text(
                              meal.strArea!,
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textGray),
                            ),
                          ],
                        ),
                      const SizedBox(height: 4),
                      Text(
                        '${meal.ingredients.length} ingredients',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.primary.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Icon(Icons.chevron_right, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFavourites extends StatelessWidget {
  const _EmptyFavourites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEDE6),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('❤️', style: TextStyle(fontSize: 56)),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Favourites Yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the heart icon on any recipe\nto save it here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppTheme.textGray, height: 1.5),
          ),
        ],
      ),
    );
  }
}
