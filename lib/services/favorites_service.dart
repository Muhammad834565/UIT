import 'package:cloud_firestore/cloud_firestore.dart';

/// Handles Firestore favorites CRUD.
/// Each user's favorites live at: users/{userId}/favorites/{mealId}
class FavoritesService {
  FavoritesService._();

  static final _db = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> _favRef(String userId) =>
      _db.collection('users').doc(userId).collection('favorites');

  /// Real-time stream of favorited meal IDs for [userId].
  static Stream<Set<String>> watchFavoriteIds(String userId) {
    return _favRef(userId).snapshots().map(
          (snap) => snap.docs.map((d) => d.id).toSet(),
        );
  }

  /// Toggle favorite: adds if not present, removes if already saved.
  static Future<void> toggleFavorite(
    String userId,
    Map<String, dynamic> meal,
  ) async {
    final mealId = meal['idMeal']?.toString() ?? '';
    if (mealId.isEmpty) return;

    final ref = _favRef(userId).doc(mealId);
    final doc = await ref.get();

    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set({
        'idMeal': mealId,
        'strMeal': meal['strMeal'] ?? '',
        'strMealThumb': meal['strMealThumb'] ?? '',
        'strCategory': meal['strCategory'] ?? '',
        'strArea': meal['strArea'] ?? '',
        'savedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Fetch all saved favorite meals for [userId] (one-time read).
  static Future<List<Map<String, dynamic>>> getFavorites(
      String userId) async {
    final snap = await _favRef(userId).orderBy('savedAt', descending: true).get();
    return snap.docs.map((d) => d.data()).toList();
  }
}
