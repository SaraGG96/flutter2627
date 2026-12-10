import 'package:material_ui/material_ui.dart';

import '../data/movimientos_repository.dart';
import '../models/gasto.dart';
import '../models/ingreso.dart';

class ResumenPage extends StatefulWidget {
  const ResumenPage({super.key});

  @override
  State<ResumenPage> createState() => ResumenPageState();
}

class ResumenPageState extends State<ResumenPage> {
  final _repositorio = MovimientosRepository();
  final List<Gasto> _gastos = [];
  final List<Ingreso> _ingresos = [];
  bool _cargando = false;

  Future<void> cargarResumen() async {
    setState(() => _cargando = true);

    final gastos = await _repositorio.cargarGastos();
    final ingresos = await _repositorio.cargarIngresos();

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
