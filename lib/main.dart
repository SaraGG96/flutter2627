// flutter emulators --launch Pixel_9
// flutter run

import 'package:material_ui/material_ui.dart';

import 'app.dart';

export 'app.dart';
export 'models/gasto.dart';
export 'models/ingreso.dart';
export 'pages/gastos_page.dart';
export 'pages/ingresos_page.dart';
export 'pages/nuevo_gasto_page.dart';
export 'pages/nuevo_ingreso_page.dart';
export 'pages/resumen_page.dart';
export 'pages/ajustes_page.dart';

void main() {
  runApp(const MyApp());
}
