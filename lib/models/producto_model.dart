class Producto {
  final String id;
  final String nombre;
  final double precio;
  final String categoria;
  final String descripcion;
  final String material;
  final int stock;
  final String imagen;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.categoria,
    required this.descripcion,
    required this.material,
    required this.stock,
    required this.imagen,
  });

  factory Producto.fromMap(Map<String, dynamic> data, String documentId) {
    return Producto(
      id: documentId,
      nombre: data['nombre'] ?? '',
      precio: (data['precio'] ?? 0).toDouble(),
      categoria: data['categoria'] ?? '',
      descripcion: data['descripcion'] ?? '',
      material: data['material'] ?? '',
      stock: data['stock'] ?? 0,
      imagen: data['imagen'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'precio': precio,
      'categoria': categoria,
      'descripcion': descripcion,
      'material': material,
      'stock': stock,
      'imagen': imagen,
    };
  }
}