import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme.dart';
import '../models/meal.dart';
import '../providers/app_providers.dart';

class MealDetailScreen extends ConsumerStatefulWidget {
  final Meal meal;
  const MealDetailScreen({super.key, required this.meal});

  @override
  ConsumerState<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends ConsumerState<MealDetailScreen> {
  bool _isFav = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkFav();
  }

  Future<void> _checkFav() async {
    final result =
        await ref.read(favoritesProvider.notifier).isFavorite(widget.meal.id);
    if (mounted) setState(() { _isFav = result; _loading = false; });
  }

  Future<void> _toggleFav() async {
    await ref.read(favoritesProvider.notifier).toggle(widget.meal);
    setState(() => _isFav = !_isFav);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFav ? '❤️ Added to Favourites' : '💔 Removed from Favourites',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _launchYoutube(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;
    final tags = meal.strTags
            ?.split(',')
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .toList() ??
        [];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ─── Header image with back + fav buttons ─────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppTheme.background,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.9),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.9),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          icon: Icon(
                            _isFav ? Icons.favorite : Icons.favorite_border,
                            color:
                                _isFav ? AppTheme.primary : AppTheme.textDark,
                          ),
                          onPressed: _toggleFav,
                        ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: meal.strMealThumb != null
                  ? CachedNetworkImage(
                      imageUrl: meal.strMealThumb!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: Colors.grey.shade200),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.restaurant, size: 80),
                      ),
                    )
                  : Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.restaurant, size: 80),
                    ),
            ),
          ),

          // ─── Content ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meal name
                  Text(
                    meal.strMeal,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category and area badges
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (meal.strCategory != null)
                        _Badge(
                          icon: Icons.local_dining,
                          label: meal.strCategory!,
                          color: const Color(0xFFFFEDE6),
                          textColor: AppTheme.primary,
                        ),
                      if (meal.strArea != null)
                        _Badge(
                          icon: Icons.flag_outlined,
                          label: meal.strArea!,
                          color: const Color(0xFFE3F2FD),
                          textColor: Colors.blue.shade700,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tags
                  if (tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: tags
                          .map(
                            (tag) => Chip(
                              label: Text(tag,
                                  style: const TextStyle(fontSize: 12)),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 0),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // YouTube button
                  if (meal.strYoutube != null &&
                      meal.strYoutube!.isNotEmpty) ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.play_circle_outline,
                            color: Colors.red),
                        label: const Text('Watch on YouTube',
                            style: TextStyle(color: AppTheme.textDark)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () => _launchYoutube(meal.strYoutube!),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Ingredients
                  if (meal.ingredients.isNotEmpty) ...[
                    const _SectionTitle('🧂 Ingredients'),
                    const SizedBox(height: 12),
                    ...meal.ingredientMeasurePairs.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500, fontSize: 14),
                              ),
                            ),
                            Text(
                              entry.value,
                              style: const TextStyle(
                                  color: AppTheme.textGray, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Instructions
                  if (meal.strInstructions != null &&
                      meal.strInstructions!.isNotEmpty) ...[
                    const _SectionTitle('📋 Instructions'),
                    const SizedBox(height: 12),
                    _InstructionSteps(instructions: meal.strInstructions!),
                    const SizedBox(height: 32),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper widgets ───────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.textDark,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color textColor;

  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: textColor, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _InstructionSteps extends StatelessWidget {
  final String instructions;
  const _InstructionSteps({required this.instructions});

  @override
  Widget build(BuildContext context) {
    // Split by newlines and filter empty lines
    final steps = instructions
        .split(RegExp(r'\r?\n'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: steps.asMap().entries.map((entry) {
        final i = entry.key;
        final step = entry.value;
        // Check if already numbered (starts with digit)
        final isNumbered = RegExp(r'^\d+[\.\)]').hasMatch(step);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isNumbered)
                Container(
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(right: 10, top: 1),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              Expanded(
                child: Text(step,
                    style: const TextStyle(fontSize: 14, height: 1.6)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
