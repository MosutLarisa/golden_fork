class Recipe {
  final String id;
  final String title;
  final String image;
  final String duration;
  final String difficulty;
  final List<String> ingredients;
  final List<String> steps;
  final String categoryId;

  Recipe({
    required this.id,
    required this.title,
    required this.image,
    required this.duration,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
    required this.categoryId,
  });

  // 1. TRADUCEREA PENTRU INTERNET (Trimitere în Firestore)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'image': image,
      'duration': duration,
      'difficulty': difficulty,
      'ingredients': ingredients,
      'steps': steps,
      'categoryId': categoryId,
    };
  }

  // 2. TRADUCEREA PENTRU TELEFON (Citire din Firestore)
  factory Recipe.fromMap(Map<String, dynamic> map, String documentId) {
    return Recipe(
      id: documentId, // Firestore ne va da un ID unic generat de ei
      title: map['title'] ?? '',
      image: map['image'] ?? 'assets/images/carbonara.jpg',
      duration: map['duration'] ?? '',
      difficulty: map['difficulty'] ?? 'Ușor',
      ingredients: List<String>.from(map['ingredients'] ?? []),
      steps: List<String>.from(map['steps'] ?? []),
      categoryId: map['categoryId'] ?? 'c1',
    );
  }
}
