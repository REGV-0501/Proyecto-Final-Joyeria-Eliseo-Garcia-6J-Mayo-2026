class Proveedor {
  final String id;
  final String nombre;
  final String material;
  final String contacto;

  Proveedor({
    required this.id,
    required this.nombre,
    required this.material,
    required this.contacto,
  });

  factory Proveedor.fromMap(Map<String, dynamic> data, String documentId) {
    return Proveedor(
      id: documentId,
      nombre: data['nombre'] ?? '',
      material: data['material'] ?? '',
      contacto: data['contacto'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'material': material,
      'contacto': contacto,
    };
  }
}