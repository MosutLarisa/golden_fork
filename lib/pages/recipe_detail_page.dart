// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe_model.dart';
import '../models/category_model.dart';
import '../common/app_theme.dart';
import '../common/app_strings.dart';
import '../widgets/favorite_toggle_button.dart';
import '../widgets/recipe_step_timer.dart';
import '../utils/meal_plan_service.dart';
import 'cook_now_page.dart';

class RecipeDetailPage extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailPage({super.key, required this.recipe});

  void _showMealPlanDialog(BuildContext context) {
    final List<String> days = [
      'Luni',
      'Marți',
      'Miercuri',
      'Joi',
      'Vineri',
      'Sâmbătă',
      'Duminică',
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Planifică această masă",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Alege ziua în care dorești să gătești această rețetă:",
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: days
                    .map(
                      (day) => ActionChip(
                        label: Text(day),
                        backgroundColor: AppTheme.primary.withOpacity(0.1),
                        labelStyle: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                        onPressed: () async {
                          await MealPlanService.addToPlan(
                            day,
                            recipe.id,
                            recipe.title,
                          );
                          if (context.mounted) Navigator.pop(context);
                          // ignore: use_build_context_synchronously
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Planificat pentru $day!"),
                              backgroundColor: AppTheme.primary,
                            ),
                          );
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deleteRecipe(BuildContext context) async {
    final confirm =
        await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text(AppStrings.deleteRecipeTitle),
            content: const Text(AppStrings.deleteRecipeContent),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(AppStrings.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  AppStrings.delete,
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (confirm) {
      await FirebaseFirestore.instance
          .collection('recipes')
          .doc(recipe.id)
          .delete();
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppStrings.recipeDeleted)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => CookNowPage(recipe: recipe)),
        ),
        icon: const Icon(
          Icons.play_arrow_rounded,
          color: Colors.white,
          size: 30,
        ),
        label: const Text(
          "Gătește Acum",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: CustomScrollView(
        slivers: [
          _RecipeImageSliverAppBar(recipe: recipe),

          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TitleAndFavorite(recipe: recipe),
                  const SizedBox(height: 20),

                  _ActionButtonsRow(
                    onPlanTap: () => _showMealPlanDialog(context),
                    onDeleteTap: () => _deleteRecipe(context),
                  ),
                  const SizedBox(height: 25),

                  _RecipeStatsRow(recipe: recipe),
                  const SizedBox(height: 35),

                  const _SectionTitle(title: AppStrings.ingredientsTab),
                  const SizedBox(height: 15),

                  _InteractiveIngredientsSection(
                    ingredients: recipe.ingredients,
                  ),

                  const SizedBox(height: 30),
                  const _SectionTitle(title: AppStrings.stepsTab),
                  const SizedBox(height: 15),
                  _StepsSection(steps: recipe.steps),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET-URI EXTRASE ȘI MODERNIZATE
// ============================================================================

class _RecipeImageSliverAppBar extends StatelessWidget {
  final Recipe recipe;

  const _RecipeImageSliverAppBar({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 300,
      // Bara rămâne sus ca să ai mereu butonul de ieșire
      pinned: true,
      // Când poza se strânge, bara devine solidă (preia culoarea aplicației)
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,

      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.black45, // Cerculeț protector pentru contrast
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),

      flexibleSpace: FlexibleSpaceBar(
        background: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: recipe.id,
                child: recipe.image.startsWith('assets/')
                    ? Image.asset(recipe.image, fit: BoxFit.cover)
                    : Image.file(File(recipe.image), fit: BoxFit.cover),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black45,
                      Colors.transparent,
                      Colors.black87,
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButtonsRow extends StatelessWidget {
  final VoidCallback onPlanTap;
  final VoidCallback onDeleteTap;

  const _ActionButtonsRow({required this.onPlanTap, required this.onDeleteTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.calendar_month_rounded, size: 22),
            label: const Text(
              "Planifică Masa",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            onPressed: onPlanTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(color: Colors.redAccent, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 22),
            label: const Text(
              "Șterge",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            onPressed: onDeleteTap,
          ),
        ),
      ],
    );
  }
}

class _TitleAndFavorite extends StatelessWidget {
  final Recipe recipe;
  const _TitleAndFavorite({required this.recipe});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            recipe.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
        ),
        const SizedBox(width: 10),
        FavoriteToggleButton(recipeId: recipe.id),
      ],
    );
  }
}

class _RecipeStatsRow extends StatelessWidget {
  final Recipe recipe;
  const _RecipeStatsRow({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final category = AppCategories.list.firstWhere(
      (cat) => cat.id == recipe.categoryId,
      orElse: () => AppCategories.list.first,
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _ColorfulStatItem(
            icon: Icons.timer_outlined,
            text: recipe.duration,
            color: Colors.orange.shade700,
          ),
          const SizedBox(width: 12),
          _ColorfulStatItem(
            icon: Icons.auto_graph_rounded,
            text: recipe.difficulty,
            color: Colors.redAccent.shade700,
          ),
          const SizedBox(width: 12),
          _ColorfulStatItem(
            icon: category.icon,
            text: category.title,
            color: Colors.blue.shade600,
          ),
        ],
      ),
    );
  }
}

class _ColorfulStatItem extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _ColorfulStatItem({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
    );
  }
}

class _InteractiveIngredientsSection extends StatefulWidget {
  final List<String> ingredients;
  const _InteractiveIngredientsSection({required this.ingredients});

  @override
  State<_InteractiveIngredientsSection> createState() =>
      _InteractiveIngredientsSectionState();
}

class _InteractiveIngredientsSectionState
    extends State<_InteractiveIngredientsSection> {
  final Set<int> _checkedIndices = {};

  Future<void> _addToShoppingList(BuildContext context, String item) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> list = prefs.getStringList('shopping_list') ?? [];
    if (!list.contains(item)) {
      list.add(item);
      await prefs.setStringList('shopping_list', list);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.addedToCart),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(widget.ingredients.length, (index) {
        final item = widget.ingredients[index];
        final isChecked = _checkedIndices.contains(index);
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: isChecked
                  ? Colors.green.withOpacity(0.08)
                  : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isChecked
                    ? Colors.green.withOpacity(0.4)
                    : Colors.grey.withOpacity(0.2),
                width: isChecked ? 1.5 : 1.0,
              ),
              boxShadow: isChecked
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() {
                    if (isChecked) {
                      _checkedIndices.remove(index);
                    } else {
                      _checkedIndices.add(index);
                    }
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isChecked ? Colors.green : Colors.transparent,
                          border: Border.all(
                            color: isChecked
                                ? Colors.green
                                : Colors.grey.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                        child: isChecked
                            ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isChecked
                                ? FontWeight.normal
                                : FontWeight.w500,
                            color: isChecked
                                ? Colors.grey
                                : (isDark ? Colors.white : Colors.black87),
                            decoration: isChecked
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                          child: Text(item),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.add_shopping_cart,
                          color: isChecked
                              ? Colors.grey.withOpacity(0.3)
                              : AppTheme.primary,
                          size: 20,
                        ),
                        onPressed: () => _addToShoppingList(context, item),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _StepsSection extends StatelessWidget {
  final List<String> steps;
  const _StepsSection({required this.steps});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        steps.length,
        (index) => RecipeStepTimer(stepText: steps[index], stepIndex: index),
      ),
    );
  }
}
