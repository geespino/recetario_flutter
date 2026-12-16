import 'package:material_ui/material_ui.dart';

import '../services/favorites_service.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'detail_screen.dart';

/// Lista de recetas guardadas en el teléfono (persisten al cerrar la app).
class FavoritesScreen extends StatelessWidget {
  final FavoritesService favorites;

  const FavoritesScreen({super.key, required this.favorites});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          final items = favorites.favorites;
          if (items.isEmpty) {
            return const EmptyView(
              icon: Icons.favorite_border,
              message: 'Aún no tienes favoritos.\n'
                  'Toca el corazón en una receta para guardarla.',
            );
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final meal = items[index];
              return Dismissible(
                key: ValueKey(meal.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => favorites.toggle(meal),
                child: MealCard(
                  meal: meal,
                  isFavorite: true,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DetailScreen(meal: meal, favorites: favorites),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
