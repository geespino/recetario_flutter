import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';

/// Pantalla principal: lista de recetas obtenidas de la API.
class HomeScreen extends StatefulWidget {
  final FavoritesService favorites;

  const HomeScreen({super.key, required this.favorites});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = MealService();
  late Future<List<Meal>> _mealsFuture;

  @override
  void initState() {
    super.initState();
    _mealsFuture = _service.searchMeals('');
  }

  /// Vuelve a pedir los datos (botón Reintentar).
  void _reload() {
    setState(() {
      _mealsFuture = _service.searchMeals('');
    });
  }

  /// Navega al detalle pasando la receta seleccionada.
  Future<void> _openDetail(Meal meal) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(meal: meal, favorites: widget.favorites),
      ),
    );
    if (mounted) setState(() {}); // refresca el corazón de favoritos
  }

  Future<void> _openFavorites() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FavoritesScreen(favorites: widget.favorites),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recetario'),
        actions: [
          IconButton(
            tooltip: 'Mis favoritos',
            icon: const Icon(Icons.favorite),
            onPressed: _openFavorites,
          ),
        ],
      ),
      body: FutureBuilder<List<Meal>>(
        future: _mealsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          }
          final meals = snapshot.data ?? [];
          if (meals.isEmpty) {
            return const EmptyView(message: 'No se encontraron recetas.');
          }
          return ListView.builder(
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];
              return MealCard(
                meal: meal,
                isFavorite: widget.favorites.isFavorite(meal.id),
                onTap: () => _openDetail(meal),
              );
            },
          );
        },
      ),
    );
  }
}
