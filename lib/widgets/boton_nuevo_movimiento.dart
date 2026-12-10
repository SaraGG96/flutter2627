import 'package:material_ui/material_ui.dart';

class BotonNuevoMovimiento extends StatelessWidget {
  const BotonNuevoMovimiento({
    super.key,
    required this.texto,
    required this.onPressed,
  });

  final String texto;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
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
}
