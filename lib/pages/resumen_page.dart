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

  Widget _construirResumenTotal(BuildContext context) {
    final colorBalance = _dineroRestante < 0
        ? const Color(0xFFC62828)
        : const Color(0xFF2E7D32);

    return Card(
      color: const Color.fromARGB(255, 255, 244, 252),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Balance total',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _formatearImporte(_dineroRestante),
              key: const Key('remaining-balance'),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: colorBalance,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              key: const Key('summary-totals'),
              children: [
                Expanded(
                  child: _construirTotalMovimiento(
                    titulo: 'Ingresos',
                    total: _totalIngresos,
                    color: const Color(0xFF2E7D32),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _construirTotalMovimiento(
                    titulo: 'Gastos',
                    total: _totalGastos,
                    color: const Color(0xFFC62828),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTotalMovimiento({
    required String titulo,
    required double total,
    required Color color,
  }) {
    return Column(
      children: [
        Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(
          _formatearImporte(total),
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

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
              _construirResumenTotal(context),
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
      ],
    );
  }
}
