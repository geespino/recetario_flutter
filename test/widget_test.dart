import 'package:flutter_test/flutter_test.dart';

import 'package:recetario_flutter/main.dart';
import 'package:recetario_flutter/services/favorites_service.dart';
import 'package:recetario_flutter/services/theme_service.dart';

void main() {
  testWidgets('La app muestra el título Recetario', (tester) async {
    await tester.pumpWidget(RecetarioApp(
      favorites: FavoritesService(),
      themeService: ThemeService(),
    ));
    expect(find.text('Recetario'), findsWidgets);
  });
}
