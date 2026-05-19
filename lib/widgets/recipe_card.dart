// ignore_for_file: deprecated_member_use, duplicate_ignore

import 'dart:io';
import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../pages/recipe_detail_page.dart';
import 'favorite_toggle_button.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onFavoriteToggle;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigăm către detalii și așteptăm întoarcerea pentru a da refresh la favorite
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailPage(recipe: recipe),
          ),
        ).then((_) => onFavoriteToggle());
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        height: 260, // O înălțime generoasă pentru a scoate în evidență poza
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.black.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Imaginea cu animație Hero (tranziție fluidă către pagina de detalii)
              Hero(tag: recipe.id, child: _buildImage()),

              // 2. Gradient întunecat la bază pentru a face textul alb mereu vizibil
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      // ignore: duplicate_ignore
                      // ignore: deprecated_member_use
                      Colors.black.withOpacity(0.2),
                      // ignore: deprecated_member_use
                      Colors.black.withOpacity(0.85),
                    ],
                    stops: const [0.5, 0.75, 1.0],
                  ),
                ),
              ),

              // 3. Butonul de Favorite sus în dreapta, pe un fundal alb semi-transparent
              Positioned(
                top: 15,
                right: 15,
                child: Container(
                  decoration: BoxDecoration(
                    // ignore: deprecated_member_use
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: FavoriteToggleButton(recipeId: recipe.id),
                ),
              ),

              // 4. Titlul și insignele (Jos)
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                        shadows: [
                          Shadow(color: Colors.black45, blurRadius: 10),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _InfoBadge(
                          icon: Icons.timer_outlined,
                          text: recipe.duration,
                        ),
                        const SizedBox(width: 10),
                        _InfoBadge(
                          icon: Icons.auto_graph_rounded,
                          text: recipe.difficulty,
                        ),
                      ],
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

  // Funcție utilitară pentru a randa corect imaginea (din assets sau din telefon)
  Widget _buildImage() {
    if (recipe.image.startsWith('assets/')) {
      return Image.asset(recipe.image, fit: BoxFit.cover);
    } else {
      return Image.file(File(recipe.image), fit: BoxFit.cover);
    }
  }
}

// ============================================================================
// COMPONENTE VIZUALE EXTRASE
// ============================================================================

// Insignă elegantă (Glassmorphism style) pentru informații
class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoBadge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4), // Fundal închis semi-transparent
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ), // O margine foarte fină luminoasă
        // Adăugăm un efect de blur în spatele casetei pentru un aspect premium iOS/Modern Android
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
