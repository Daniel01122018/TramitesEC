class Institucion {
  final String id;
  final String nombre;
  final String descripcion;

  Institucion({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  factory Institucion.fromMap(Map<String, dynamic> map, String id) {
    return Institucion(
      id: id,
      nombre: map['nombre'] ?? '',
      descripcion: map['descripcion'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
    };
  }
}
