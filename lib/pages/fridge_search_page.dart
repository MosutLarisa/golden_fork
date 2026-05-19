import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recipe_model.dart';
import '../common/app_theme.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/recipe_card.dart'; // Folosim cardul tău premium existent

// ============================================================================
// FUNCȚIE MAGICĂ PENTRU DIACRITICE
// ============================================================================
// Transformă "Ouă" în "oua" și "Făină" în "faina" pentru o comparație perfectă
String _normalizeText(String text) {
  String normalized = text.toLowerCase().trim();
  const withDiacritics = 'ăâîșțáéíóú';
  const withoutDiacritics = 'aaistaeiou';

  for (int i = 0; i < withDiacritics.length; i++) {
    normalized = normalized.replaceAll(withDiacritics[i], withoutDiacritics[i]);
  }
  return normalized;
}

class FridgeSearchPage extends StatefulWidget {
  const FridgeSearchPage({super.key});

  @override
  State<FridgeSearchPage> createState() => _FridgeSearchPageState();
}

class _FridgeSearchPageState extends State<FridgeSearchPage> {
  final TextEditingController _ingredientController = TextEditingController();
  final List<String> _myFridgeItems = [];

  void _addIngredient() {
    final text = _ingredientController.text.trim();

    if (text.isEmpty) {
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }

    // Verificăm dacă există deja (ignorând diacriticele și literele mari)
    final normalizedInput = _normalizeText(text);
    final exists = _myFridgeItems.any(
      (item) => _normalizeText(item) == normalizedInput,
    );

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ai adăugat deja acest ingredient!"),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }

    setState(() {
      _myFridgeItems.add(
        text,
      ); // Salvăm exact cum a scris utilizatorul (pentru UI)
      _ingredientController.clear();
    });

    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _removeIngredient(String item) {
    setState(() {
      _myFridgeItems.remove(item);
    });
  }

  @override
  void dispose() {
    _ingredientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Ce am în frigider",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Bara de adăugare ingrediente
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            // ignore: deprecated_member_use
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _ingredientController,
                        onSubmitted: (_) => _addIngredient(),
                        decoration: const InputDecoration(
                          hintText: "Ex: oua, lapte, pui...",
                          prefixIcon: Icon(
                            Icons.kitchen,
                            color: AppTheme.primary,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          // ignore: deprecated_member_use
                          color: AppTheme.primary.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: _addIngredient,
                      tooltip: "Adaugă în frigider",
                    ),
                  ),
                ],
              ),
            ),

            // 2. Ingredientele mele (Chips)
            if (_myFridgeItems.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _myFridgeItems.map((item) {
                    return InputChip(
                      label: Text(
                        item,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      // ignore: deprecated_member_use
                      backgroundColor: AppTheme.primary.withOpacity(0.8),
                      deleteIconColor: Colors.white,
                      onDeleted: () => _removeIngredient(item),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide.none,
                      ),
                    );
                  }).toList(),
                ),
              ),

            const SizedBox(height: 10),

            // 3. Lista de Rețete Filtrate
            Expanded(
              child: _myFridgeItems.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.kitchen_outlined,
                      title: "Frigiderul tău este gol",
                      message:
                          "Adaugă ingredientele pe care le ai în casă, iar noi îți vom arăta ce rețete poți pregăti cu ele.",
                    )
                  : _FilteredRecipeList(fridgeItems: _myFridgeItems),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// LISTA SIMPLIFICATĂ (FĂRĂ DIACRITICE ȘI PROCENTAJE)
// ============================================================================

class _FilteredRecipeList extends StatelessWidget {
  final List<String> fridgeItems;

  const _FilteredRecipeList({required this.fridgeItems});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('recipes').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Nu există rețete în baza de date."));
        }

        List<Recipe> matchingRecipes = [];

        // Parcurgem toate rețetele din baza de date
        for (var doc in snapshot.data!.docs) {
          final recipe = Recipe.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id,
          );
          bool hasAllFridgeItems = true;

          // Verificăm dacă rețeta conține TOATE ingredientele introduse de utilizator
          for (String fridgeItem in fridgeItems) {
            String normalizedFridgeItem = _normalizeText(fridgeItem);
            bool foundItemInRecipe = false;

            for (String recipeIng in recipe.ingredients) {
              String normalizedRecipeIng = _normalizeText(recipeIng);

              if (normalizedRecipeIng.contains(normalizedFridgeItem)) {
                foundItemInRecipe = true;
                break;
              }
            }

            // Dacă lipsește chiar și unul din ingredientele căutate, excludem rețeta
            if (!foundItemInRecipe) {
              hasAllFridgeItems = false;
              break;
            }
          }

          if (hasAllFridgeItems && fridgeItems.isNotEmpty) {
            matchingRecipes.add(recipe);
          }
        }

        if (matchingRecipes.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.search_off_rounded,
            title: "Nicio rețetă găsită",
            message:
                "Nu am găsit nicio rețetă care să conțină toate aceste ingrediente. Încearcă să elimini din ele.",
          );
        }

        // Afișăm rezultatele folosind cardul premium standard
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          itemCount: matchingRecipes.length,
          itemBuilder: (context, index) {
            return RecipeCard(
              recipe: matchingRecipes[index],
              onFavoriteToggle: () {},
            );
          },
        );
      },
    );
  }
}
