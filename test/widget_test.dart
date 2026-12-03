import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter2627/main.dart';

void main() {
  testWidgets('shows the expense control home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Control de Gastos'), findsOneWidget);
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('Nuevo gasto'), findsOneWidget);
    expect(find.text('Estadísticas'), findsOneWidget);
    expect(find.text('Ajustes'), findsOneWidget);
  });

  testWidgets('expense form offers the Education category', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Nuevo gasto'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Educación').last);
    await tester.pumpAndSettle();

    expect(find.text('Educación'), findsOneWidget);
  });

  testWidgets('rejects expense amounts that are not greater than zero', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Nuevo gasto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('description-field')), 'Libro');
    await tester.enterText(find.byKey(const Key('amount-field')), '0');
    await tester.ensureVisible(find.byKey(const Key('save-button')));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('El importe debe ser mayor que cero'), findsOneWidget);
    expect(find.text('Gasto guardado correctamente'), findsNothing);
  });

  testWidgets('save button uses a custom icon and accepts a positive amount', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Nuevo gasto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('description-field')), 'Libro');
    await tester.enterText(find.byKey(const Key('amount-field')), '12,50');
    await tester.tap(find.byKey(const Key('category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Educación').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-button')));

    expect(find.byIcon(Icons.save_outlined), findsOneWidget);
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Gasto guardado correctamente'), findsOneWidget);
  });
}
