import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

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

Widget _botonNuevoMovimiento({
  required String texto,
  required VoidCallback onPressed,
}) {
  return SizedBox(
    width: 210,
    height: 55,
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add),
      label: Text(texto, style: const TextStyle(fontSize: 18)),
    ),
  );
}

class Gasto {
  const Gasto({
    required this.descripcion,
    required this.importe,
    required this.categoria,
    required this.fecha,
    required this.pagado,
  });

  final String descripcion;
  final double importe;
  final String categoria;
  final DateTime fecha;
  final bool pagado;

  Map<String, Object> toJson() => {
    'descripcion': descripcion,
    'importe': importe,
    'categoria': categoria,
    'fecha': fecha.toIso8601String(),
    'pagado': pagado,
  };

  factory Gasto.fromJson(Map<String, dynamic> json) {
    return Gasto(
      descripcion: json['descripcion'] as String,
      importe: (json['importe'] as num).toDouble(),
      categoria: json['categoria'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
      pagado: json['pagado'] as bool,
    );
  }

  String get fechaFormateada =>
      '${fecha.day.toString().padLeft(2, '0')}/'
      '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  String get importeFormateado =>
      '€ ${importe.toStringAsFixed(2).replaceAll('.', ',')}';
}

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  int _indiceSeleccionado = 2;
  final _resumenKey = GlobalKey<_ResumenPageState>();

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

class GastosPage extends StatefulWidget {
  const GastosPage({super.key});

  @override
  State<GastosPage> createState() => _GastosPageState();
}

class _GastosPageState extends State<GastosPage> {
  final List<Gasto> _gastos = [];
  final Set<Gasto> _gastosSeleccionados = {};
  bool _cargando = true;
  bool _seleccionandoGastos = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cargarGastos());
  }

  Future<void> _cargarGastos() async {
    final preferencias = await SharedPreferences.getInstance();
    final datos = preferencias.getString('gastos') ?? '[]';
    final gastosGuardados = (jsonDecode(datos) as List<dynamic>)
        .map((gasto) => Gasto.fromJson(gasto as Map<String, dynamic>))
        .toList();

    if (!mounted) return;
    setState(() {
      _gastos.addAll(gastosGuardados);
      _cargando = false;
    });
  }

  void _abrirFormulario() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => NuevoGastoPage(onGuardar: _agregarGasto),
      ),
    );
  }

  Future<void> _agregarGasto(Gasto gasto) async {
    final preferencias = await SharedPreferences.getInstance();
    final nuevosGastos = [gasto, ..._gastos];
    final guardado = await preferencias.setString(
      'gastos',
      jsonEncode(nuevosGastos.map((gasto) => gasto.toJson()).toList()),
    );

    if (!guardado) {
      throw StateError('No se pudo guardar el gasto en el dispositivo.');
    }

    if (!mounted) return;
    setState(() => _gastos.insert(0, gasto));
  }

  void _alternarSeleccion(Gasto gasto) {
    setState(() {
      if (!_gastosSeleccionados.add(gasto)) {
        _gastosSeleccionados.remove(gasto);
      }
    });
  }

  void _alternarSeleccionTodos() {
    setState(() {
      if (_gastosSeleccionados.length == _gastos.length) {
        _gastosSeleccionados.clear();
      } else {
        _gastosSeleccionados
          ..clear()
          ..addAll(_gastos);
      }
    });
  }

  Future<void> _eliminarGastosSeleccionados() async {
    if (_gastosSeleccionados.isEmpty) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar gastos'),
        content: Text(
          '¿Quieres eliminar ${_gastosSeleccionados.length} '
          '${_gastosSeleccionados.length == 1 ? 'gasto' : 'gastos'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final gastosRestantes = _gastos
        .where((gasto) => !_gastosSeleccionados.contains(gasto))
        .toList();
    try {
      final preferencias = await SharedPreferences.getInstance();
      final guardado = await preferencias.setString(
        'gastos',
        jsonEncode(gastosRestantes.map((gasto) => gasto.toJson()).toList()),
      );
      if (!guardado) {
        throw StateError('No se pudieron eliminar los gastos.');
      }
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron eliminar los gastos')),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _gastos
        ..clear()
        ..addAll(gastosRestantes);
      _gastosSeleccionados.clear();
      _seleccionandoGastos = false;
    });
  }

  void _cancelarSeleccion() {
    setState(() {
      _gastosSeleccionados.clear();
      _seleccionandoGastos = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _cargando
        ? const Center(child: CircularProgressIndicator())
        : _gastos.isEmpty
        ? _construirBienvenida()
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _seleccionandoGastos ? 'Seleccionar gastos' : 'Gastos',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (_seleccionandoGastos) ...[
                      TextButton(
                        onPressed: _alternarSeleccionTodos,
                        child: Text(
                          _gastosSeleccionados.length == _gastos.length
                              ? 'Deseleccionar todos'
                              : 'Seleccionar todos',
                        ),
                      ),
                      IconButton(
                        tooltip: 'Eliminar seleccionados',
                        onPressed: _gastosSeleccionados.isEmpty
                            ? null
                            : _eliminarGastosSeleccionados,
                        icon: const Icon(Icons.delete),
                      ),
                      IconButton(
                        tooltip: 'Cancelar selección',
                        onPressed: _cancelarSeleccion,
                        icon: const Icon(Icons.close),
                      ),
                    ] else ...[
                      IconButton(
                        key: const Key('select-expenses-button'),
                        tooltip: 'Seleccionar gastos para eliminar',
                        onPressed: () {
                          setState(() => _seleccionandoGastos = true);
                        },
                        icon: const Icon(Icons.delete_outline, size: 20),
                      ),
                      _botonNuevoMovimiento(
                        texto: 'Nuevo gasto',
                        onPressed: _abrirFormulario,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _gastos.length,
                  itemBuilder: (context, index) {
                    final gasto = _gastos[index];
                    return Card(
                      child: ListTile(
                        onTap: _seleccionandoGastos
                            ? () => _alternarSeleccion(gasto)
                            : null,
                        leading: _seleccionandoGastos
                            ? Checkbox(
                                value: _gastosSeleccionados.contains(gasto),
                                onChanged: (_) => _alternarSeleccion(gasto),
                              )
                            : const CircleAvatar(
                                child: Icon(Icons.receipt_long),
                              ),
                        title: Text(gasto.descripcion),
                        subtitle: Text(
                          '${gasto.categoria} · ${gasto.fechaFormateada} · '
                          '${gasto.pagado ? 'Pagado' : 'Pendiente'}',
                        ),
                        trailing: Text(
                          gasto.importeFormateado,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFC62828),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
  }

  Widget _construirBienvenida() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.receipt_long,
              size: 80,
              color: Color.fromARGB(255, 218, 62, 62),
            ),
            const SizedBox(height: 30),
            const Text(
              'Aún no tienes gastos',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              'Gestiona tus gastos personales\n'
              'de forma sencilla y eficiente.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: const Color.fromARGB(255, 0, 0, 0),
              ),
            ),
            const SizedBox(height: 40),
            _botonNuevoMovimiento(
              texto: 'Nuevo gasto',
              onPressed: _abrirFormulario,
            ),
          ],
        ),
      ),
    );
  }
}

class Ingreso {
  const Ingreso({
    required this.descripcion,
    required this.importe,
    required this.categoria,
    required this.fecha,
    required this.recibido,
  });

  final String descripcion;
  final double importe;
  final String categoria;
  final DateTime fecha;
  final bool recibido;

  Map<String, Object> toJson() => {
    'descripcion': descripcion,
    'importe': importe,
    'categoria': categoria,
    'fecha': fecha.toIso8601String(),
    'recibido': recibido,
  };

  factory Ingreso.fromJson(Map<String, dynamic> json) {
    return Ingreso(
      descripcion: json['descripcion'] as String,
      importe: (json['importe'] as num).toDouble(),
      categoria: json['categoria'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
      recibido: json['recibido'] as bool,
    );
  }

  String get fechaFormateada =>
      '${fecha.day.toString().padLeft(2, '0')}/'
      '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  String get importeFormateado =>
      '€ ${importe.toStringAsFixed(2).replaceAll('.', ',')}';
}

class IngresosPage extends StatefulWidget {
  const IngresosPage({super.key});

  @override
  State<IngresosPage> createState() => _IngresosPageState();
}

class _IngresosPageState extends State<IngresosPage> {
  final List<Ingreso> _ingresos = [];
  final Set<Ingreso> _ingresosSeleccionados = {};
  bool _cargando = true;
  bool _seleccionandoIngresos = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cargarIngresos());
  }

  Future<void> _cargarIngresos() async {
    final preferencias = await SharedPreferences.getInstance();
    final datos = preferencias.getString('ingresos') ?? '[]';
    final ingresosGuardados = (jsonDecode(datos) as List<dynamic>)
        .map((ingreso) => Ingreso.fromJson(ingreso as Map<String, dynamic>))
        .toList();

    if (!mounted) return;
    setState(() {
      _ingresos.addAll(ingresosGuardados);
      _cargando = false;
    });
  }

  void _abrirFormulario() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => NuevoIngresoPage(onGuardar: _agregarIngreso),
      ),
    );
  }

  Future<void> _agregarIngreso(Ingreso ingreso) async {
    final preferencias = await SharedPreferences.getInstance();
    final nuevosIngresos = [ingreso, ..._ingresos];
    final guardado = await preferencias.setString(
      'ingresos',
      jsonEncode(nuevosIngresos.map((ingreso) => ingreso.toJson()).toList()),
    );

    if (!guardado) {
      throw StateError('No se pudo guardar el ingreso en el dispositivo.');
    }

    if (!mounted) return;
    setState(() => _ingresos.insert(0, ingreso));
  }

  void _alternarSeleccion(Ingreso ingreso) {
    setState(() {
      if (!_ingresosSeleccionados.add(ingreso)) {
        _ingresosSeleccionados.remove(ingreso);
      }
    });
  }

  void _alternarSeleccionTodos() {
    setState(() {
      if (_ingresosSeleccionados.length == _ingresos.length) {
        _ingresosSeleccionados.clear();
      } else {
        _ingresosSeleccionados
          ..clear()
          ..addAll(_ingresos);
      }
    });
  }

  Future<void> _eliminarIngresosSeleccionados() async {
    if (_ingresosSeleccionados.isEmpty) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar ingresos'),
        content: Text(
          '¿Quieres eliminar ${_ingresosSeleccionados.length} '
          '${_ingresosSeleccionados.length == 1 ? 'ingreso' : 'ingresos'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final ingresosRestantes = _ingresos
        .where((ingreso) => !_ingresosSeleccionados.contains(ingreso))
        .toList();
    try {
      final preferencias = await SharedPreferences.getInstance();
      final guardado = await preferencias.setString(
        'ingresos',
        jsonEncode(
          ingresosRestantes.map((ingreso) => ingreso.toJson()).toList(),
        ),
      );
      if (!guardado) {
        throw StateError('No se pudieron eliminar los ingresos.');
      }
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron eliminar los ingresos')),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _ingresos
        ..clear()
        ..addAll(ingresosRestantes);
      _ingresosSeleccionados.clear();
      _seleccionandoIngresos = false;
    });
  }

  void _cancelarSeleccion() {
    setState(() {
      _ingresosSeleccionados.clear();
      _seleccionandoIngresos = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _cargando
        ? const Center(child: CircularProgressIndicator())
        : _ingresos.isEmpty
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.savings, size: 80, color: Color(0xFF2E7D32)),
                  const SizedBox(height: 24),
                  const Text(
                    'Aún no tienes ingresos',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Añade tus ingresos para\n'
                    'tenerlos organizados.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      color: Color.fromARGB(255, 0, 0, 0),
                    ),
                  ),
                  const SizedBox(height: 32),
                  _botonNuevoMovimiento(
                    texto: 'Nuevo ingreso',
                    onPressed: _abrirFormulario,
                  ),
                ],
              ),
            ),
          )
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _seleccionandoIngresos
                            ? 'Seleccionar ingresos'
                            : 'Ingresos',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (_seleccionandoIngresos) ...[
                      TextButton(
                        onPressed: _alternarSeleccionTodos,
                        child: Text(
                          _ingresosSeleccionados.length == _ingresos.length
                              ? 'Deseleccionar todos'
                              : 'Seleccionar todos',
                        ),
                      ),
                      IconButton(
                        tooltip: 'Eliminar seleccionados',
                        onPressed: _ingresosSeleccionados.isEmpty
                            ? null
                            : _eliminarIngresosSeleccionados,
                        icon: const Icon(Icons.delete),
                      ),
                      IconButton(
                        tooltip: 'Cancelar selección',
                        onPressed: _cancelarSeleccion,
                        icon: const Icon(Icons.close),
                      ),
                    ] else ...[
                      IconButton(
                        key: const Key('select-incomes-button'),
                        tooltip: 'Seleccionar ingresos para eliminar',
                        onPressed: () {
                          setState(() => _seleccionandoIngresos = true);
                        },
                        icon: const Icon(Icons.delete_outline, size: 20),
                      ),
                      _botonNuevoMovimiento(
                        texto: 'Nuevo ingreso',
                        onPressed: _abrirFormulario,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _ingresos.length,
                  itemBuilder: (context, index) {
                    final ingreso = _ingresos[index];
                    return Card(
                      child: ListTile(
                        onTap: _seleccionandoIngresos
                            ? () => _alternarSeleccion(ingreso)
                            : null,
                        leading: _seleccionandoIngresos
                            ? Checkbox(
                                value: _ingresosSeleccionados.contains(ingreso),
                                onChanged: (_) => _alternarSeleccion(ingreso),
                              )
                            : const CircleAvatar(
                                child: Icon(Icons.attach_money),
                              ),
                        title: Text(ingreso.descripcion),
                        subtitle: Text(
                          '${ingreso.categoria} · ${ingreso.fechaFormateada} · '
                          '${ingreso.recibido ? 'Recibido' : 'Pendiente'}',
                        ),
                        trailing: Text(
                          ingreso.importeFormateado,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
  }
}

class ResumenPage extends StatefulWidget {
  const ResumenPage({super.key});

  @override
  State<ResumenPage> createState() => _ResumenPageState();
}

class _ResumenPageState extends State<ResumenPage> {
  final List<Gasto> _gastos = [];
  final List<Ingreso> _ingresos = [];
  bool _cargando = false;

  Future<void> cargarResumen() async {
    setState(() => _cargando = true);

    final preferencias = await SharedPreferences.getInstance();
    final gastos =
        (jsonDecode(preferencias.getString('gastos') ?? '[]') as List<dynamic>)
            .map((gasto) => Gasto.fromJson(gasto as Map<String, dynamic>))
            .toList();
    final ingresos =
        (jsonDecode(preferencias.getString('ingresos') ?? '[]')
                as List<dynamic>)
            .map((ingreso) => Ingreso.fromJson(ingreso as Map<String, dynamic>))
            .toList();

    if (!mounted) return;
    setState(() {
      _gastos
        ..clear()
        ..addAll(gastos);
      _ingresos
        ..clear()
        ..addAll(ingresos);
      _cargando = false;
    });
  }

  double get _totalIngresos =>
      _ingresos.fold(0, (total, ingreso) => total + ingreso.importe);

  double get _totalGastos =>
      _gastos.fold(0, (total, gasto) => total + gasto.importe);

  double get _dineroRestante => _totalIngresos - _totalGastos;

  String _formatearImporte(double importe) =>
      '€ ${importe.toStringAsFixed(2).replaceAll('.', ',')}';

  Widget _construirEncabezado(String titulo, double total, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            _formatearImporte(total),
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _construirFila({
    required String descripcion,
    required String detalle,
    required String importe,
    required Color color,
  }) {
    return Card(
      child: ListTile(
        title: Text(descripcion),
        subtitle: Text(detalle),
        trailing: Text(
          importe,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _construirEncabezado(
                'Ingresos',
                _totalIngresos,
                const Color(0xFF2E7D32),
              ),
              if (_ingresos.isEmpty)
                const ListTile(title: Text('No hay ingresos registrados'))
              else
                ..._ingresos.map(
                  (ingreso) => _construirFila(
                    descripcion: ingreso.descripcion,
                    detalle:
                        '${ingreso.categoria} · ${ingreso.fechaFormateada} · '
                        '${ingreso.recibido ? 'Recibido' : 'Pendiente'}',
                    importe: ingreso.importeFormateado,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
              _construirEncabezado(
                'Gastos',
                _totalGastos,
                const Color(0xFFC62828),
              ),
              if (_gastos.isEmpty)
                const ListTile(title: Text('No hay gastos registrados'))
              else
                ..._gastos.map(
                  (gasto) => _construirFila(
                    descripcion: gasto.descripcion,
                    detalle:
                        '${gasto.categoria} · ${gasto.fechaFormateada} · '
                        '${gasto.pagado ? 'Pagado' : 'Pendiente'}',
                    importe: gasto.importeFormateado,
                    color: const Color(0xFFC62828),
                  ),
                ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            border: Border(
              top: BorderSide(color: Theme.of(context).dividerColor),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Dinero restante',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  _formatearImporte(_dineroRestante),
                  key: const Key('remaining-balance'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _dineroRestante < 0
                        ? const Color(0xFFC62828)
                        : const Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class NuevoIngresoPage extends StatefulWidget {
  const NuevoIngresoPage({super.key, required this.onGuardar});

  final Future<void> Function(Ingreso ingreso) onGuardar;

  @override
  State<NuevoIngresoPage> createState() => _NuevoIngresoPageState();
}

class _NuevoIngresoPageState extends State<NuevoIngresoPage> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _importeController = TextEditingController();
  final _categorias = [
    'Salario',
    'Freelance',
    'Ventas',
    'Inversiones',
    'Otros',
  ];

  String? _categoria;
  DateTime _fecha = DateTime.now();
  bool _recibido = true;

  @override
  void dispose() {
    _descripcionController.dispose();
    _importeController.dispose();
    super.dispose();
  }

  String? _validarDescripcion(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduzca una descripción';
    }
    return null;
  }

  String? _validarImporte(String? valor) {
    final importe = double.tryParse(valor?.trim().replaceAll(',', '.') ?? '');
    if (importe == null || !importe.isFinite || importe <= 0) {
      return 'El importe debe ser mayor que cero';
    }
    return null;
  }

  Future<void> _guardarIngreso() async {
    if (!_formKey.currentState!.validate()) return;

    final ingreso = Ingreso(
      descripcion: _descripcionController.text.trim(),
      importe: double.parse(
        _importeController.text.trim().replaceAll(',', '.'),
      ),
      categoria: _categoria!,
      fecha: _fecha,
      recibido: _recibido,
    );
    try {
      await widget.onGuardar(ingreso);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el ingreso')),
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (fecha != null) {
      setState(() => _fecha = fecha);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo ingreso')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('income-description-field'),
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                validator: _validarDescripcion,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('income-amount-field'),
                controller: _importeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Importe',
                  border: OutlineInputBorder(),
                  prefixText: '€ ',
                ),
                validator: _validarImporte,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const Key('income-category-field'),
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: _categorias
                    .map(
                      (categoria) => DropdownMenuItem(
                        value: categoria,
                        child: Text(categoria),
                      ),
                    )
                    .toList(),
                onChanged: (categoria) {
                  setState(() => _categoria = categoria);
                },
                validator: (valor) {
                  if (valor == null) return 'Seleccione una categoría';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Fecha'),
                subtitle: Text(
                  '${_fecha.day.toString().padLeft(2, '0')}/'
                  '${_fecha.month.toString().padLeft(2, '0')}/${_fecha.year}',
                ),
                trailing: IconButton(
                  tooltip: 'Seleccionar fecha',
                  onPressed: _seleccionarFecha,
                  icon: const Icon(Icons.edit_calendar),
                ),
                onTap: _seleccionarFecha,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Recibido'),
                value: _recibido,
                onChanged: (valor) {
                  setState(() => _recibido = valor ?? false);
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const Key('income-save-button'),
                onPressed: _guardarIngreso,
                icon: Image.asset(
                  'web/images/guardar.png',
                  width: 24,
                  height: 24,
                ),
                label: const Text('Guardar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NuevoGastoPage extends StatefulWidget {
  const NuevoGastoPage({super.key, required this.onGuardar});

  final Future<void> Function(Gasto gasto) onGuardar;

  @override
  State<NuevoGastoPage> createState() => _NuevoGastoPageState();
}

class _NuevoGastoPageState extends State<NuevoGastoPage> {
  final _formKey = GlobalKey<FormState>();
  final _descripcionController = TextEditingController();
  final _importeController = TextEditingController();
  final _categorias = [
    'Alimentación',
    'Transporte',
    'Vivienda',
    'Ocio',
    'Salud',
    'Educación',
  ];

  String? _categoria;
  DateTime _fecha = DateTime.now();
  bool _pagado = false;

  @override
  void dispose() {
    _descripcionController.dispose();
    _importeController.dispose();
    super.dispose();
  }

  String? _validarDescripcion(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduzca una descripción';
    }
    return null;
  }

  TextEditingValue _formatearDescripcion(
    TextEditingValue _,
    TextEditingValue nuevoValor,
  ) {
    if (!nuevoValor.composing.isCollapsed) return nuevoValor;

    final texto = _normalizarAcentos(nuevoValor.text);
    if (texto == nuevoValor.text) return nuevoValor;

    int ajustarPosicion(int posicion) {
      if (posicion < 0) return posicion;
      return _normalizarAcentos(nuevoValor.text.substring(0, posicion)).length;
    }

    return nuevoValor.copyWith(
      text: texto,
      selection: TextSelection(
        baseOffset: ajustarPosicion(nuevoValor.selection.baseOffset),
        extentOffset: ajustarPosicion(nuevoValor.selection.extentOffset),
      ),
    );
  }

  String _normalizarAcentos(String texto) {
    const vocalesAcentuadas = {
      '´a': 'á',
      '´e': 'é',
      '´i': 'í',
      '´o': 'ó',
      '´u': 'ú',
      '´A': 'Á',
      '´E': 'É',
      '´I': 'Í',
      '´O': 'Ó',
      '´U': 'Ú',
    };

    return texto.replaceAllMapped(
      RegExp(r'´[aAeEiIoOuU]'),
      (coincidencia) => vocalesAcentuadas[coincidencia[0]]!,
    );
  }

  String? _validarImporte(String? valor) {
    final importe = double.tryParse(valor?.trim().replaceAll(',', '.') ?? '');
    if (importe == null || !importe.isFinite || importe <= 0) {
      return 'El importe debe ser mayor que cero';
    }
    return null;
  }

  Future<void> _guardarGasto() async {
    if (_formKey.currentState!.validate()) {
      final gasto = Gasto(
        descripcion: _descripcionController.text.trim(),
        importe: double.parse(
          _importeController.text.trim().replaceAll(',', '.'),
        ),
        categoria: _categoria!,
        fecha: _fecha,
        pagado: _pagado,
      );
      try {
        await widget.onGuardar(gasto);
      } on StateError {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar el gasto')),
        );
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (fecha != null) {
      setState(() => _fecha = fecha);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo gasto')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('description-field'),
                controller: _descripcionController,
                keyboardType: TextInputType.text,
                hintLocales: const [Locale('es', 'ES')],
                inputFormatters: [
                  TextInputFormatter.withFunction(_formatearDescripcion),
                ],
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                validator: _validarDescripcion,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('amount-field'),
                controller: _importeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Importe',
                  border: OutlineInputBorder(),
                  prefixText: '€ ',
                ),
                validator: _validarImporte,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const Key('category-field'),
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: _categorias
                    .map(
                      (categoria) => DropdownMenuItem(
                        value: categoria,
                        child: Text(categoria),
                      ),
                    )
                    .toList(),
                onChanged: (categoria) {
                  setState(() => _categoria = categoria);
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Seleccione una categoría';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Fecha'),
                subtitle: Text(
                  '${_fecha.day.toString().padLeft(2, '0')}/'
                  '${_fecha.month.toString().padLeft(2, '0')}/${_fecha.year}',
                ),
                trailing: IconButton(
                  tooltip: 'Seleccionar fecha',
                  onPressed: _seleccionarFecha,
                  icon: const Icon(Icons.edit_calendar),
                ),
                onTap: _seleccionarFecha,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pagado'),
                value: _pagado,
                onChanged: (valor) {
                  setState(() => _pagado = valor ?? false);
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const Key('save-button'),
                onPressed: _guardarGasto,
                icon: Image.asset(
                  'web/images/guardar.png',
                  width: 24,
                  height: 24,
                ),
                label: const Text('Guardar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
