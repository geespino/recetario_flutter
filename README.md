# 🍲 Recetario

Aplicación móvil en Flutter para buscar recetas de cocina de todo el mundo, ver sus ingredientes y preparación, y guardar tus favoritas en el teléfono. Los datos provienen de la API pública [TheMealDB](https://www.themealdb.com/api.php).

## 👩‍💻 Datos del autor

| Campo | Detalle |
|---|---|
| Autora | Genesis Espinoza |
| Usuario de GitHub | [@geespino](https://github.com/geespino) |
| Asignatura | Programación para Dispositivos Móviles (Programación IV) |
| Docente | Gregorio Cruz |
| Institución | Universidad Ecotec |
| Colaboradores | Trabajo individual (autorizado por el docente) |

## 📸 Capturas

| Inicio | Detalle | Favoritos | Ajustes (modo oscuro) |
|---|---|---|---|
| ![Inicio](screenshots/inicio.png) | ![Detalle](screenshots/detalle.png) | ![Favoritos](screenshots/favoritos.png) | ![Ajustes](screenshots/ajustes.png) |

| Cargando | Error con reintento | Búsqueda con validación |
|---|---|---|
| ![Carga](screenshots/carga.png) | ![Error](screenshots/error.png) | ![Validación](screenshots/validacion.png) |

## ✅ Funcionalidades

| # | Requisito | Cómo se cumple |
|---|---|---|
| R1 | Pantallas y navegación | 4 pantallas (Inicio, Detalle, Favoritos, Ajustes) con `Navigator.push`. El detalle recibe el objeto `Meal` seleccionado. |
| R2 | Consumo de API REST | `MealService` usa el paquete `http` con `async/await`, `Future` y tiempo límite de 10 s. |
| R3 | Modelos de datos | `Meal` con `fromJson`/`toJson` y null safety: campos obligatorios no anulables y opcionales con `?`. |
| R4 | Listas dinámicas | `ListView.builder` con el widget personalizado `MealCard`. |
| R5 | Estados de carga y error | `FutureBuilder` con `LoadingView`, `ErrorView` (botón **Reintentar**) y `EmptyView`. |
| R6 | Persistencia local | Favoritos y preferencia de tema guardados con `shared_preferences`. |
| R7 | Formulario con validación | `Form` + `TextFormField` con 3 reglas: no vacío, mínimo 3 caracteres y solo letras. |
| R8 | Organización del código | Carpetas `models/`, `services/`, `screens/` y `widgets/`; ninguna pantalla supera 250 líneas; `flutter analyze` sin advertencias. |

**Extras:** pull-to-refresh, eliminar favoritos deslizando, animación Hero de la imagen entre lista y detalle, y 8 pruebas automatizadas.

## 🛠️ Tecnologías y paquetes

- Flutter 3.50.3 / Dart 3.14.3
- [`http`](https://pub.dev/packages/http): peticiones a la API REST
- [`shared_preferences`](https://pub.dev/packages/shared_preferences): almacenamiento local
- `flutter_test`: pruebas unitarias y de widget

## ▶️ Cómo clonar y ejecutar

```bash
git clone https://github.com/geespino/recetario_flutter.git
cd recetario_flutter
flutter pub get
flutter run            # con un emulador o teléfono conectado
flutter test           # ejecuta las pruebas
flutter build apk --release   # genera la APK
```

## 🔬 Investigación: tema claro/oscuro persistente

**¿Qué problema resuelve?** Permite al usuario elegir entre modo claro y oscuro (más cómodo de noche y con menor consumo de batería en pantallas OLED) y que la app **recuerde** esa elección al volver a abrirla. Sin persistencia, el tema volvería al valor por defecto cada vez.

**Instalación y configuración.** No requiere un paquete especial para los temas, porque `MaterialApp` ya trae las propiedades `theme`, `darkTheme` y `themeMode`. Para recordar la elección se usa `shared_preferences`:

```bash
flutter pub add shared_preferences
```

**Fragmento de código explicado** (`lib/services/theme_service.dart` y `lib/main.dart`):

```dart
class ThemeService extends ChangeNotifier {
  bool _isDark = false;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners();                        // 1. la UI cambia de inmediato
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);  // 2. se guarda en el teléfono
  }
}

// main.dart: ListenableBuilder redibuja MaterialApp cuando cambia el tema
ListenableBuilder(
  listenable: themeService,
  builder: (context, _) => MaterialApp(
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange)),
    darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepOrange, brightness: Brightness.dark)),
    themeMode: themeService.themeMode,
  ),
);
```

1. `ThemeService` extiende `ChangeNotifier`: cuando cambia el valor llama a `notifyListeners()` para avisar a la interfaz.
2. `MaterialApp` tiene dos temas y `themeMode` decide cuál mostrar.
3. En `main()` se ejecuta `themeService.load()` **antes** de `runApp`, para que la app arranque directamente con el tema guardado y no "parpadee" del claro al oscuro.

**Puntos clave y dificultades.**
- El tema guardado debe leerse **antes** de `runApp`, con `WidgetsFlutterBinding.ensureInitialized()`; si se lee después, la app muestra un instante el tema claro antes de cambiar al oscuro.
- `ColorScheme.fromSeed` necesita `brightness: Brightness.dark` en el tema oscuro; sin ese parámetro ambos temas se ven iguales.
- _(Agrega aquí la dificultad real que tuviste al probarlo en tu equipo.)_

**Fuentes consultadas.**
1. Flutter. (s. f.). *Use themes to share colors and font styles*. https://docs.flutter.dev/cookbook/design/themes
2. Flutter. (s. f.). *ThemeMode enum*. https://api.flutter.dev/flutter/material/ThemeMode.html
3. Flutter Community. (s. f.). *shared_preferences*. pub.dev. https://pub.dev/packages/shared_preferences
4. Flutter. (s. f.). *Store key-value data on disk*. https://docs.flutter.dev/cookbook/persistence/key-value

## 🤝 Colaboración

Proyecto desarrollado de forma individual con autorización del docente. El trabajo se organizó con commits descriptivos según [Conventional Commits](https://www.conventionalcommits.org/es/v1.0.0/).

| Pull Request | Autor | Descripción |
|---|---|---|
| — | — | Sin PR de compañeros (trabajo individual) |

## 🤖 Uso de IA

Se utilizó **Claude (Anthropic)** como apoyo para configurar el entorno en macOS, generar fragmentos de código (modelo, servicio, pantallas y pruebas) y redactar este README. Todo el código fue revisado, ejecutado y comprendido por la autora, quien puede explicar cada parte. La declaración completa y firmada está en la última página del informe PDF de evidencias.

## 🔗 Enlaces

- 📦 APK: [Releases](https://github.com/geespino/recetario_flutter/releases)
- 🎬 Video demo: *(agregar enlace)*
