import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control de Gastos',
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

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Gastos'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: const Color.fromARGB(255, 218, 213, 213),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_balance_wallet,
                size: 80,
                color: Color.fromARGB(255, 197, 114, 218),
              ),
              const SizedBox(height: 30),
              const Text(
                'Bienvenido',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Text(
                'Gestiona tus gastos personales\n'
                'de forma sencilla y eficiente.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, color: Colors.grey[700]),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 210,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const NuevoGastoPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Nuevo gasto',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Estadísticas',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Ajustes'),
        ],
      ),
    );
  }
}

class NuevoGastoPage extends StatefulWidget {
  const NuevoGastoPage({super.key});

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

  String? _validarImporte(String? valor) {
    final importe = double.tryParse(valor?.trim().replaceAll(',', '.') ?? '');
    if (importe == null || !importe.isFinite || importe <= 0) {
      return 'El importe debe ser mayor que cero';
    }
    return null;
  }

  void _guardarGasto() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gasto guardado correctamente')),
      );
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

  String get _fechaFormateada =>
      '${_fecha.day.toString().padLeft(2, '0')}/'
      '${_fecha.month.toString().padLeft(2, '0')}/${_fecha.year}';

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
                subtitle: Text(_fechaFormateada),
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
                icon: const Icon(Icons.save_outlined),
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
