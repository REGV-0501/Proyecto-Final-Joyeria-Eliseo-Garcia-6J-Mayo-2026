import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/constants.dart';
import 'package:google_fonts/google_fonts.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _direccionCtrl = TextEditingController();
  final double _costoEnvio = 99.00; // Costo fijo de envío
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-llenar la dirección guardada del usuario si existe
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _direccionCtrl.text = authProvider.currentUserData?['direccion'] ?? '';
  }

  @override
  void dispose() {
    _direccionCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmarPedido() async {
    if (_direccionCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor ingresa una dirección de entrega')));
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final subtotal = cartProvider.subtotal;
    final total = subtotal + _costoEnvio;

    // Construir lista de productos del pedido
    final itemsPedido = cartProvider.items.map((item) => {
      'producto_id'  : item.product['idBase'],
      'nombre'       : item.product['nombre'],
      'precio'       : item.product['precio'],
      'cantidad'     : item.quantity,
      'subtotal'     : (item.product['precio'] ?? 0) * item.quantity,
    }).toList();

    try {
      // Guardar el pedido en Firestore
      await FirebaseFirestore.instance.collection('Pedido').add({
        'usuario_id'      : authProvider.user?.uid,
        'usuario'         : authProvider.currentUserData?['usuario'] ?? authProvider.user?.email,
        'direccion'       : _direccionCtrl.text.trim(),
        'costoenvio'      : _costoEnvio,
        'precioproducto'  : subtotal,
        'total'           : total,
        'estado'          : 'Pendiente',
        'items'           : itemsPedido,
        'fecha'           : FieldValue.serverTimestamp(),
      });

      // Vaciar el carrito después de confirmar
      cartProvider.vaciarCarrito();

      if (context.mounted) {
        // Mostrar pantalla de éxito
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const _OrderSuccessScreen()),
          (route) => route.isFirst,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al procesar el pedido: $e')));
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final subtotal = cartProvider.subtotal;
    final total = subtotal + _costoEnvio;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // SECCIÓN DE ENTREGA
            Text('Dirección de Entrega',
                style: GoogleFonts.lora(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _direccionCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Calle, número, colonia, ciudad...',
                filled: true,
                fillColor: AppColors.inputFill,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 25),

            // RESUMEN DE PRODUCTOS
            Text('Resumen del Pedido',
                style: GoogleFonts.lora(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...cartProvider.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.product['nombre']} x${item.quantity}',
                          style: const TextStyle(fontSize: 14),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '\$${((item.product['precio'] ?? 0) * item.quantity).toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                )),

            const Divider(height: 30),

            // DESGLOSE DE COSTOS
            _buildCostRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            _buildCostRow('Costo de envío', '\$${_costoEnvio.toStringAsFixed(2)}'),
            const Divider(height: 25),
            _buildCostRow('Total', '\$${total.toStringAsFixed(2)}',
                isBold: true, color: AppColors.greenButton),

            const SizedBox(height: 30),

            // BOTÓN CONFIRMAR PEDIDO
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.greenButton,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                icon: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.check_circle_outline, color: Colors.white),
                label: Text(_isLoading ? 'Procesando...' : 'Confirmar Pedido',
                    style: GoogleFonts.lora(color: Colors.white, fontSize: 16)),
                onPressed: _isLoading ? null : _confirmarPedido,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCostRow(String label, String value,
      {bool isBold = false, Color color = Colors.black}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: isBold ? 16 : 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: Colors.grey[700])),
        Text(value,
            style: TextStyle(
                fontSize: isBold ? 18 : 14,
                fontWeight: FontWeight.bold,
                color: color)),
      ],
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
                      Text('Confirmar Pedido',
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

// PANTALLA DE ÉXITO AL CONFIRMAR EL PEDIDO
class _OrderSuccessScreen extends StatelessWidget {
  const _OrderSuccessScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 100, color: AppColors.greenButton),
              const SizedBox(height: 20),
              Text('¡Pedido Confirmado!',
                  style: GoogleFonts.lora(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              Text(
                'Tu pedido ha sido registrado exitosamente. Pronto recibirás tu joya en la dirección indicada.',
                style: const TextStyle(fontSize: 15, color: Colors.grey, height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.greenButton,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                  child: Text('Volver al Inicio',
                      style: GoogleFonts.lora(color: Colors.white, fontSize: 16)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}