class Admin {
  final String id;
  final String usuario;

  Admin({
    required this.id,
    required this.usuario,
  });

  factory Admin.fromMap(Map<String, dynamic> data, String documentId) {
    return Admin(
      id: documentId,
      usuario: data['usuario'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'usuario': usuario,
    };
  }
}