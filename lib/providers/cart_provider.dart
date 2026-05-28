import 'package:flutter/material.dart';

class CartItem {
  final Map<String, dynamic> product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(
      0, (sum, item) => sum + ((item.product['precio'] is num ? item.product['precio'] : double.tryParse(item.product['precio'].toString()) ?? 0) * item.quantity));

  String _getProductId(Map<String, dynamic> product) {
    // Soporta 'id', 'idBase', o usa el nombre como fallback
    return product['id']?.toString() ??
        product['idBase']?.toString() ??
        product['nombre']?.toString() ??
        '';
  }

  void agregarProducto(Map<String, dynamic> product) {
    final productId = _getProductId(product);
    final index = _items.indexWhere((item) => _getProductId(item.product) == productId);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void reducirProducto(String productId) {
    final index = _items.indexWhere((item) => _getProductId(item.product) == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void eliminarProducto(String productId) {
    _items.removeWhere((item) => _getProductId(item.product) == productId);
    notifyListeners();
  }

  void vaciarCarrito() {
    _items.clear();
    notifyListeners();
  }
}