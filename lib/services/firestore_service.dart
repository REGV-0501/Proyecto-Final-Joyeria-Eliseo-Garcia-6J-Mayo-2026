import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Crear un documento en una colección específica
  Future<void> addDocument(String collection, Map<String, dynamic> data) async {
    try {
      await _db.collection(collection).add(data);
    } catch (e) {
      print("Error agregando documento a $collection: $e");
    }
  }

  // Crear un documento con un ID específico (Útil para vincular el Auth UID con la tabla Cliente/Admin)
  Future<void> setDocument(String collection, String docId, Map<String, dynamic> data) async {
    try {
      await _db.collection(collection).doc(docId).set(data);
    } catch (e) {
      print("Error seteando documento en $collection: $e");
    }
  }

  // Leer todos los documentos de una colección (Retorna un Stream para tiempo real)
  Stream<QuerySnapshot> streamCollection(String collection) {
    return _db.collection(collection).snapshots();
  }

  // Obtener un documento específico
  Future<DocumentSnapshot> getDocument(String collection, String docId) async {
    return await _db.collection(collection).doc(docId).get();
  }

  // Actualizar un documento
  Future<void> updateDocument(String collection, String docId, Map<String, dynamic> data) async {
    try {
      await _db.collection(collection).doc(docId).update(data);
    } catch (e) {
      print("Error actualizando documento en $collection: $e");
    }
  }

  // Borrar un documento
  Future<void> deleteDocument(String collection, String docId) async {
    try {
      await _db.collection(collection).doc(docId).delete();
    } catch (e) {
      print("Error borrando documento en $collection: $e");
    }
  }
}