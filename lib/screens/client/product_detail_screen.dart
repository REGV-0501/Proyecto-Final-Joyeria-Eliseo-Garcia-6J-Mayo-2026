import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/constants.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final nombre      = product['nombre']?.toString()      ?? 'Sin nombre';
    final precio      = product['precio']?.toString()      ?? '0';
    final descripcion = product['descripcion']?.toString() ?? 'Sin descripción';
    final imagen      = product['imagen']?.toString()      ?? '';
    final material    = product['material']?.toString()    ?? 'No especificado';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IMAGEN PRINCIPAL
            SizedBox(
              width: double.infinity,
              height: 300,
              child: imagen.isNotEmpty
                  ? Image.network(
                      imagen, fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) =>
                          progress == null ? child : const Center(child: CircularProgressIndicator()),
                      errorBuilder: (c, e, s) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.broken_image, size: 80, color: Colors.grey)),
                    )
                  : Container(color: Colors.grey[200],
                      child: const Icon(Icons.image, size: 80, color: Colors.grey)),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NOMBRE Y PRECIO
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(nombre,
                            style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 10),
                      Text('\$$precio',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold,
                              color: AppColors.greenButton)),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // MATERIAL
                  Row(
                    children: [
                      const Icon(Icons.diamond_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 5),
                      Text('Material: $material',
                          style: const TextStyle(color: Colors.grey, fontSize: 14)),
                    ],
                  ),
                  const Divider(height: 30),

                  // DESCRIPCIÓN
                  Text('Descripción',
                      style: GoogleFonts.lora(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(descripcion,
                      style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.6)),
                  const SizedBox(height: 30),

                  // BOTÓN AGREGAR AL CARRITO
                  SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.greenButton,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      icon: const Icon(Icons.shopping_cart, color: Colors.white),
                      label: Text('Agregar al Carrito',
                          style: GoogleFonts.lora(color: Colors.white, fontSize: 16)),
                      onPressed: () {
                        Provider.of<CartProvider>(context, listen: false).agregarProducto(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$nombre agregado al carrito ✅'),
                            
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 15),

                  // BOTÓN COMPRAR AHORA
                  SizedBox(
                    width: double.infinity, height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.black87),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      icon: const Icon(Icons.bolt, color: Colors.black87),
                      label: Text('Comprar Ahora',
                          style: GoogleFonts.lora(color: Colors.black87, fontSize: 16)),
                      onPressed: () {
                        // Agrega al carrito y va directo al checkout
                        Provider.of<CartProvider>(context, listen: false).agregarProducto(product);
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CheckoutScreen()));
                      },
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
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
                      Text('Detalle del Producto',
                          style: GoogleFonts.lora(
                              color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                // ÍCONO DE CARRITO CON BADGE EN EL DETALLE
                Consumer<CartProvider>(
                  builder: (context, cart, _) => Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 28),
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CartScreen())),
                      ),
                      if (cart.totalItems > 0)
                        Positioned(
                          right: 6, top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                                color: AppColors.greenButton, shape: BoxShape.circle),
                            child: Text('${cart.totalItems}',
                                style: const TextStyle(color: Colors.white, fontSize: 10)),
                          ),
                        )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}