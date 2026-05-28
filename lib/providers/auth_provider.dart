import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  String _userRole = 'none'; // 'admin', 'client', o 'none'
  bool _isLoading = true;
  Map<String, dynamic>? _currentUserData; // NUEVO: Para guardar tus datos de Firestore

  User? get user => _user;
  String get userRole => _userRole;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get currentUserData => _currentUserData; // El Perfil usa este

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      _fetchUserRole();
    });
  }

  Future<void> _fetchUserRole() async {
    _isLoading = true;
    notifyListeners();

    if (_user != null) {
      // 1. Revisar si es admin
      var adminDoc = await _firestore.collection('Admin').doc(_user!.uid).get();
      if (adminDoc.exists) {
        _userRole = 'admin';
        _currentUserData = adminDoc.data();
      } else {
        // 2. Si no es admin, buscar en clientes
        var clientDoc = await _firestore.collection('Cliente').doc(_user!.uid).get();
        if (clientDoc.exists) {
          _userRole = 'client';
          _currentUserData = clientDoc.data();
        } else {
          _userRole = 'none';
          _currentUserData = null;
        }
      }
    } else {
      _userRole = 'none';
      _currentUserData = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  // --- MÉTODOS DE LOGIN Y REGISTRO IGUALES ---
  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> registerCliente(String email, String password, String nombre, String direccion) async {
    UserCredential cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _firestore.collection('Cliente').doc(cred.user!.uid).set({
      'id': cred.user!.uid,
      'usuario': nombre,
      'correo': email,
      'direccion': direccion,
    });
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}