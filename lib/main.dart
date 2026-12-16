import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/favorites_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final favorites = FavoritesService();
  await favorites.load();
  runApp(RecetarioApp(favorites: favorites));
}

class RecetarioApp extends StatelessWidget {
  final FavoritesService favorites;

  const RecetarioApp({super.key, required this.favorites});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recetario',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: HomeScreen(favorites: favorites),
    );
  }
}
