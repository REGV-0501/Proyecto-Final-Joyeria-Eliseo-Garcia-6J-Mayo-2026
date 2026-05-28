import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/admin_provider.dart';
import '../../utils/constants.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Conectado 100% a Firebase a través del provider
    final adminProvider = Provider.of<AdminProvider>(context);
    final pedidos = adminProvider.pedidos;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAdminAppBar(context),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gestión de Pedidos', style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
            const SizedBox(height: 20),
            Expanded(
              child: pedidos.isEmpty
                  ? const Center(child: Text("No hay pedidos registrados en la base de datos."))
                  : ListView.builder(
                      itemCount: pedidos.length,
                      itemBuilder: (context, index) {
                        final pedido = pedidos[index];
                        final estado = pedido['estado'] ?? 'Pendiente';
                        
                        return Card(
                          color: Colors.white, elevation: 2,
                          child: ListTile(
                            leading: Icon(
                              Icons.local_shipping, 
                              color: estado == 'Pendiente' ? Colors.orange : Colors.green
                            ),
                            title: Text('Orden: ${pedido['idBase']}', style: GoogleFonts.lora(fontWeight: FontWeight.bold)),
                            subtitle: Text('Cliente: ${pedido['usuario'] ?? 'Desconocido'}\nDirección: ${pedido['direccion'] ?? 'Sin dirección'}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('\$${pedido['total']}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenButton)),
                                Text(estado.toString(), style: TextStyle(fontSize: 12, color: estado == 'Pendiente' ? Colors.orange : Colors.green)),
                              ],
                            ),
                            isThreeLine: true,
                            onTap: () {
                               // TODO: Pantalla cambiar estado de pedido
                               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por hacer: Cambiar estado a Enviado')));
                            },
                          ),
                        );
                      },
                    ),
            )
          ],
        ),
      ),
    );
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
}