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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF456B5D)),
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
    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            0.843,
            0.143,
            0.014,
            0,
            0,
            0.043,
            0.942,
            0.014,
            0,
            0,
            0.043,
            0.143,
            0.814,
            0,
            0,
            0,
            0,
            0,
            1,
            0,
          ]),
          child: Image.asset('images/savings_home.jpg', fit: BoxFit.cover),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xEAF8F6F0),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xBFFFFFFF)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 24,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 44,
                    height: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(0xFFC69B55),
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Bienvenido',
                    style: TextStyle(
                      color: Color(0xFF173B35),
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Esta es la página de inicio',
                    style: TextStyle(
                      color: Color(0xFF53615C),
                      fontSize: 18,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
