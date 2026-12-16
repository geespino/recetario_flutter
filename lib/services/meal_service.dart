import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/meal.dart';

/// Error controlado del servicio, con un mensaje listo para mostrar al usuario.
class MealServiceException implements Exception {
  final String message;
  const MealServiceException(this.message);

  @override
  String toString() => message;
}

/// Consume la API pública de TheMealDB (https://www.themealdb.com/api.php).
class MealService {
  static const _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const _timeout = Duration(seconds: 10);

  final http.Client _client;

  /// Se puede inyectar un cliente distinto (útil para pruebas).
  MealService({http.Client? client}) : _client = client ?? http.Client();

  /// Busca recetas por nombre. Con [query] vacío la API devuelve recetas variadas.
  Future<List<Meal>> searchMeals(String query) async {
    final uri = Uri.parse('$_baseUrl/search.php')
        .replace(queryParameters: {'s': query.trim()});
    final data = await _get(uri);
    return _parseMeals(data);
  }

  /// Obtiene el detalle completo de una receta por su id.
  Future<Meal> getMealById(String id) async {
    final uri = Uri.parse('$_baseUrl/lookup.php')
        .replace(queryParameters: {'i': id});
    final meals = _parseMeals(await _get(uri));
    if (meals.isEmpty) {
      throw const MealServiceException('No se encontró la receta.');
    }
    return meals.first;
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw MealServiceException(
            'El servidor respondió con error ${response.statusCode}.');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      throw const MealServiceException(
          'Sin conexión a internet. Revisa tu red e intenta de nuevo.');
    } on TimeoutException {
      throw const MealServiceException(
          'El servidor tardó demasiado en responder.');
    } on FormatException {
      throw const MealServiceException('La respuesta del servidor no es válida.');
    }
  }

  /// La API devuelve {"meals": null} cuando no hay resultados.
  List<Meal> _parseMeals(Map<String, dynamic> data) {
    final list = data['meals'] as List<dynamic>?;
    if (list == null) return [];
    return list
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
