// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../common/app_theme.dart';
import '../common/app_strings.dart';
import '../models/recipe_model.dart';
import '../models/category_model.dart';
import '../widgets/recipe_card.dart';
import '../widgets/category_item.dart';
import '../widgets/empty_state_widget.dart';
import 'fridge_search_page.dart';
import 'meal_planner_page.dart';
import 'add_recipe_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedCategoryId = 'c1'; // 'c1' este 'Toate'
  String _searchQuery = "";

  // Starea pentru timpul de gătire
  bool _filterUnder30Min = false;

  // Starea pentru dificultate (lăsăm gol dacă nu e niciun filtru selectat)
  String _selectedDifficulty = "";

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategorySelected(String id) {
    setState(() {
      _selectedCategoryId = id;
    });
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchQuery = "";
      _filterUnder30Min = false;
      _selectedDifficulty = ""; // Resetăm și dificultatea
    });
    FocusManager.instance.primaryFocus?.unfocus();
  }

  // Funcție pentru a schimba selecția dificultății (permite și deselectarea)
  void _toggleDifficulty(String difficulty) {
    setState(() {
      if (_selectedDifficulty == difficulty) {
        _selectedDifficulty =
            ""; // Dacă apeși pe cel deja selectat, se deselectează
      } else {
        _selectedDifficulty = difficulty; // Altfel, îl selectează pe cel nou
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppStrings.appName,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.kitchen_outlined, color: AppTheme.primary),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const FridgeSearchPage()),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.calendar_month_outlined,
              color: AppTheme.primary,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MealPlannerPage()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddRecipePage()),
        ),
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SearchBar(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
          ),

          // RÂNDUL DE FILTRE RAPIDE (Toate dificultățile incluse)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _QuickFilterChip(
                  label: "⏱️ <30 min",
                  isSelected: _filterUnder30Min,
                  onSelected: (val) => setState(() => _filterUnder30Min = val),
                ),
                const SizedBox(width: 10),
                _QuickFilterChip(
                  label: "Ușor",
                  isSelected: _selectedDifficulty == "ușor",
                  onSelected: (val) => _toggleDifficulty("ușor"),
                ),
                const SizedBox(width: 10),
                _QuickFilterChip(
                  label: "Mediu",
                  isSelected: _selectedDifficulty == "mediu",
                  onSelected: (val) => _toggleDifficulty("mediu"),
                ),
                const SizedBox(width: 10),
                _QuickFilterChip(
                  label: "Greu",
                  isSelected: _selectedDifficulty == "greu",
                  onSelected: (val) => _toggleDifficulty("greu"),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),

          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Text(
              AppStrings.categoriesTitle,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              scrollDirection: Axis.horizontal,
              itemCount: AppCategories.list.length,
              itemBuilder: (context, index) {
                final cat = AppCategories.list[index];
                return CategoryItem(
                  category: cat,
                  isSelected: _selectedCategoryId == cat.id,
                  onTap: () => _onCategorySelected(cat.id),
                );
              },
            ),
          ),
          const SizedBox(height: 15),

          Expanded(
            child: _RecipeListStream(
              categoryId: _selectedCategoryId,
              searchQuery: _searchQuery,
              filterUnder30Min: _filterUnder30Min,
              selectedDifficulty:
                  _selectedDifficulty, // Transmitem noua variabilă aici
              onClearSearch: _clearSearch,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET-URI EXTRASE
// ============================================================================

class _QuickFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool> onSelected;

  const _QuickFilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: AppTheme.primary.withOpacity(0.2),
      checkmarkColor: AppTheme.primary,
      backgroundColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppTheme.primary : Colors.grey.withOpacity(0.2),
        ),
      ),
      labelStyle: TextStyle(
        color: isSelected
            ? AppTheme.primary
            : (Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : AppTheme.textDark),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final TextEditingController controller;

  const _SearchBar({required this.onChanged, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 15),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
          ],
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: AppStrings.searchHint,
            prefixIcon: const Icon(Icons.search, color: AppTheme.primary),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }
}

class _RecipeListStream extends StatelessWidget {
  final String categoryId;
  final String searchQuery;
  final bool filterUnder30Min;
  final String selectedDifficulty;
  final VoidCallback onClearSearch;

  const _RecipeListStream({
    required this.categoryId,
    required this.searchQuery,
    required this.filterUnder30Min,
    required this.selectedDifficulty,
    required this.onClearSearch,
  });

  bool _isUnder30Minutes(String duration) {
    final d = duration.toLowerCase();
    if (d.contains('oră') || d.contains('ore') || d.contains('h')) return false;

    final match = RegExp(r'\d+').firstMatch(d);
    if (match != null) {
      final mins = int.tryParse(match.group(0)!) ?? 0;
      return mins <= 30;
    }
    return false;
  }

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
          return const EmptyStateWidget(
            icon: Icons.menu_book_rounded,
            title: "Cartea ta de rețete este goală",
            message:
                "Fii primul care adaugă o rețetă delicioasă folosind butonul + din colțul ecranului.",
          );
        }

        var recipes = snapshot.data!.docs.map((doc) {
          return Recipe.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }).toList();

        if (categoryId != 'c1') {
          recipes = recipes.where((r) => r.categoryId == categoryId).toList();
        }

        if (searchQuery.isNotEmpty) {
          recipes = recipes
              .where(
                (r) =>
                    r.title.toLowerCase().contains(searchQuery.toLowerCase()),
              )
              .toList();
        }

        // Filtrarea Dinamică a Dificultății
        if (selectedDifficulty.isNotEmpty) {
          recipes = recipes
              .where((r) => r.difficulty.toLowerCase() == selectedDifficulty)
              .toList();
        }

        if (filterUnder30Min) {
          recipes = recipes
              .where((r) => _isUnder30Minutes(r.duration))
              .toList();
        }

        if (recipes.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.search_off_rounded,
            title: "Nicio rețetă găsită",
            message:
                "Nu am găsit nicio rețetă cu filtrele actuale. Încearcă să le debifezi.",
            buttonText: "Resetează Filtrele",
            onButtonPressed: onClearSearch,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: recipes.length,
          itemBuilder: (context, index) =>
              RecipeCard(recipe: recipes[index], onFavoriteToggle: () {}),
        );
      },
    );
  }
}
