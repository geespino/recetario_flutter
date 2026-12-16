import 'package:material_ui/material_ui.dart';

import '../services/theme_service.dart';

/// Pantalla de ajustes: permite activar el modo oscuro.
class SettingsScreen extends StatelessWidget {
  final ThemeService themeService;

  const SettingsScreen({super.key, required this.themeService});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListenableBuilder(
        listenable: themeService,
        builder: (context, _) => ListView(
          children: [
            SwitchListTile(
              secondary: Icon(
                  themeService.isDark ? Icons.dark_mode : Icons.light_mode),
              title: const Text('Modo oscuro'),
              subtitle: const Text('Se recuerda al volver a abrir la app'),
              value: themeService.isDark,
              onChanged: themeService.setDark,
            ),
            const Divider(),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Datos de recetas'),
              subtitle: Text('TheMealDB · www.themealdb.com'),
            ),
          ],
        ),
      ),
    );
  }
}
