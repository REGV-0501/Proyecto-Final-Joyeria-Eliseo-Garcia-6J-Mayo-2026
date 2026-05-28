class Categoria {
  final String id;
  final String nombre;

  Categoria({
    required this.id,
    required this.nombre,
  });

  factory Categoria.fromMap(Map<String, dynamic> data, String documentId) {
    return Categoria(
      id: documentId,
      nombre: data['nombre'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
    };
  }
}