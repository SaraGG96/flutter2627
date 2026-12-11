import 'package:material_ui/material_ui.dart';

import '../models/ingreso.dart';

class NuevoIngresoPage extends StatefulWidget {
  const NuevoIngresoPage({super.key, this.onGuardar, this.ingreso});

  final Future<void> Function(Ingreso ingreso)? onGuardar;
  final Ingreso? ingreso;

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
  void initState() {
    super.initState();
    final ingreso = widget.ingreso;
    if (ingreso != null) {
      _descripcionController.text = ingreso.descripcion;
      _importeController.text = ingreso.importe.toString();
      _categoria = ingreso.categoria;
      _fecha = ingreso.fecha;
      _recibido = ingreso.recibido;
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

  String? _validarImporte(String? valor) {
    final importe = double.tryParse(valor?.trim().replaceAll(',', '.') ?? '');
    if (importe == null || !importe.isFinite || importe <= 0) {
      return 'El importe debe ser mayor que cero';
    }
    return null;
  }

  Future<void> _guardarIngreso() async {
    if (!_formKey.currentState!.validate()) return;

    final ingresoGuardado = Ingreso(
      descripcion: _descripcionController.text.trim(),
      importe: double.parse(
        _importeController.text.trim().replaceAll(',', '.'),
      ),
      categoria: _categoria!,
      fecha: _fecha,
      recibido: _recibido,
    );
    try {
      await widget.onGuardar?.call(ingresoGuardado);
    } on StateError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el ingreso')),
      );
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop(ingresoGuardado);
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
        title: Text(
          widget.ingreso == null ? 'Nuevo ingreso' : 'Editar ingreso',
        ),
      ),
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
