class Ingreso {
  const Ingreso({
    required this.descripcion,
    required this.importe,
    required this.categoria,
    required this.fecha,
    required this.recibido,
  });

  final String descripcion;
  final double importe;
  final String categoria;
  final DateTime fecha;
  final bool recibido;

  Map<String, Object> toJson() => {
    'descripcion': descripcion,
    'importe': importe,
    'categoria': categoria,
    'fecha': fecha.toIso8601String(),
    'recibido': recibido,
  };

  factory Ingreso.fromJson(Map<String, dynamic> json) {
    return Ingreso(
      descripcion: json['descripcion'] as String,
      importe: (json['importe'] as num).toDouble(),
      categoria: json['categoria'] as String,
      fecha: DateTime.parse(json['fecha'] as String),
      recibido: json['recibido'] as bool,
    );
  }

  String get fechaFormateada =>
      '${fecha.day.toString().padLeft(2, '0')}/'
      '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  String get importeFormateado =>
      '€ ${importe.toStringAsFixed(2).replaceAll('.', ',')}';
}
