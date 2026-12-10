import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'pages/gastos_page.dart';
import 'pages/ingresos_page.dart';
import 'pages/resumen_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de gastos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 177, 91, 199),
        ),
      ),
      home: const InicioPage(),
    );
  }
}

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  int _indiceSeleccionado = 2;
  final _resumenKey = GlobalKey<ResumenPageState>();

  static const _titulos = [
    'Inicio',
    'Control de ingresos',
    'Control de gastos',
    'Resumen',
    'Ajustes',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_indiceSeleccionado]),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: const Color.fromARGB(255, 218, 213, 213),
      ),
      body: IndexedStack(
        index: _indiceSeleccionado,
        children: [
          const _InicioDashboard(),
          const IngresosPage(),
          const GastosPage(),
          ResumenPage(key: _resumenKey),
          const _PaginaInformativa(
            mensaje: 'Los ajustes estarán disponibles próximamente.',
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _indiceSeleccionado,
        onTap: (indice) {
          setState(() => _indiceSeleccionado = indice);
          if (indice == 3) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final resumen = _resumenKey.currentState;
              if (resumen != null) unawaited(resumen.cargarResumen());
            });
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home, color: Color(0xFF424242)),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.savings, color: Color(0xFF2E7D32)),
            label: 'Ingresos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long, color: Color(0xFFC62828)),
            label: 'Gastos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart, color: Color(0xFF424242)),
            label: 'Resumen',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings, color: Color(0xFF424242)),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}

class _InicioDashboard extends StatelessWidget {
  const _InicioDashboard();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wallet, size: 80),
            SizedBox(height: 24),
            Text(
              'Bienvenido',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'Página de inicio.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaginaInformativa extends StatelessWidget {
  const _PaginaInformativa({required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(mensaje, textAlign: TextAlign.center),
      ),
    );
  }
}
