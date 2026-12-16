import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';
import '../widgets/state_views.dart';

/// Detalle de una receta. Recibe la receta desde la lista (paso de datos)
/// y, si le faltan datos (por ejemplo, viene de favoritos), los pide a la API.
class DetailScreen extends StatefulWidget {
  final Meal meal;
  final FavoritesService favorites;

  const DetailScreen({super.key, required this.meal, required this.favorites});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _service = MealService();
  late Future<Meal> _mealFuture;

  @override
  void initState() {
    super.initState();
    _mealFuture = _loadMeal();
  }

  Future<Meal> _loadMeal() {
    // Si ya tenemos las instrucciones no hace falta otra petición.
    if (widget.meal.instructions != null) return Future.value(widget.meal);
    return _service.getMealById(widget.meal.id);
  }

  void _reload() => setState(() => _mealFuture = _loadMeal());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal.name, overflow: TextOverflow.ellipsis),
        actions: [
          ListenableBuilder(
            listenable: widget.favorites,
            builder: (context, _) {
              final isFav = widget.favorites.isFavorite(widget.meal.id);
              return IconButton(
                tooltip: isFav ? 'Quitar de favoritos' : 'Agregar a favoritos',
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                color: isFav ? Colors.red : null,
                onPressed: () => widget.favorites.toggle(widget.meal),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<Meal>(
        future: _mealFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(message: 'Cargando receta...');
          }
          if (snapshot.hasError) {
            return ErrorView(
                message: snapshot.error.toString(), onRetry: _reload);
          }
          return _MealDetail(meal: snapshot.data!);
        },
      ),
    );
  }
}

class _MealDetail extends StatelessWidget {
  final Meal meal;
  const _MealDetail({required this.meal});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      children: [
        Hero(
          tag: 'meal-${meal.id}',
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Image.network(
              meal.thumbnail,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.restaurant, size: 80),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meal.name, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  if (meal.category != null)
                    Chip(label: Text(meal.category!)),
                  if (meal.area != null) Chip(label: Text(meal.area!)),
                ],
              ),
              const SizedBox(height: 16),
              Text('Ingredientes', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              ...meal.ingredients.map(
                (item) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.check_circle_outline),
                  title: Text(item.name),
                  trailing: Text(item.measure),
                ),
              ),
              const SizedBox(height: 16),
              Text('Preparación', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(meal.instructions ?? 'Sin instrucciones disponibles.'),
            ],
          ),
        ),
      ],
    );
  }
}
