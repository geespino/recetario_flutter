import 'package:flutter_test/flutter_test.dart';

import 'package:recetario_flutter/main.dart';

void main() {
  testWidgets('La app muestra el título Recetario', (tester) async {
    await tester.pumpWidget(const RecetarioApp());
    expect(find.text('Recetario'), findsWidgets);
  });
}
