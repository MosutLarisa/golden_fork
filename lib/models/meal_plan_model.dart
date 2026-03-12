class MealPlan {
  final String id;
  final String day; // Luni, Marți, etc.
  final String recipeId;
  final String recipeTitle;

  MealPlan({
    required this.id,
    required this.day,
    required this.recipeId,
    required this.recipeTitle,
  });

  Map<String, dynamic> toMap() {
    return {'day': day, 'recipeId': recipeId, 'recipeTitle': recipeTitle};
  }

  factory MealPlan.fromMap(Map<String, dynamic> map, String id) {
    return MealPlan(
      id: id,
      day: map['day'] ?? '',
      recipeId: map['recipeId'] ?? '',
      recipeTitle: map['recipeTitle'] ?? '',
    );
  }
}
