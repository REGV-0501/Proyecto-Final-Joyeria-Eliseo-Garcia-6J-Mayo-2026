import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/cart_provider.dart';
import '../../utils/constants.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final items = cartProvider.items;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 15),
                  Text('Tu carrito está vacío',
                      style: GoogleFonts.lora(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Ver Productos', style: TextStyle(color: Colors.white)),
                  )
                ],
              ),
            )
          : Column(
              children: [
                // LISTA DE PRODUCTOS EN EL CARRITO
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final prod = item.product;
                      final imagenUrl = prod['imagen']?.toString() ?? '';
                      final nombre = prod['nombre']?.toString() ?? 'Sin nombre';
                      final precio = (prod['precio'] ?? 0).toDouble();
                      final subtotalItem = precio * item.quantity;

                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              // IMAGEN
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: imagenUrl.isNotEmpty
                                    ? Image.network(imagenUrl,
                                        width: 70, height: 70, fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => Container(
                                            width: 70, height: 70,
                                            color: Colors.grey[200],
                                            child: const Icon(Icons.broken_image)))
                                    : Container(width: 70, height: 70,
                                        color: Colors.grey[200],
                                        child: const Icon(Icons.image, color: Colors.grey)),
                              ),
                              const SizedBox(width: 12),

                              // NOMBRE Y PRECIO
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(nombre,
                                        style: GoogleFonts.lora(fontWeight: FontWeight.bold, fontSize: 14),
                                        maxLines: 2, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Text('\$${subtotalItem.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                            color: AppColors.greenButton,
                                            fontWeight: FontWeight.bold, fontSize: 15)),
                                  ],
                                ),
                              ),

                              // CONTROLES DE CANTIDAD
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      // CONTROLES DE CANTIDAD — reemplaza los onPressed en la ListView
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                        onPressed: () {
                                          final id = prod['id']?.toString() ?? prod['idBase']?.toString() ?? prod['nombre']?.toString() ?? '';
                                          cartProvider.reducirProducto(id);
                                        },
                                      ),
                                      Text('${item.quantity}',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline, color: AppColors.greenButton),
                                        onPressed: () => cartProvider.agregarProducto(prod),
                                      ),
                                      // ...
                                      GestureDetector(
                                        onTap: () {
                                          final id = prod['id']?.toString() ?? prod['idBase']?.toString() ?? prod['nombre']?.toString() ?? '';
                                          cartProvider.eliminarProducto(id);
                                        },
                                        child: const Text('Eliminar', style: TextStyle(color: Colors.red, fontSize: 12)),
                                      )
                                    ],
                                  ),
                                  // BOTÓN ELIMINAR
                                  GestureDetector(
                                    onTap: () => cartProvider.eliminarProducto(prod['idBase']),
                                    child: const Text('Eliminar',
                                        style: TextStyle(color: Colors.red, fontSize: 12)),
                                  )
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // RESUMEN Y BOTÓN DE PAGO
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -3))],
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Subtotal (${cartProvider.totalItems} productos):',
                              style: const TextStyle(fontSize: 15, color: Colors.grey)),
                          Text('\$${cartProvider.subtotal.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.greenButton,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                          ),
                          child: Text('Proceder al Pago',
                              style: GoogleFonts.lora(color: Colors.white, fontSize: 16)),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      toolbarHeight: 140,
      backgroundColor: Colors.transparent,
      automaticallyImplyLeading: false,
      elevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => Navigator.pop(context)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('lib/utils/logo.png', height: 50),
                      const SizedBox(height: 5),
                      Text('Mi Carrito',
                          style: GoogleFonts.lora(
                              color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}