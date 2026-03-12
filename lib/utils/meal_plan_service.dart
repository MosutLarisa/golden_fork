import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MealPlanService {
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<void> addToPlan(
    String day,
    String recipeId,
    String recipeTitle,
  ) async {
    final user = _auth.currentUser;
    final userId = user?.uid ?? "guest_user";

    await _db
        .collection('users')
        .doc(userId)
        .collection('meal_plan')
        .doc(day)
        .set({
          'day': day,
          'recipeId': recipeId,
          'recipeTitle': recipeTitle,
          'updatedAt': FieldValue.serverTimestamp(),
        });
  }

  static Future<void> removeFromPlan(String day) async {
    final user = _auth.currentUser;
    final userId = user?.uid ?? "guest_user";

    await _db
        .collection('users')
        .doc(userId)
        .collection('meal_plan')
        .doc(day)
        .delete();
  }

  static Stream<QuerySnapshot> getMealPlanStream() {
    final user = _auth.currentUser;
    final userId = user?.uid ?? "guest_user";

    return _db
        .collection('users')
        .doc(userId)
        .collection('meal_plan')
        .snapshots();
  }
}
