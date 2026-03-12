import 'package:flutter/material.dart';
import '../utils/favorite_service.dart';

class FavoriteToggleButton extends StatefulWidget {
  final String recipeId;
  final VoidCallback?
  onToggle; // Anunță pagina părinte să se reîncarce dacă e nevoie

  const FavoriteToggleButton({
    super.key,
    required this.recipeId,
    this.onToggle,
  });

  @override
  State<FavoriteToggleButton> createState() => _FavoriteToggleButtonState();
}

class _FavoriteToggleButtonState extends State<FavoriteToggleButton> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  // Verifică la început dacă rețeta era deja salvată la favorite
  Future<void> _checkFavoriteStatus() async {
    final isFav = await FavoriteService.isFavorite(widget.recipeId);
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
      });
    }
  }

  // Ce se întâmplă când apeși pe inimioară
  Future<void> _handleToggle() async {
    // 1. Schimbăm culoarea instantaneu pe ecran (Optimistic UI update)
    setState(() {
      _isFavorite = !_isFavorite;
    });

    // 2. Salvăm modificarea în memoria telefonului
    await FavoriteService.toggleFavorite(widget.recipeId);

    // 3. Dacă pagina părinte (ex: FavoritesPage) vrea să știe că am apăsat, o anunțăm
    if (widget.onToggle != null) {
      widget.onToggle!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: _isFavorite ? Colors.redAccent : Colors.grey.shade400,
        size: 28,
      ),
      onPressed: _handleToggle,
    );
  }
}
