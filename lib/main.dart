import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'services/favorites_service.dart';
import 'services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Se leen los datos guardados antes de mostrar la app.
  final favorites = FavoritesService();
  final themeService = ThemeService();
  await Future.wait([favorites.load(), themeService.load()]);
  runApp(RecetarioApp(favorites: favorites, themeService: themeService));
}

class RecetarioApp extends StatelessWidget {
  final FavoritesService favorites;
  final ThemeService themeService;

  const RecetarioApp({
    super.key,
    required this.favorites,
    required this.themeService,
  });

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder redibuja MaterialApp cuando cambia el tema.
    return ListenableBuilder(
      listenable: themeService,
      builder: (context, _) => MaterialApp(
        title: 'Recetario',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepOrange,
            brightness: Brightness.dark,
          ),
        ),
        themeMode: themeService.themeMode,
        home: HomeScreen(favorites: favorites, themeService: themeService),
      ),
    );
  }
}
