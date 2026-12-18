import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/gasto.dart';
import '../models/ingreso.dart';

class AjustesPage extends StatefulWidget {
  const AjustesPage({super.key, required this.onCambiarTema});

  final ValueChanged<bool> onCambiarTema;

  @override
  State<AjustesPage> createState() => _AjustesPageState();
}

class _AjustesPageState extends State<AjustesPage> {
  bool _modoOscuro = false;

  @override
  void initState() {
    super.initState();
    _cargarModoOscuro();
  }

  Future<void> _cargarModoOscuro() async {
    final preferencias = await SharedPreferences.getInstance();
    final modoOscuro = preferencias.getBool('modoOscuro') ?? false;
    if (!mounted) return;
    setState(() {
      _modoOscuro = modoOscuro;
    });
    widget.onCambiarTema(modoOscuro);
  }

  Future<void> _guardarPreferencias(String clave, bool valor) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setBool(clave, valor);
  }

  Future<void> _cargarDatosDePrueba() async {
    final preferencias = await SharedPreferences.getInstance();
    final ahora = DateTime.now();

    final gastos = [
      Gasto(
        descripcion: 'Alquiler',
        importe: 500,
        categoria: 'Vivienda',
        fecha: ahora,
        pagado: true,
      ),
      Gasto(
        descripcion: 'Supermercado',
        importe: 120,
        categoria: 'Alimentación',
        fecha: ahora.subtract(const Duration(days: 1)),
        pagado: true,
      ),
    ];
    final ingresos = [
      Ingreso(
        descripcion: 'Nómina',
        importe: 2000,
        categoria: 'Salario',
        fecha: ahora,
        recibido: true,
      ),
      Ingreso(
        descripcion: 'Venta',
        importe: 150,
        categoria: 'Ventas',
        fecha: ahora.subtract(const Duration(days: 2)),
        recibido: true,
      ),
    ];

    await preferencias.setString(
      'gastos',
      jsonEncode(gastos.map((gasto) => gasto.toJson()).toList()),
    );
    await preferencias.setString(
      'ingresos',
      jsonEncode(ingresos.map((ingreso) => ingreso.toJson()).toList()),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Datos de prueba cargados')));
  }

  Future<void> _vaciarDatos() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vaciar todos los datos'),
        content: const Text(
          '¿Quieres eliminar todos los gastos e ingresos guardados?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString('gastos', '[]');
    await preferencias.setString('ingresos', '[]');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Todos los datos han sido eliminados')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _OpcionAjustes(
          icono: Icons.dark_mode,
          titulo: 'Modo oscuro',
          subtitulo: 'Cambia el aspecto visual de la aplicación',
          accion: Switch(
            value: _modoOscuro,
            onChanged: (valor) {
              setState(() => _modoOscuro = valor);
              widget.onCambiarTema(valor);
              _guardarPreferencias('modoOscuro', valor);
            },
          ),
          colorIcono: colores.primary,
        ),
        const Divider(height: 1),
        _OpcionAjustes(
          icono: Icons.cloud_upload_outlined,
          titulo: 'Carga datos de prueba',
          subtitulo: 'Añade datos temporales de ingresos y gastos para realizar pruebas',
          onTap: _cargarDatosDePrueba,
          colorIcono: colores.primary,
        ),
        const Divider(height: 1),
        _OpcionAjustes(
          icono: Icons.folder_outlined,
          titulo: 'Vaciar todos los datos',
          subtitulo: 'Elimina gastos e ingresos almacenados',
          onTap: _vaciarDatos,
          colorIcono: colores.primary,
        ),
        const Divider(height: 1),
        _OpcionAjustes(
          icono: Icons.exit_to_app,
          titulo: 'Salir de la aplicación',
          subtitulo: 'Cierra Control de Gastos',
          onTap: () => SystemNavigator.pop(),
          colorIcono: colores.primary,
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _OpcionAjustes extends StatelessWidget {
  const _OpcionAjustes({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.colorIcono,
    this.accion,
    this.onTap,
  });

  final IconData icono;
  final String titulo;
  final String subtitulo;
  final Color colorIcono;
  final Widget? accion;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 112,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Icon(icono, size: 31, color: colorIcono),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: TextStyle(
                        color: colorIcono,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.72),
                        fontSize: 14,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              if (accion != null) ...[const SizedBox(width: 12), accion!],
            ],
          ),
        ),
      ),
    );
  }
}
