/// Ingrediente de una receta con su cantidad (por ejemplo: "Arroz" - "200 g").
class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});
}

/// Modelo de una receta de TheMealDB.
///
/// Los campos obligatorios ([id], [name], [thumbnail]) usan tipos no anulables
/// porque sin ellos la receta no se puede mostrar. Los opcionales usan `?`
/// porque la API puede no enviarlos (por ejemplo, en el endpoint filter.php).
class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String? category;
  final String? area;
  final String? instructions;
  final String? youtubeUrl;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category,
    this.area,
    this.instructions,
    this.youtubeUrl,
    this.ingredients = const [],
  });

  /// Crea una receta a partir del JSON de la API.
  ///
  /// TheMealDB no envía una lista de ingredientes: envía 20 campos sueltos
  /// (strIngredient1..20 y strMeasure1..20), muchos vacíos o null. Aquí se
  /// recorren y se guardan solo los que tienen valor.
  factory Meal.fromJson(Map<String, dynamic> json) {
    final id = json['idMeal'] as String?;
    final name = json['strMeal'] as String?;
    if (id == null || name == null) {
      throw const FormatException('Receta sin id o nombre en la respuesta');
    }

    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = (json['strIngredient$i'] as String?)?.trim();
      final measure = (json['strMeasure$i'] as String?)?.trim() ?? '';
      if (ingredient != null && ingredient.isNotEmpty) {
        ingredients.add(Ingredient(name: ingredient, measure: measure));
      }
    }

    return Meal(
      id: id,
      name: name,
      thumbnail: json['strMealThumb'] as String? ?? '',
      category: _emptyToNull(json['strCategory'] as String?),
      area: _emptyToNull(json['strArea'] as String?),
      instructions: _emptyToNull(json['strInstructions'] as String?),
      youtubeUrl: _emptyToNull(json['strYoutube'] as String?),
      ingredients: ingredients,
    );
  }

  /// Datos mínimos que se guardan en favoritos.
  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strMealThumb': thumbnail,
        'strCategory': category,
        'strArea': area,
      };

  static String? _emptyToNull(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();
}
