import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Import necesar pentru vibrații (Haptic Feedback)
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
                        // ignore: deprecated_member_use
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Butonul de Focus Mode adăugat anterior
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
          _RecipeImageSliverAppBar(
            recipe: recipe,
            onPlanTap: () => _showMealPlanDialog(context),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TitleAndFavorite(recipe: recipe),
                  const SizedBox(height: 20),
                  _RecipeStatsRow(recipe: recipe),
                  const SizedBox(height: 30),
                  const _SectionTitle(title: AppStrings.ingredientsTab),
                  const SizedBox(height: 15),

                  // Aici folosim noul widget interactiv pentru ingrediente
                  _InteractiveIngredientsSection(
                    ingredients: recipe.ingredients,
                  ),

                  const SizedBox(height: 30),
                  const _SectionTitle(title: AppStrings.stepsTab),
                  const SizedBox(height: 15),
                  _StepsSection(steps: recipe.steps),
                  const SizedBox(
                    height: 80,
                  ), // Spațiu suplimentar la final pentru a nu fi acoperit de butonul plutitor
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
// NOUL WIDGET INTERACTIV (CHECKLIST) PENTRU INGREDIENTE
// ============================================================================

class _InteractiveIngredientsSection extends StatefulWidget {
  final List<String> ingredients;
  const _InteractiveIngredientsSection({required this.ingredients});

  @override
  State<_InteractiveIngredientsSection> createState() =>
      _InteractiveIngredientsSectionState();
}

class _InteractiveIngredientsSectionState
    extends State<_InteractiveIngredientsSection> {
  // Aici ținem minte ce ingrediente au fost bifate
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
          padding: const EdgeInsets.only(bottom: 10.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300), // Animație fluidă
            decoration: BoxDecoration(
              color: isChecked
                  // ignore: deprecated_member_use
                  ? Colors.green.withOpacity(0.08)
                  : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isChecked
                    // ignore: deprecated_member_use
                    ? Colors.green.withOpacity(0.4)
                    // ignore: deprecated_member_use
                    : Colors.grey.withOpacity(0.2),
                width: isChecked ? 1.5 : 1.0,
              ),
              boxShadow: isChecked
                  ? []
                  : [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  // Adăugăm o vibrație scurtă și plăcută la apăsare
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
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      // 1. Cerculețul animat de Checkbox
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isChecked ? Colors.green : Colors.transparent,
                          border: Border.all(
                            color: isChecked
                                ? Colors.green
                                // ignore: deprecated_member_use
                                : Colors.grey.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                        child: isChecked
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),

                      // 2. Textul ingredientului (tăiat dacă e bifat)
                      Expanded(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 16,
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

                      // 3. Butonul de coș (subtil ascuns dacă ai deja ingredientul pe blat)
                      IconButton(
                        icon: Icon(
                          Icons.add_shopping_cart,
                          color: isChecked
                              // ignore: deprecated_member_use
                              ? Colors.grey.withOpacity(0.3)
                              : AppTheme.primary,
                          size: 22,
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

// ============================================================================
// WIDGET-URI EXTRASE (Neschimbate)
// ============================================================================

class _RecipeImageSliverAppBar extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onPlanTap;

  const _RecipeImageSliverAppBar({
    required this.recipe,
    required this.onPlanTap,
  });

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
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          icon: const Icon(Icons.calendar_month_outlined),
          tooltip: "Planifică masa",
          onPressed: onPlanTap,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: AppStrings.deleteRecipeTooltip,
          onPressed: () => _deleteRecipe(context),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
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
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
            ),
          ],
        ),
      ),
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
      children: [
        Expanded(
          child: Text(
            recipe.title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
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
    return Row(
      children: [
        _StatItem(icon: Icons.timer_outlined, text: recipe.duration),
        const SizedBox(width: 15),
        _StatItem(icon: Icons.auto_graph_rounded, text: recipe.difficulty),
        const SizedBox(width: 15),
        _StatItem(icon: category.icon, text: category.title),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _StatItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: AppTheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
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
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
