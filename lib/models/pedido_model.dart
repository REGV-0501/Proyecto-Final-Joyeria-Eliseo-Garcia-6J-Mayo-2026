class Pedido {
  final String id;
  final String usuario; // ID o nombre del cliente
  final String direccion;
  final double costoenvio;
  final double precioproducto;
  final double total;
  final String estado; // Pendiente, En camino, Entregado
  final List<dynamic> items; // Aquí guardaremos los IDs y cantidades del carrito

  Pedido({
    required this.id,
    required this.usuario,
    required this.direccion,
    required this.costoenvio,
    required this.precioproducto,
    required this.total,
    required this.estado,
    required this.items,
  });

  factory Pedido.fromMap(Map<String, dynamic> data, String documentId) {
    return Pedido(
      id: documentId,
      usuario: data['usuario'] ?? '',
      direccion: data['direccion'] ?? '',
      costoenvio: (data['costoenvio'] ?? 0).toDouble(),
      precioproducto: (data['precioproducto'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      estado: data['estado'] ?? 'Pendiente',
      items: data['items'] ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'usuario': usuario,
      'direccion': direccion,
      'costoenvio': costoenvio,
      'precioproducto': precioproducto,
      'total': total,
      'estado': estado,
      'items': items,
    };
  }
}