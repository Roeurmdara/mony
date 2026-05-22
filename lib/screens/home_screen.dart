import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/category.dart';
import '../models/meal.dart';
import '../providers/app_providers.dart';
import '../widgets/meal_card.dart';
import '../widgets/section_header.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final randomMealAsync = ref.watch(randomMealProvider);
    final popularMealsAsync = ref.watch(popularMealsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final areasAsync = ref.watch(areasProvider);

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(greeting + ', Chef! 👨‍🍳',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('What would you like to cook?',
                style: TextStyle(fontSize: 13, color: AppTheme.textGray)),
          ],
        ),
        toolbarHeight: 72,
      ),
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          ref.invalidate(allMealsProvider);
          ref.invalidate(randomMealProvider);
          ref.invalidate(popularMealsProvider);
          ref.invalidate(categoriesProvider);
          ref.invalidate(areasProvider);
        },
        child: CustomScrollView(
          slivers: [
            // ─── Random Meal Card (Featured) ─────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: randomMealAsync.when(
                  data: (meal) =>
                      meal != null ? _FeaturedCard(meal: meal) : const SizedBox(),
                  loading: () => _shimmerBox(height: 200),
                  error: (e, _) => _ErrorCard(message: e.toString()),
                ),
              ),
            ),

            // ─── Popular Meals ────────────────────────────────────────────
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Popular Meals 🔥',
                onSeeAll: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MealListScreen(title: 'Popular Meals'),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: popularMealsAsync.when(
                data: (meals) => _HorizontalMealList(meals: meals),
                loading: () => _shimmerBox(height: 200, margin: 16),
                error: (e, _) => _ErrorCard(message: e.toString()),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ─── Categories ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: SectionHeader(title: 'Categories 🍱'),
            ),
            SliverToBoxAdapter(
              child: categoriesAsync.when(
                data: (cats) => _CategoryList(categories: cats),
                loading: () => _shimmerBox(height: 110, margin: 16),
                error: (e, _) => _ErrorCard(message: e.toString()),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ─── Cuisines / Areas ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: SectionHeader(title: 'Cuisines 🌍'),
            ),
            SliverToBoxAdapter(
              child: areasAsync.when(
                data: (areas) => _AreaChips(areas: areas),
                loading: () => _shimmerBox(height: 50, margin: 16),
                error: (e, _) => const SizedBox(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox({required double height, double margin = 0}) {
    return Container(
      height: height,
      margin: EdgeInsets.symmetric(horizontal: margin, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

// ─── Featured / Random Meal Card ──────────────────────────────────────────────

class _FeaturedCard extends StatelessWidget {
  final Meal meal;
  const _FeaturedCard({required this.meal});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)),
      ),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: meal.strMealThumb ?? '',
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    Container(color: Colors.grey.shade200),
                errorWidget: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.restaurant, size: 60),
                ),
              ),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.75),
                    ],
                  ),
                ),
              ),
              // Labels
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '🎲 Random Pick',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              Positioned(
                bottom: 14,
                left: 14,
                right: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.strMeal,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (meal.strArea != null || meal.strCategory != null)
                      Text(
                        [meal.strCategory, meal.strArea]
                            .whereType<String>()
                            .join(' · '),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Horizontal Meal List ─────────────────────────────────────────────────────

class _HorizontalMealList extends StatelessWidget {
  final List<Meal> meals;
  const _HorizontalMealList({required this.meals});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: meals.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final meal = meals[index];
          return MealCard(
            meal: meal,
            width: 155,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)),
            ),
          );
        },
      ),
    );
  }
}

// ─── Category List ────────────────────────────────────────────────────────────

class _CategoryList extends StatelessWidget {
  final List<Category> categories;
  const _CategoryList({required this.categories});

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFFFEDE6),
      const Color(0xFFE8F5E9),
      const Color(0xFFE3F2FD),
      const Color(0xFFFFF8E1),
      const Color(0xFFF3E5F5),
      const Color(0xFFE0F7FA),
    ];

    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final color = colors[index % colors.length];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MealListScreen(
                  title: cat.strCategory,
                  filterType: FilterType.category,
                  filterValue: cat.strCategory,
                ),
              ),
            ),
            child: Container(
              width: 90,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  cat.strCategoryThumb != null
                      ? CachedNetworkImage(
                          imageUrl: cat.strCategoryThumb!,
                          width: 48,
                          height: 48,
                          fit: BoxFit.contain,
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.fastfood, size: 40),
                        )
                      : const Icon(Icons.fastfood, size: 40),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      cat.strCategory,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Area Chips ───────────────────────────────────────────────────────────────

class _AreaChips extends StatelessWidget {
  final List<String> areas;
  const _AreaChips({required this.areas});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: areas.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return ActionChip(
            label: Text(areas[index]),
            avatar: const Text('🌍', style: TextStyle(fontSize: 14)),
            backgroundColor: Colors.white,
            side: BorderSide(color: Colors.grey.shade300),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MealListScreen(
                  title: '${areas[index]} Cuisine',
                  filterType: FilterType.area,
                  filterValue: areas[index],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Error Card ───────────────────────────────────────────────────────────────

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Failed to load data. Check your API GUID.',
                style: TextStyle(color: Colors.red.shade700, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
