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

  bool _filterUnder30Min = false;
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
      _selectedDifficulty = "";
    });
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _toggleDifficulty(String difficulty) {
    setState(() {
      if (_selectedDifficulty == difficulty) {
        _selectedDifficulty = "";
      } else {
        _selectedDifficulty = difficulty;
      }
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Filtrează Rețetele",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    "TIMP DE GĂTIRE",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _QuickFilterChip(
                    label: "⏱️ Sub 30 minute",
                    isSelected: _filterUnder30Min,
                    onSelected: (val) {
                      setState(() => _filterUnder30Min = val);
                      setSheetState(() {});
                    },
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    "DIFICULTATE",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: ["ușor", "mediu", "greu"].map((diff) {
                      final label = diff == "ușor"
                          ? "Ușor"
                          : diff == "mediu"
                          ? "Mediu"
                          : "Greu";
                      final isSelected = _selectedDifficulty == diff;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10.0),
                        child: _QuickFilterChip(
                          label: label,
                          isSelected: isSelected,
                          onSelected: (val) {
                            _toggleDifficulty(diff);
                            setSheetState(() {});
                          },
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 35),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Aplică Filtrele",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasActiveFilters =
        _filterUnder30Min || _selectedDifficulty.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppStrings.appName,
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24),
        ),
        centerTitle: false,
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
          const SizedBox(height: 5), // Spațiu mult mai mic
          // 1. BUTOANELE COMPACTE (Frigider și Planificator)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Expanded(
                  child: _CompactFeatureBtn(
                    title: "Frigider",
                    icon: Icons.kitchen_rounded,
                    color: const Color(0xFF4CAF50),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FridgeSearchPage(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12), // Spațiu mai mic între ele
                Expanded(
                  child: _CompactFeatureBtn(
                    title: "Planificator",
                    icon: Icons.calendar_month_rounded,
                    color: const Color(0xFF2196F3),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MealPlannerPage(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. BARA DE CĂUTARE
          _SearchBar(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            onFilterTap: _showFilterBottomSheet,
            hasActiveFilters: hasActiveFilters,
          ),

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
              selectedDifficulty: _selectedDifficulty,
              onClearSearch: _clearSearch,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WIDGET-URI EXTRASE ȘI MODIFICATE
// ============================================================================

// NOUL WIDGET COMPACT
class _CompactFeatureBtn extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CompactFeatureBtn({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : AppTheme.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final TextEditingController controller;
  final VoidCallback onFilterTap;
  final bool hasActiveFilters;

  const _SearchBar({
    required this.onChanged,
    required this.controller,
    required this.onFilterTap,
    required this.hasActiveFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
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
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onFilterTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: hasActiveFilters ? AppTheme.primary : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: hasActiveFilters
                          ? AppTheme.primary
                          : Colors.grey.shade200,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: hasActiveFilters
                            ? AppTheme.primary.withOpacity(0.2)
                            : Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    color: hasActiveFilters ? Colors.white : AppTheme.primary,
                  ),
                ),
                if (hasActiveFilters)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppTheme.primary : Colors.grey.withOpacity(0.2),
        ),
      ),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primary : AppTheme.textDark,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
