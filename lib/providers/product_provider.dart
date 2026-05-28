import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> _productos = [];
  List<Map<String, dynamic>> _categorias = [];

  List<Map<String, dynamic>> get productos => _productos;
  List<Map<String, dynamic>> get categorias => _categorias;

  ProductProvider() {
    _escucharProductos();
    _escucharCategorias();
  }

  void _escucharProductos() {
    _firestore.collection('Producto').snapshots().listen((snapshot) {
      _productos = snapshot.docs.map((doc) => {'idBase': doc.id, ...doc.data()}).toList();
      notifyListeners();
    });
  }

  void _escucharCategorias() {
    _firestore.collection('Categoria').snapshots().listen((snapshot) {
      _categorias = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      notifyListeners();
    });
  }

  // ── PRODUCTOS ──────────────────────────────────────────
  Future<void> agregarProducto(Map<String, dynamic> data) async {
    await _firestore.collection('Producto').add(data);
  }

  Future<void> editarProducto(String id, Map<String, dynamic> data) async {
    await _firestore.collection('Producto').doc(id).update(data);
  }

  Future<void> eliminarProducto(String id) async {
    await _firestore.collection('Producto').doc(id).delete();
  }

  // ── CATEGORÍAS ─────────────────────────────────────────
  Future<void> agregarCategoria(String nombre) async {
    await _firestore.collection('Categoria').add({'nombre': nombre});
  }

  Future<void> editarCategoria(String id, String nuevoNombre) async {
    await _firestore.collection('Categoria').doc(id).update({'nombre': nuevoNombre});
  }

  Future<void> eliminarCategoria(String id) async {
    await _firestore.collection('Categoria').doc(id).delete();
  }
}