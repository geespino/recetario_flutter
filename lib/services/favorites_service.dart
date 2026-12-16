import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Guarda las recetas favoritas en el teléfono con shared_preferences.
///
/// Extiende ChangeNotifier para avisar a las pantallas cuando la lista cambia,
/// así la lista, el detalle y la pantalla de favoritos se mantienen sincronizados.
class FavoritesService extends ChangeNotifier {
  static const _key = 'favorite_meals';

  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  bool isFavorite(String id) => _favorites.any((meal) => meal.id == id);

  /// Lee los favoritos guardados al abrir la app.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];
    _favorites
      ..clear()
      ..addAll(saved.map(
          (item) => Meal.fromJson(jsonDecode(item) as Map<String, dynamic>)));
    notifyListeners();
  }

  /// Agrega o quita una receta de favoritos y guarda el cambio.
  Future<void> toggle(Meal meal) async {
    if (isFavorite(meal.id)) {
      _favorites.removeWhere((item) => item.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _favorites.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }
}
