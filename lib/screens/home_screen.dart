import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';
import '../services/theme_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_form.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';

/// Pantalla principal: lista de recetas obtenidas de la API.
class HomeScreen extends StatefulWidget {
  final FavoritesService favorites;
  final ThemeService themeService;

  const HomeScreen({
    super.key,
    required this.favorites,
    required this.themeService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = MealService();
  late Future<List<Meal>> _mealsFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _mealsFuture = _service.searchMeals(_query);
  }

  /// Vuelve a pedir los datos (botón Reintentar y pull-to-refresh).
  Future<void> _reload() async {
    setState(() {
      _mealsFuture = _service.searchMeals(_query);
    });
    await _mealsFuture.catchError((_) => <Meal>[]);
  }

  void _search(String query) {
    _query = query;
    _reload();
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
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    SettingsScreen(themeService: widget.themeService),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchForm(onSearch: _search, onClear: () => _search('')),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    return FutureBuilder<List<Meal>>(
      future: _mealsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingView();
        }
        if (snapshot.hasError) {
          return ErrorView(message: snapshot.error.toString(), onRetry: _reload);
        }
        final meals = snapshot.data ?? [];
        if (meals.isEmpty) {
          return EmptyView(
              message: 'No se encontraron recetas para "$_query".');
        }
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView.builder(
            itemCount: meals.length,
            itemBuilder: (context, index) {
              final meal = meals[index];
              return MealCard(
                meal: meal,
                isFavorite: widget.favorites.isFavorite(meal.id),
                onTap: () => _openDetail(meal),
              );
            },
          ),
        );
      },
    );
  }
}
