class Cliente {
  final String id;
  final String usuario;
  final String direccion;
  final String correo;

  Cliente({
    required this.id,
    required this.usuario,
    required this.direccion,
    required this.correo,
  });

  factory Cliente.fromMap(Map<String, dynamic> data, String documentId) {
    return Cliente(
      id: documentId,
      usuario: data['usuario'] ?? '',
      direccion: data['direccion'] ?? '',
      correo: data['correo'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'usuario': usuario,
      'direccion': direccion,
      'correo': correo,
    };
  }
}