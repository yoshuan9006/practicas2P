class Equipo {
  final int? id;
  final String codigo;
  final String nombre;
  final String categoria;
  final String estado;
  final String? rutaFoto;
  final DateTime fechaRegistro;

  const Equipo({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.categoria,
    required this.estado,
    this.rutaFoto,
    required this.fechaRegistro,
  });

  factory Equipo.fromMap(Map<String, dynamic> map) {
    return Equipo(
      id: map['id'] as int?,
      codigo: map['codigo'] as String,
      nombre: map['nombre'] as String,
      categoria: map['categoria'] as String,
      estado: map['estado'] as String,
      rutaFoto: map['ruta_foto'] as String?,
      fechaRegistro: DateTime.tryParse(map['fecha_registro'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'codigo': codigo,
      'nombre': nombre,
      'categoria': categoria,
      'estado': estado,
      'ruta_foto': rutaFoto,
      'fecha_registro': fechaRegistro.toIso8601String(),
    };
  }
}