import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/movimientos_repository.dart';
import '../models/ingreso.dart';
import '../widgets/boton_nuevo_movimiento.dart';
import 'nuevo_ingreso_page.dart';

class IngresosPage extends StatefulWidget {
  const IngresosPage({super.key});

  @override
  State<IngresosPage> createState() => _IngresosPageState();
}

class _IngresosPageState extends State<IngresosPage> {
  final _repositorio = MovimientosRepository();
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
    final ingresosGuardados = await _repositorio.cargarIngresos();
    if (!mounted) return;
    setState(() {
      _ingresos.addAll(ingresosGuardados);
      _cargando = false;
    });
  }

  void _abrirFormulario() {
    Navigator.of(context).push(
      MaterialPageRoute<Ingreso>(
        builder: (context) => NuevoIngresoPage(onGuardar: _agregarIngreso),
      ),
    );
  }

  Future<void> _editarIngreso(int index) async {
    final ingresoEditado = await Navigator.of(context).push<Ingreso>(
      MaterialPageRoute<Ingreso>(
        builder: (context) => NuevoIngresoPage(ingreso: _ingresos[index]),
      ),
    );
    if (ingresoEditado == null || !mounted) return;

    final ingresosActualizados = List<Ingreso>.of(_ingresos)
      ..[index] = ingresoEditado;
    try {
      await _repositorio.guardarIngresos(ingresosActualizados);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el ingreso')),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _ingresos[index] = ingresoEditado;
    });
  }

  Future<void> _agregarIngreso(Ingreso ingreso) async {
    final nuevosIngresos = [ingreso, ..._ingresos];
    await _repositorio.guardarIngresos(nuevosIngresos);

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
      await _repositorio.eliminarIngresos(ingresosRestantes);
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
        ? _construirBienvenida()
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
                      BotonNuevoMovimiento(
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
                        onLongPress: _seleccionandoIngresos
                            ? null
                            : () => _editarIngreso(index),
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

  Widget _construirBienvenida() {
    return Center(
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
            BotonNuevoMovimiento(
              texto: 'Nuevo ingreso',
              onPressed: _abrirFormulario,
            ),
          ],
        ),
      ),
    );
  }
}
