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
  final bool activa;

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
    this.activa = true,
  });

  /// Convierte el modelo a un Map (útil para Firebase en el futuro)
  Map<String, dynamic> toMap() {
    return {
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
      'activa': activa,
    };
  }

  /// Crea un LineaTrufi desde un Map (útil para Firebase en el futuro)
  factory LineaTrufi.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return LineaTrufi(
      id: id.isNotEmpty ? id : map['id'] ?? '',
      numeroLinea: map['numeroLinea'] ?? '',
      nombre: map['nombre'] ?? '',
      tipo: map['tipo'] ?? 'normal',
      recorrido: map['recorrido'] ?? '',
      paradaSalida: map['paradaSalida'] ?? '',
      paradaFinal: map['paradaFinal'] ?? '',
      circulacion: map['circulacion'] ?? 'Ida y Vuelta',
      horarioInicio: map['horarioInicio'] ?? '',
      horarioFinal: map['horarioFinal'] ?? '',
      fotoTrufi: map['fotoTrufi'] ?? 'assets/images/trufi_default.png',
      fotoMapa: map['fotoMapa'] ?? 'assets/images/route_map.png',
      color: map['color'] ?? '#1565C0',
      activa: map['activa'] ?? true,
    );
  }

  /// Copia una línea cambiando solo algunos campos.
  LineaTrufi copyWith({
    String? id,
    String? numeroLinea,
    String? nombre,
    String? tipo,
    String? recorrido,
    String? paradaSalida,
    String? paradaFinal,
    String? circulacion,
    String? horarioInicio,
    String? horarioFinal,
    String? fotoTrufi,
    String? fotoMapa,
    String? color,
    bool? activa,
  }) {
    return LineaTrufi(
      id: id ?? this.id,
      numeroLinea: numeroLinea ?? this.numeroLinea,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      recorrido: recorrido ?? this.recorrido,
      paradaSalida: paradaSalida ?? this.paradaSalida,
      paradaFinal: paradaFinal ?? this.paradaFinal,
      circulacion: circulacion ?? this.circulacion,
      horarioInicio: horarioInicio ?? this.horarioInicio,
      horarioFinal: horarioFinal ?? this.horarioFinal,
      fotoTrufi: fotoTrufi ?? this.fotoTrufi,
      fotoMapa: fotoMapa ?? this.fotoMapa,
      color: color ?? this.color,
      activa: activa ?? this.activa,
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
  bool get esNormal => tipo == 'normal';
  bool get esEspecial => tipo == 'especial';
}
