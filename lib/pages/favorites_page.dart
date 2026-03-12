import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recipe_model.dart';
import '../widgets/recipe_card.dart';
import '../widgets/empty_state_widget.dart';
import '../common/app_strings.dart';
import '../common/app_theme.dart';
import '../utils/favorite_service.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<String> _favoriteIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final ids = await FavoriteService.getFavoriteIds();
    if (mounted) {
      setState(() {
        _favoriteIds = ids;
        _isLoading = false;
      });
    }
  }

  void _refreshFavorites() {
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          AppStrings.favoritesTitle,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            )
          : _favoriteIds.isEmpty
          ? EmptyStateWidget(
              icon: Icons.favorite_border_rounded,
              title: "Nicio rețetă favorită",
              message:
                  "Nu ai salvat încă nicio rețetă. Explorează ecranul principal și apasă pe inimioară pentru a păstra rețetele preferate aici.",
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('recipes')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  );
                }

                if (!snapshot.hasData) return const SizedBox();

                final allRecipes = snapshot.data!.docs.map((doc) {
                  return Recipe.fromMap(
                    doc.data() as Map<String, dynamic>,
                    doc.id,
                  );
                }).toList();

                // Filtrăm doar rețetele care au ID-ul în lista de favorite
                final favoriteRecipes = allRecipes
                    .where((r) => _favoriteIds.contains(r.id))
                    .toList();

                // Deși avem ID-uri salvate, e posibil ca rețetele să fi fost șterse din baza de date
                if (favoriteRecipes.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.broken_image_rounded,
                    title: "Rețetele nu mai există",
                    message:
                        "Se pare că rețetele pe care le-ai salvat au fost șterse din aplicație.",
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  itemCount: favoriteRecipes.length,
                  itemBuilder: (context, index) {
                    return RecipeCard(
                      recipe: favoriteRecipes[index],
                      onFavoriteToggle: _refreshFavorites,
                    );
                  },
                );
              },
            ),
    );
  }
}
