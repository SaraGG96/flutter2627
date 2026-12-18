import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter2627/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the expense control home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Control de Gastos'), findsOneWidget);
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('Nuevo gasto'), findsOneWidget);
    expect(find.text('Ingresos'), findsOneWidget);
    expect(find.text('Gastos'), findsOneWidget);
    expect(find.text('Estadísticas'), findsNothing);
    expect(find.text('Resumen'), findsOneWidget);
    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byIcon(Icons.trending_up), findsOneWidget);
    expect(find.byIcon(Icons.trending_down), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Icon &&
            widget.icon == Icons.trending_up &&
            widget.color == const Color(0xFF2E7D32),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Icon &&
            widget.icon == Icons.trending_down &&
            widget.color == const Color(0xFFC62828),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Icon &&
            widget.icon == Icons.home &&
            widget.color == const Color(0xFF424242),
      ),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Icon &&
            widget.icon == Icons.settings &&
            widget.color == const Color(0xFF424242),
      ),
      findsOneWidget,
    );
  });

  testWidgets('keeps one navigation bar while switching sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    for (final section in [
      'Ingresos',
      'Gastos',
      'Resumen',
      'Ajustes',
      'Inicio',
    ]) {
      await tester.tap(find.text(section));
      await tester.pumpAndSettle();
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    }
  });

  testWidgets('home shows the savings image without the old content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();

    expect(
      find.image(const AssetImage('images/savings_home.jpg')),
      findsOneWidget,
    );
    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('Esta es la página de inicio'), findsOneWidget);
    expect(find.text('Página de inicio.'), findsNothing);
    expect(find.byIcon(Icons.wallet), findsNothing);
  });

  testWidgets('summary shows incomes, expenses, and remaining balance', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'ingresos': jsonEncode([
        {
          'descripcion': 'Nómina',
          'importe': 2000.0,
          'categoria': 'Salario',
          'fecha': '2026-01-02T00:00:00.000',
          'recibido': true,
        },
        {
          'descripcion': 'Venta',
          'importe': 150.0,
          'categoria': 'Ventas',
          'fecha': '2026-01-03T00:00:00.000',
          'recibido': true,
        },
      ]),
      'gastos': jsonEncode([
        {
          'descripcion': 'Alquiler',
          'importe': 500.0,
          'categoria': 'Vivienda',
          'fecha': '2026-01-04T00:00:00.000',
          'pagado': true,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resumen'));
    await tester.pumpAndSettle();

    expect(find.text('Nómina'), findsOneWidget);
    expect(find.text('Venta'), findsOneWidget);
    expect(find.text('€ 1650,00'), findsOneWidget);

    final balanceTop = tester
        .getTopLeft(find.byKey(const Key('remaining-balance')))
        .dy;
    final totalsTop = tester
        .getTopLeft(find.byKey(const Key('summary-totals')))
        .dy;
    final firstMovementTop = tester.getTopLeft(find.text('Nómina')).dy;
    expect(balanceTop, lessThan(totalsTop));
    expect(totalsTop, lessThan(firstMovementTop));

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Alquiler'), findsOneWidget);
  });

  testWidgets('summary balance card follows the dark theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resumen'));
    await tester.pumpAndSettle();

    final tarjeta = tester.widget<Card>(
      find
          .ancestor(
            of: find.byKey(const Key('remaining-balance')),
            matching: find.byType(Card),
          )
          .first,
    );
    final tema = Theme.of(
      tester.element(find.byKey(const Key('remaining-balance'))),
    );

    expect(tarjeta.color, tema.colorScheme.surfaceContainerLow);
    expect(tarjeta.color, isNot(const Color(0xFFF0F5F1)));
  });

  testWidgets('summary chart compares the number of incomes and expenses', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'ingresos': jsonEncode([
        {
          'descripcion': 'Nómina',
          'importe': 2000.0,
          'categoria': 'Salario',
          'fecha': '2026-01-02T00:00:00.000',
          'recibido': true,
        },
        {
          'descripcion': 'Venta',
          'importe': 150.0,
          'categoria': 'Ventas',
          'fecha': '2026-01-03T00:00:00.000',
          'recibido': true,
        },
      ]),
      'gastos': jsonEncode([
        {
          'descripcion': 'Alquiler',
          'importe': 500.0,
          'categoria': 'Vivienda',
          'fecha': '2026-01-04T00:00:00.000',
          'pagado': true,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resumen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gráficas'));
    await tester.pumpAndSettle();

    expect(find.text('Cantidad de movimientos registrados'), findsOneWidget);
    expect(find.byKey(const Key('income-count')), findsOneWidget);
    expect(find.byKey(const Key('expense-count')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('income-count'))).data,
      '2',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('expense-count'))).data,
      '1',
    );
  });

  testWidgets('new income and expense buttons use the same style', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    final expenseButton = find.ancestor(
      of: find.text('Nuevo gasto'),
      matching: find.byType(ElevatedButton),
    );
    final expenseButtonSize = tester.getSize(expenseButton);
    final expenseLabel = tester.widget<Text>(find.text('Nuevo gasto'));

    await tester.tap(find.text('Ingresos'));
    await tester.pumpAndSettle();

    final incomeButton = find.ancestor(
      of: find.text('Nuevo ingreso'),
      matching: find.byType(ElevatedButton),
    );
    expect(tester.getSize(incomeButton), expenseButtonSize);
    expect(
      tester.widget<Text>(find.text('Nuevo ingreso')).style?.fontSize,
      expenseLabel.style?.fontSize,
    );
  });

  testWidgets('adds and stores income separately from expenses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ingresos'));
    await tester.pumpAndSettle();

    expect(find.text('Control de Ingresos'), findsOneWidget);
    await tester.tap(find.text('Nuevo ingreso'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('income-description-field')),
      'Nómina',
    );
    await tester.enterText(
      find.byKey(const Key('income-amount-field')),
      '1500,50',
    );
    await tester.tap(find.byKey(const Key('income-category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salario').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('income-save-button')));
    await tester.tap(find.byKey(const Key('income-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Nómina'), findsOneWidget);
    expect(find.text('€ 1500,50'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('€ 1500,50')).style?.color,
      const Color(0xFF2E7D32),
    );
    final preferencias = await SharedPreferences.getInstance();
    final ingresos = jsonDecode(preferencias.getString('ingresos')!) as List;
    expect(ingresos.single['descripcion'], 'Nómina');
    expect(preferencias.getString('gastos'), isNull);
  });

  testWidgets('long press edits and persists an income', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'ingresos': jsonEncode([
        {
          'descripcion': 'Nómina',
          'importe': 1500.0,
          'categoria': 'Salario',
          'fecha': '2026-01-02T00:00:00.000',
          'recibido': false,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ingresos'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Nómina'));
    await tester.pumpAndSettle();

    expect(find.text('Editar ingreso'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('income-description-field')),
          )
          .controller!
          .text,
      'Nómina',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('income-amount-field')))
          .controller!
          .text,
      '1500.0',
    );
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      false,
    );

    await tester.enterText(
      find.byKey(const Key('income-description-field')),
      'Nómina actualizada',
    );
    await tester.enterText(
      find.byKey(const Key('income-amount-field')),
      '1600',
    );
    await tester.ensureVisible(find.byKey(const Key('income-save-button')));
    await tester.tap(find.byKey(const Key('income-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Nómina'), findsNothing);
    expect(find.text('Nómina actualizada'), findsOneWidget);
    expect(find.text('€ 1600,00'), findsOneWidget);

    final preferencias = await SharedPreferences.getInstance();
    final ingresos = jsonDecode(preferencias.getString('ingresos')!) as List;
    expect(ingresos.single['descripcion'], 'Nómina actualizada');
    expect(ingresos.single['importe'], 1600);
    expect(ingresos.single['categoria'], 'Salario');
    expect(ingresos.single['fecha'], '2026-01-02T00:00:00.000');
    expect(ingresos.single['recibido'], false);
  });

  testWidgets('selects and deletes individual and all incomes', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'ingresos': jsonEncode([
        {
          'descripcion': 'Nómina',
          'importe': 1500.0,
          'categoria': 'Salario',
          'fecha': '2026-01-02T00:00:00.000',
          'recibido': true,
        },
        {
          'descripcion': 'Venta',
          'importe': 25.0,
          'categoria': 'Ventas',
          'fecha': '2026-01-03T00:00:00.000',
          'recibido': true,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ingresos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('select-incomes-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar seleccionados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();

    expect(find.text('Nómina'), findsNothing);
    expect(find.text('Venta'), findsOneWidget);
    var preferencias = await SharedPreferences.getInstance();
    var ingresosGuardados =
        jsonDecode(preferencias.getString('ingresos')!) as List<dynamic>;
    expect(ingresosGuardados, hasLength(1));
    expect(ingresosGuardados.single['descripcion'], 'Venta');

    await tester.tap(find.byKey(const Key('select-incomes-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seleccionar todos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar seleccionados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();

    expect(find.text('Aún no tienes ingresos'), findsOneWidget);
    preferencias = await SharedPreferences.getInstance();
    ingresosGuardados =
        jsonDecode(preferencias.getString('ingresos')!) as List<dynamic>;
    expect(ingresosGuardados, isEmpty);
  });

  testWidgets('expense form offers the Education category', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuevo gasto'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Educación').last);
    await tester.pumpAndSettle();

    expect(find.text('Educación'), findsOneWidget);
  });

  testWidgets('description field supports Spanish accented characters', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuevo gasto'));
    await tester.pumpAndSettle();

    final descriptionTextField = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('description-field')),
        matching: find.byType(TextField),
      ),
    );
    expect(descriptionTextField.hintLocales, const [Locale('es', 'ES')]);

    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Reuni´on en Málaga',
    );
    await tester.enterText(find.byKey(const Key('amount-field')), '12.50');
    await tester.tap(find.byKey(const Key('category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentación').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-button')));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Reunión en Málaga'), findsOneWidget);
    final preferencias = await SharedPreferences.getInstance();
    final gastos = jsonDecode(preferencias.getString('gastos')!) as List;
    expect(gastos.single['descripcion'], 'Reunión en Málaga');
  });

  testWidgets('rejects expense amounts that are not greater than zero', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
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

  testWidgets('saved expenses appear together in the home list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuevo gasto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('description-field')), 'Libro');
    await tester.enterText(find.byKey(const Key('amount-field')), '12,50');
    await tester.tap(find.byKey(const Key('category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Educación').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-button')));

    expect(
      find.image(const AssetImage('web/images/guardar.png')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Libro'), findsOneWidget);
    expect(find.text('€ 12,50'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('€ 12,50')).style?.color,
      const Color(0xFFC62828),
    );
    expect(find.textContaining('Educación ·'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Libro'), findsOneWidget);

    await tester.tap(find.text('Nuevo gasto'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Cuaderno',
    );
    await tester.enterText(find.byKey(const Key('amount-field')), '5');
    await tester.tap(find.byKey(const Key('category-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentación').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-button')));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Libro'), findsOneWidget);
    expect(find.text('Cuaderno'), findsOneWidget);
  });

  testWidgets('searches and filters expenses by description and category', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'gastos': jsonEncode([
        {
          'descripcion': 'Factura de luz',
          'importe': 48.75,
          'categoria': 'Servicios',
          'fecha': '2026-12-13T00:00:00.000',
          'pagado': true,
        },
        {
          'descripcion': 'Abono transporte',
          'importe': 32.0,
          'categoria': 'Transporte',
          'fecha': '2026-12-15T00:00:00.000',
          'pagado': false,
        },
        {
          'descripcion': 'Compra semanal',
          'importe': 64.5,
          'categoria': 'Alimentación',
          'fecha': '2026-12-17T00:00:00.000',
          'pagado': true,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('expense-search-field')),
      'FACTURA',
    );
    await tester.pumpAndSettle();
    expect(find.text('Factura de luz'), findsOneWidget);
    expect(find.text('Abono transporte'), findsNothing);
    expect(find.text('Compra semanal'), findsNothing);

    await tester.enterText(find.byKey(const Key('expense-search-field')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('expense-category-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transporte').last);
    await tester.pumpAndSettle();

    expect(find.text('Abono transporte'), findsOneWidget);
    expect(find.text('Factura de luz'), findsNothing);
    expect(find.text('Compra semanal'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Pagados'));
    await tester.pumpAndSettle();
    expect(find.text('No se encontraron gastos'), findsOneWidget);
    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();
    expect(find.text('Factura de luz'), findsOneWidget);
    expect(find.text('Abono transporte'), findsOneWidget);
    expect(find.text('Compra semanal'), findsOneWidget);
  });

  testWidgets('long press edits and persists an expense', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'gastos': jsonEncode([
        {
          'descripcion': 'Libro',
          'importe': 12.5,
          'categoria': 'Educación',
          'fecha': '2026-01-02T00:00:00.000',
          'pagado': true,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Libro'));
    await tester.pumpAndSettle();

    expect(find.text('Editar gasto'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('description-field')))
          .controller!
          .text,
      'Libro',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('amount-field')))
          .controller!
          .text,
      '12.5',
    );

    await tester.enterText(
      find.byKey(const Key('description-field')),
      'Libro actualizado',
    );
    await tester.enterText(find.byKey(const Key('amount-field')), '20');
    await tester.ensureVisible(find.byKey(const Key('save-button')));
    await tester.tap(find.byKey(const Key('save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Libro'), findsNothing);
    expect(find.text('Libro actualizado'), findsOneWidget);
    expect(find.text('€ 20,00'), findsOneWidget);

    final preferencias = await SharedPreferences.getInstance();
    final gastos = jsonDecode(preferencias.getString('gastos')!) as List;
    expect(gastos.single['descripcion'], 'Libro actualizado');
    expect(gastos.single['importe'], 20);
    expect(gastos.single['categoria'], 'Educación');
    expect(gastos.single['fecha'], '2026-01-02T00:00:00.000');
    expect(gastos.single['pagado'], true);
  });

  testWidgets('selects and deletes individual and all expenses', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'gastos': jsonEncode([
        {
          'descripcion': 'Libro',
          'importe': 12.5,
          'categoria': 'Educación',
          'fecha': '2026-01-02T00:00:00.000',
          'pagado': true,
        },
        {
          'descripcion': 'Bus',
          'importe': 2.0,
          'categoria': 'Transporte',
          'fecha': '2026-01-03T00:00:00.000',
          'pagado': false,
        },
      ]),
    });

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('select-expenses-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar seleccionados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();

    expect(find.text('Libro'), findsNothing);
    expect(find.text('Bus'), findsOneWidget);
    var preferencias = await SharedPreferences.getInstance();
    var gastosGuardados =
        jsonDecode(preferencias.getString('gastos')!) as List<dynamic>;
    expect(gastosGuardados, hasLength(1));
    expect(gastosGuardados.single['descripcion'], 'Bus');

    await tester.tap(find.byKey(const Key('select-expenses-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seleccionar todos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar seleccionados'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();

    expect(find.text('Aún no tienes gastos'), findsOneWidget);
    preferencias = await SharedPreferences.getInstance();
    gastosGuardados =
        jsonDecode(preferencias.getString('gastos')!) as List<dynamic>;
    expect(gastosGuardados, isEmpty);
  });
}
