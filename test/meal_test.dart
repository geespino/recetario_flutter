import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recetario_flutter/models/meal.dart';
import 'package:recetario_flutter/services/meal_service.dart';
import 'package:recetario_flutter/widgets/search_form.dart';

void main() {
  final sampleJson = {
    'idMeal': '52772',
    'strMeal': 'Teriyaki Chicken Casserole',
    'strCategory': 'Chicken',
    'strArea': 'Japanese',
    'strInstructions': 'Preheat oven...',
    'strMealThumb': 'https://www.themealdb.com/images/media/meals/x.jpg',
    'strYoutube': '',
    'strIngredient1': 'soy sauce',
    'strMeasure1': '3/4 cup',
    'strIngredient2': 'water',
    'strMeasure2': '1/2 cup',
    'strIngredient3': '',
    'strMeasure3': ' ',
    'strIngredient4': null,
    'strMeasure4': null,
  };

  group('Meal.fromJson', () {
    test('lee los campos principales', () {
      final meal = Meal.fromJson(sampleJson);
      expect(meal.id, '52772');
      expect(meal.name, 'Teriyaki Chicken Casserole');
      expect(meal.category, 'Chicken');
    });

    test('ignora ingredientes vacíos o null', () {
      final meal = Meal.fromJson(sampleJson);
      expect(meal.ingredients.length, 2);
      expect(meal.ingredients.first.name, 'soy sauce');
      expect(meal.youtubeUrl, isNull); // '' se convierte en null
    });

    test('lanza FormatException si falta el id', () {
      expect(() => Meal.fromJson({'strMeal': 'Sin id'}),
          throwsA(isA<FormatException>()));
    });
  });

  group('MealService', () {
    test('devuelve lista vacía cuando la API responde meals: null', () async {
      final client = MockClient(
          (_) async => http.Response(jsonEncode({'meals': null}), 200));
      final meals = await MealService(client: client).searchMeals('xyz');
      expect(meals, isEmpty);
    });

    test('convierte un error HTTP en MealServiceException', () async {
      final client = MockClient((_) async => http.Response('error', 500));
      expect(MealService(client: client).searchMeals('a'),
          throwsA(isA<MealServiceException>()));
    });
  });

  group('Validación del buscador', () {
    test('rechaza texto vacío, corto o con números', () {
      expect(SearchFormValidator.validate(''), isNotNull);
      expect(SearchFormValidator.validate('ab'), isNotNull);
      expect(SearchFormValidator.validate('pollo123'), isNotNull);
    });

    test('acepta un nombre válido', () {
      expect(SearchFormValidator.validate('chicken'), isNull);
    });
  });
}
