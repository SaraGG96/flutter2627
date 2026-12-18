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
  final _busquedaController = TextEditingController();
  final List<Gasto> _gastos = [];
  final Set<Gasto> _gastosSeleccionados = {};
  bool _cargando = true;
  bool _seleccionandoGastos = false;
  String _categoriaSeleccionada = 'Todas';
  String _estadoSeleccionado = 'Todos';

  List<String> get _categorias {
    final categorias = _gastos.map((gasto) => gasto.categoria).toSet().toList()
      ..sort();
    return ['Todas', ...categorias];
  }

  List<Gasto> get _gastosFiltrados {
    final busqueda = _busquedaController.text.trim().toLowerCase();

    return _gastos.where((gasto) {
      final coincideDescripcion = gasto.descripcion.toLowerCase().contains(
        busqueda,
      );
      final coincideCategoria =
          _categoriaSeleccionada == 'Todas' ||
          gasto.categoria == _categoriaSeleccionada;
      final coincideEstado =
          _estadoSeleccionado == 'Todos' ||
          (_estadoSeleccionado == 'Pagados' && gasto.pagado) ||
          (_estadoSeleccionado == 'Pendientes' && !gasto.pagado);

      return coincideDescripcion && coincideCategoria && coincideEstado;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_cargarGastos());
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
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

  Future<void> _editarGasto(Gasto gasto) async {
    final index = _gastos.indexOf(gasto);
    final gastoEditado = await Navigator.of(context).push<Gasto>(
      MaterialPageRoute<Gasto>(
        builder: (context) => NuevoGastoPage(gasto: gasto),
      ),
    );
    if (gastoEditado == null || !mounted || index == -1) return;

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
      _restablecerCategoriaSiNoExiste();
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
    final gastosVisibles = _gastosFiltrados;
    setState(() {
      if (gastosVisibles.isNotEmpty &&
          gastosVisibles.every(_gastosSeleccionados.contains)) {
        _gastosSeleccionados.removeAll(gastosVisibles);
      } else {
        _gastosSeleccionados.addAll(gastosVisibles);
      }
    });
  }

  void _restablecerCategoriaSiNoExiste() {
    if (_categoriaSeleccionada != 'Todas' &&
        !_gastos.any((gasto) => gasto.categoria == _categoriaSeleccionada)) {
      _categoriaSeleccionada = 'Todas';
    }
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
      _restablecerCategoriaSiNoExiste();
    });
  }

  void _cancelarSeleccion() {
    setState(() {
      _gastosSeleccionados.clear();
      _seleccionandoGastos = false;
    });
  }

  void _limpiarFiltros() {
    setState(() {
      _busquedaController.clear();
      _categoriaSeleccionada = 'Todas';
      _estadoSeleccionado = 'Todos';
      _gastosSeleccionados.clear();
    });
  }

  Widget _construirFiltros() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                flex: 5,
                child: TextField(
                  key: const Key('expense-search-field'),
                  controller: _busquedaController,
                  onChanged: (_) {
                    setState(() => _gastosSeleccionados.clear());
                  },
                  decoration: const InputDecoration(
                    hintText: 'Buscar descripción',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: DropdownButtonFormField<String>(
                  key: const Key('expense-category-filter'),
                  initialValue: _categoriaSeleccionada,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  items: _categorias
                      .map(
                        (categoria) => DropdownMenuItem(
                          value: categoria,
                          child: Text(
                            categoria,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (categoria) {
                    if (categoria == null) return;
                    setState(() {
                      _categoriaSeleccionada = categoria;
                      _gastosSeleccionados.clear();
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: ['Todos', 'Pendientes', 'Pagados'].map((estado) {
              return FilterChip(
                label: Text(estado),
                selected: _estadoSeleccionado == estado,
                onSelected: (_) {
                  setState(() {
                    _estadoSeleccionado = estado;
                    _gastosSeleccionados.clear();
                  });
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _construirSinResultados() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('No se encontraron gastos'),
          TextButton(
            onPressed: _limpiarFiltros,
            child: const Text('Limpiar filtros'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gastosVisibles = _gastosFiltrados;

    return _cargando
        ? const Center(child: CircularProgressIndicator())
        : _gastos.isEmpty
        ? _construirBienvenida()
        : Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 25),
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
                        onPressed: gastosVisibles.isEmpty
                            ? null
                            : _alternarSeleccionTodos,
                        child: Text(
                          gastosVisibles.isNotEmpty &&
                                  gastosVisibles.every(
                                    _gastosSeleccionados.contains,
                                  )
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
              _construirFiltros(),
              Expanded(
                child: gastosVisibles.isEmpty
                    ? _construirSinResultados()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: gastosVisibles.length,
                        itemBuilder: (context, index) {
                          final gasto = gastosVisibles[index];
                          return Card(
                            child: ListTile(
                              onTap: _seleccionandoGastos
                                  ? () => _alternarSeleccion(gasto)
                                  : null,
                              onLongPress: _seleccionandoGastos
                                  ? null
                                  : () => _editarGasto(gasto),
                              leading: _seleccionandoGastos
                                  ? Checkbox(
                                      value: _gastosSeleccionados.contains(
                                        gasto,
                                      ),
                                      onChanged: (_) =>
                                          _alternarSeleccion(gasto),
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
