import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/admin_provider.dart';
import '../../utils/constants.dart';

class AdminOrderDetailScreen extends StatefulWidget {
  final Map<String, dynamic> pedido;

  const AdminOrderDetailScreen({super.key, required this.pedido});

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  late String _estadoActual;

  @override
  void initState() {
    super.initState();
    _estadoActual = widget.pedido['estado'] ?? 'Pendiente';
  }

  Future<void> _actualizarEstado() async {
    final provider = Provider.of<AdminProvider>(context, listen: false);
    await provider.updateEstadoPedido(widget.pedido['id'], _estadoActual);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Estado actualizado')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAdminAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detalle Pedido:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            // Simulación visual de los productos en el pedido (como en la Imagen 4/8)
            Card(
              elevation: 0,
              color: Colors.transparent,
              child: ListTile(
                leading: Container(width: 60, height: 60, color: Colors.grey[200], child: const Icon(Icons.image)),
                title: const Text('Contenido del pedido (Simulado)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                subtitle: Text('Oro rosa 14K\n\$${widget.pedido['total']}', style: const TextStyle(fontSize: 12)),
              ),
            ),
            const Divider(),
            
            const Text('Información de Envío:', style: TextStyle(fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
            const SizedBox(height: 5),
            Text('Dirección: ${widget.pedido['direccion'] ?? 'No registrada'}', style: const TextStyle(fontSize: 12)),
            Text('Nombre: ${widget.pedido['usuario']}', style: const TextStyle(fontSize: 12)),
            const Text('Costo: Gratis', style: TextStyle(fontSize: 12)),
            
            const SizedBox(height: 20),
            
            // Selector de Estado
            Row(
              children: [
                const Icon(Icons.local_shipping, size: 30),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _estadoActual,
                  items: ['Pendiente', 'En camino', 'Entregado'].map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value, style: const TextStyle(color: AppColors.greenButton)));
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() => _estadoActual = newValue!);
                  },
                ),
              ],
            ),
            
            const SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton, minimumSize: const Size(120, 40)),
                onPressed: _actualizarEstado,
                child: const Text('OK', style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
  PreferredSizeWidget _buildAdminAppBar(BuildContext context) {
    return AppBar(
      toolbarHeight: 140, backgroundColor: Colors.transparent, automaticallyImplyLeading: false, elevation: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('lib/utils/logo.png', height: 100),
                      const SizedBox(height: 5),
                      Text('Panel de Administrador - Joyería B', style: GoogleFonts.lora(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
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
