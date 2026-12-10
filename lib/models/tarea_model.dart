class Tarea {
  final int? id;
  final String titulo;
  final String descripcion;
  final bool completada;
  final DateTime fechaCreacion;

  const Tarea({
    this.id,
    required this.titulo,
    this.descripcion = '',
    this.completada = false,
    required this.fechaCreacion,
  });

  factory Tarea.fromMap(Map<String, dynamic> map) {
    return Tarea(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      descripcion: (map['descripcion'] ?? '') as String,
      completada: (map['completada'] as int) == 1,
      fechaCreacion:
          DateTime.tryParse(map['fecha_creacion'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'titulo': titulo,
      'descripcion': descripcion,
      'completada': completada ? 1 : 0,
      'fecha_creacion': fechaCreacion.toIso8601String(),
    };
  }
}
