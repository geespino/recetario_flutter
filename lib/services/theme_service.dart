import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Controla el tema claro/oscuro de la app y lo guarda en el teléfono.
///
/// Tema investigado: "Tema claro/oscuro persistente".
/// - MaterialApp recibe un tema claro (theme) y uno oscuro (darkTheme).
/// - La propiedad themeMode decide cuál se usa.
/// - Al cambiarlo se guarda en shared_preferences, y al abrir la app se lee
///   antes de dibujar la primera pantalla, así el usuario no ve un "parpadeo".
class ThemeService extends ChangeNotifier {
  static const _key = 'dark_mode';

  bool _isDark = false;
  bool get isDark => _isDark;

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool(_key) ?? false;
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners(); // la UI cambia de inmediato
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value); // y se recuerda al reabrir
  }
}
