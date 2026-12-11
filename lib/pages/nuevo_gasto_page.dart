import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/gasto.dart';

class NuevoGastoPage extends StatefulWidget {
  const NuevoGastoPage({super.key, this.onGuardar, this.gasto});

  final Future<void> Function(Gasto gasto)? onGuardar;
  final Gasto? gasto;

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
  void initState() {
    super.initState();
    final gasto = widget.gasto;
    if (gasto != null) {
      _descripcionController.text = gasto.descripcion;
      _importeController.text = gasto.importe.toString();
      _categoria = gasto.categoria;
      _fecha = gasto.fecha;
      _pagado = gasto.pagado;
    }
  }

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
      final gastoGuardado = Gasto(
        descripcion: _descripcionController.text.trim(),
        importe: double.parse(
          _importeController.text.trim().replaceAll(',', '.'),
        ),
        categoria: _categoria!,
        fecha: _fecha,
        pagado: _pagado,
      );
      try {
        await widget.onGuardar?.call(gastoGuardado);
      } on StateError {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar el gasto')),
        );
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pop(gastoGuardado);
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
      appBar: AppBar(
        title: Text(widget.gasto == null ? 'Nuevo gasto' : 'Editar gasto'),
      ),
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
