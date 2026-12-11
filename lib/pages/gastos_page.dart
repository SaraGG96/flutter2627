import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/movimientos_repository.dart';
import '../models/gasto.dart';
import '../widgets/boton_nuevo_movimiento.dart';
import 'nuevo_gasto_page.dart';

class GastosPage extends StatefulWidget {
  const GastosPage({super.key});

  @override
  State<GastosPage> createState() => _GastosPageState();
}

class _GastosPageState extends State<GastosPage> {
  final _repositorio = MovimientosRepository();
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
    final gastosGuardados = await _repositorio.cargarGastos();
    if (!mounted) return;
    setState(() {
      _gastos.addAll(gastosGuardados);
      _cargando = false;
    });
  }

  void _abrirFormulario() {
    Navigator.of(context).push(
      MaterialPageRoute<Gasto>(
        builder: (context) => NuevoGastoPage(onGuardar: _agregarGasto),
      ),
    );
  }

  Future<void> _editarGasto(int index) async {
    final gastoEditado = await Navigator.of(context).push<Gasto>(
      MaterialPageRoute<Gasto>(
        builder: (context) => NuevoGastoPage(gasto: _gastos[index]),
      ),
    );
    if (gastoEditado == null || !mounted) return;

    final gastosActualizados = List<Gasto>.of(_gastos)..[index] = gastoEditado;
    try {
      await _repositorio.guardarGastos(gastosActualizados);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el gasto')),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _gastos[index] = gastoEditado;
    });
  }

  Future<void> _agregarGasto(Gasto gasto) async {
    final nuevosGastos = [gasto, ..._gastos];
    await _repositorio.guardarGastos(nuevosGastos);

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
      await _repositorio.eliminarGastos(gastosRestantes);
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
                      BotonNuevoMovimiento(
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
                        onLongPress: _seleccionandoGastos
                            ? null
                            : () => _editarGasto(index),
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
            const Text(
              'Gestiona tus gastos personales\n'
              'de forma sencilla y eficiente.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: Color.fromARGB(255, 0, 0, 0),
              ),
            ),
            const SizedBox(height: 40),
            BotonNuevoMovimiento(
              texto: 'Nuevo gasto',
              onPressed: _abrirFormulario,
            ),
          ],
        ),
      ),
    );
  }
}
