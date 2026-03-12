import 'package:shared_preferences/shared_preferences.dart';

class FavoriteService {
  // O constantă privată pentru cheia din memoria telefonului, ca să nu greșim la tastare
  static const String _storageKey = 'favorite_recipes';

  // Citește lista de ID-uri salvate la favorite
  static Future<List<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_storageKey) ?? [];
  }

  // Verifică dacă o anumită rețetă (după ID) este deja la favorite
  static Future<bool> isFavorite(String recipeId) async {
    final favorites = await getFavoriteIds();
    return favorites.contains(recipeId);
  }

  // Adaugă sau scoate o rețetă de la favorite (Toggle)
  static Future<void> toggleFavorite(String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavoriteIds();

    if (favorites.contains(recipeId)) {
      favorites.remove(recipeId); // Dacă era, o ștergem
    } else {
      favorites.add(recipeId); // Dacă nu era, o adăugăm
    }

    await prefs.setStringList(_storageKey, favorites);
  }
}
