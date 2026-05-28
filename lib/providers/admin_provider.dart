import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> _pedidos = [];
  List<Map<String, dynamic>> _proveedores = [];
  
  int _usuariosActivosCount = 0;
  int _pedidosPendientesCount = 0;

  List<Map<String, dynamic>> get pedidos => _pedidos;
  List<Map<String, dynamic>> get proveedores => _proveedores;
  Map<String, dynamic> get usuariosActivos => {'total': _usuariosActivosCount};
  int get usuariosActivosCount => _usuariosActivosCount;
  int get pedidosPendientesCount => _pedidosPendientesCount;

  AdminProvider() {
    _escucharColecciones();
  }

  // Esta función crea un "túnel" en tiempo real con Firebase
  void _escucharColecciones() {
    // 1. Escuchar total de Clientes registrados
    _firestore.collection('Cliente').snapshots().listen((snapshot) {
      _usuariosActivosCount = snapshot.docs.length;
      notifyListeners();
    });

    // 2. Escuchar Pedidos y contar los "Pendientes"
    _firestore.collection('Pedido').snapshots().listen((snapshot) {
      _pedidos = snapshot.docs.map((doc) => {'idBase': doc.id, ...doc.data()}).toList();
      // Filtramos cuantos tienen el estado en 'Pendiente'
      _pedidosPendientesCount = _pedidos.where((p) => p['estado'] == 'Pendiente').length;
      notifyListeners();
    });

    // 3. Escuchar Proveedores (para usar en su respectiva pantalla)
    _firestore.collection('Proveedor').snapshots().listen((snapshot) {
      _proveedores = snapshot.docs.map((doc) => {'idBase': doc.id, ...doc.data()}).toList();
      notifyListeners();
    });
  }

  Future<void> fetchProveedores() async {
    final snap = await _firestore.collection('Proveedor').get();
    _proveedores = snap.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    notifyListeners();
  }

  Future<void> addProveedor(Map<String, dynamic> data) async {
    await _firestore.collection('Proveedor').add(data);
    await fetchProveedores();
  }

  Future<void> deleteProveedor(String id) async {
    await _firestore.collection('Proveedor').doc(id).delete();
    await fetchProveedores();
  }

  // --- MÉTODOS DE PEDIDOS (Lectura admin y compras de usuario) ---
  Future<void> fetchPedidos() async {
    final snap = await _firestore.collection('Pedido').get();
    _pedidos = snap.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    notifyListeners();
  }

  Future<void> createPedido(Map<String, dynamic> data) async {
    await _firestore.collection('Pedido').add(data);
    await fetchPedidos();
  }

  Future<void> updateEstadoPedido(String id, String nuevoEstado) async {
    await _firestore.collection('Pedido').doc(id).update({'estado': nuevoEstado});
    await fetchPedidos();
  }
  // ── PROVEEDORES ────────────────────────────────────────
  Future<void> agregarProveedor(Map<String, dynamic> data) async {
    await _firestore.collection('Proveedor').add(data);
  }

  Future<void> editarProveedor(String id, Map<String, dynamic> data) async {
    await _firestore.collection('Proveedor').doc(id).update(data);
  }

  Future<void> eliminarProveedor(String id) async {
    await _firestore.collection('Proveedor').doc(id).delete();
  }
}