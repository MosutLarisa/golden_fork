// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../common/app_theme.dart';
import '../common/app_strings.dart';
import '../models/recipe_model.dart';
import '../utils/meal_plan_service.dart';

class MealPlannerPage extends StatelessWidget {
  const MealPlannerPage({super.key});

  final List<String> days = const [
    'Luni',
    'Marți',
    'Miercuri',
    'Joi',
    'Vineri',
    'Sâmbătă',
    'Duminică',
  ];

  // Funcția "Magică" ce adună ingredientele din planificator
  Future<void> _generateShoppingList(
    BuildContext context,
    List<String> recipeIds,
  ) async {
    // 1. Validare: nu facem nimic dacă nu există rețete planificate
    if (recipeIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.emptyPlanWarning)),
      );
      return;
    }

    // 2. Afișăm un indicator de încărcare (procesarea poate dura o secundă)
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppTheme.primary),
      ),
    );

    try {
      List<String> allIngredients = [];

      // 3. Extragem ingredientele din Firebase pentru fiecare rețetă planificată
      // Folosim .toSet() ca să nu descărcăm aceeași rețetă de două ori dacă o gătești marți și joi
      for (String id in recipeIds.toSet()) {
        final doc = await FirebaseFirestore.instance
            .collection('recipes')
            .doc(id)
            .get();
        if (doc.exists) {
          final recipe = Recipe.fromMap(doc.data()!, doc.id);
          allIngredients.addAll(recipe.ingredients);
        }
      }

      // 4. Salvăm în SharedPreferences (Lista de Cumpărături din telefon)
      final prefs = await SharedPreferences.getInstance();
      List<String> currentList = prefs.getStringList('shopping_list') ?? [];

      // Adăugăm ingredientele noi și eliminăm duplicatele exacte (folosind toSet().toList())
      currentList.addAll(allIngredients);
      currentList = currentList.toSet().toList();

      await prefs.setStringList('shopping_list', currentList);

      // 5. Închidem indicatorul de încărcare și arătăm succesul
      if (context.mounted) {
        Navigator.pop(context); // Închide dialogul de încărcare
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.shoppingListGenerated),
            backgroundColor: AppTheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Închide dialogul de încărcare
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Eroare: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Planificator",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: MealPlanService.getMealPlanStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            );
          }

          // Transformăm datele din Firebase într-un Map avansat: { Zi : DateleRețetei }
          final planData = {
            for (var doc in snapshot.data?.docs ?? [])
              (doc.data() as Map<String, dynamic>)['day']:
                  doc.data() as Map<String, dynamic>,
          };

          // Extragem toate ID-urile rețetelor planificate pentru a le pasa butonului magic
          final List<String> plannedRecipeIds = planData.values
              .map((data) => data['recipeId'] as String)
              .toList();

          return Column(
            children: [
              // 1. Lista cu zilele săptămânii
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: days.length,
                  itemBuilder: (context, index) {
                    final day = days[index];
                    final dayData = planData[day];
                    final recipeTitle = dayData?['recipeTitle'];

                    return _DayPlanCard(
                      day: day,
                      recipeTitle: recipeTitle,
                      onDelete: () => MealPlanService.removeFromPlan(day),
                    );
                  },
                ),
              ),

              // 2. Butonul generării listei (Fixat jos)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () =>
                          _generateShoppingList(context, plannedRecipeIds),
                      icon: const Icon(
                        Icons.shopping_cart_checkout,
                        color: Colors.white,
                      ),
                      label: const Text(
                        AppStrings.generateShoppingList,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                        shadowColor: AppTheme.primary.withOpacity(0.4),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================================
// WIDGET-URI EXTRASE
// ============================================================================

class _DayPlanCard extends StatelessWidget {
  final String day;
  final String? recipeTitle;
  final VoidCallback onDelete;

  const _DayPlanCard({
    required this.day,
    required this.recipeTitle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPlanned = recipeTitle != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: isPlanned
              ? AppTheme.primary.withOpacity(0.3)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      elevation: isPlanned ? 2 : 0,
      color: isPlanned
          ? Theme.of(context).cardColor
          : Theme.of(context).cardColor.withOpacity(0.5),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: isPlanned ? AppTheme.primary : Colors.grey.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            day
                .substring(0, 3)
                .toUpperCase(), // Afișăm primele 3 litere (LUN, MAR, etc)
            style: TextStyle(
              color: isPlanned ? Colors.white : Colors.grey,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        title: Text(
          day,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isPlanned ? AppTheme.textDark : Colors.grey,
          ),
        ),
        subtitle: Text(
          recipeTitle ?? "Nicio rețetă planificată",
          style: TextStyle(
            color: isPlanned ? AppTheme.primary : Colors.grey,
            fontWeight: isPlanned ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
        trailing: isPlanned
            ? IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: onDelete,
                tooltip: "Șterge planificarea",
              )
            : const Icon(Icons.add_circle_outline, color: Colors.grey),
      ),
    );
  }
}
