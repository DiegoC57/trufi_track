/// Modelo de datos para una línea de trufi.
/// Representa toda la información necesaria de una línea de transporte público.
class LineaTrufi {
  final String id;
  final String numeroLinea;
  final String nombre;
  final String tipo; // "normal" o "especial"
  final String recorrido;
  final String paradaSalida;
  final String paradaFinal;
  final String circulacion;
  final String horarioInicio;
  final String horarioFinal;
  final String fotoTrufi; // asset path o URL
  final String fotoMapa; // asset path o URL
  final String color; // Color hex para la tarjeta

  const LineaTrufi({
    required this.id,
    required this.numeroLinea,
    required this.nombre,
    required this.tipo,
    required this.recorrido,
    required this.paradaSalida,
    required this.paradaFinal,
    required this.circulacion,
    required this.horarioInicio,
    required this.horarioFinal,
    required this.fotoTrufi,
    required this.fotoMapa,
    this.color = '#1565C0',
  });

  /// Convierte el modelo a un Map (útil para Firebase en el futuro)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'numeroLinea': numeroLinea,
      'nombre': nombre,
      'tipo': tipo,
      'recorrido': recorrido,
      'paradaSalida': paradaSalida,
      'paradaFinal': paradaFinal,
      'circulacion': circulacion,
      'horarioInicio': horarioInicio,
      'horarioFinal': horarioFinal,
      'fotoTrufi': fotoTrufi,
      'fotoMapa': fotoMapa,
      'color': color,
    };
  }

  /// Crea un LineaTrufi desde un Map (útil para Firebase en el futuro)
  factory LineaTrufi.fromMap(Map<String, dynamic> map) {
    return LineaTrufi(
      id: map['id'] ?? '',
      numeroLinea: map['numeroLinea'] ?? '',
      nombre: map['nombre'] ?? '',
      tipo: map['tipo'] ?? 'normal',
      recorrido: map['recorrido'] ?? '',
      paradaSalida: map['paradaSalida'] ?? '',
      paradaFinal: map['paradaFinal'] ?? '',
      circulacion: map['circulacion'] ?? '',
      horarioInicio: map['horarioInicio'] ?? '',
      horarioFinal: map['horarioFinal'] ?? '',
      fotoTrufi: map['fotoTrufi'] ?? '',
      fotoMapa: map['fotoMapa'] ?? '',
      color: map['color'] ?? '#1565C0',
    );
  }

  /// Verifica si la línea coincide con una búsqueda
  bool matchesSearch(String query) {
    final lowerQuery = query.toLowerCase();
    return numeroLinea.toLowerCase().contains(lowerQuery) ||
        nombre.toLowerCase().contains(lowerQuery) ||
        recorrido.toLowerCase().contains(lowerQuery) ||
        paradaSalida.toLowerCase().contains(lowerQuery) ||
        paradaFinal.toLowerCase().contains(lowerQuery);
  }
}
