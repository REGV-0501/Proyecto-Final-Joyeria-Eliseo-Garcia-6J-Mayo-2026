import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../providers/product_provider.dart';
// import '../../providers/admin_provider.dart'; // Para leer usuarios/pedidos después
import '../../utils/constants.dart';
import 'admin_products_screen.dart';
import 'admin_categories_screen.dart'; 
import 'admin_orders_screen.dart';
import 'admin_providers_screen.dart';

class HomeAdminScreen extends StatelessWidget {
  const HomeAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Escuchamos a los providers para contar datos reales en el futuro (ahora simulados)
    final productProvider = Provider.of<ProductProvider>(context);
    final adminProvider = Provider.of<AdminProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      
      // ENCABEZADO A 140px CON LOGO CENTRAL
      appBar: AppBar(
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 48), // Balance para centrar el logo
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('lib/utils/logo.png', height: 110),
                        const SizedBox(height: 5),
                        Text('Panel de Administrador - Joyería B', style: GoogleFonts.lora(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),            

      endDrawer: _buildAdminDrawer(context),
      
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Resumen', style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
            const SizedBox(height: 20),
            // LOS 3 RECUADROS DE COLORES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _dashboardCard('Pedidos', adminProvider.pedidos.length.toString(), const Color.fromARGB(255, 183, 12, 152), Icons.inventory),
                _dashboardCard('Productos', productProvider.productos.length.toString(), Colors.blue, Icons.inventory),
                _dashboardCard('Usuarios', adminProvider.usuariosActivosCount.toString(), const Color.fromARGB(255, 9, 153, 42), Icons.people),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardCard(String title, String value, Color color, IconData icon) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))]
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // MENÚ LATERAL SEPARADO PARA LIMPIEZA
  Widget _buildAdminDrawer(BuildContext context) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient), // Solo menú degradado
        child: Theme(
            data: Theme.of(context).copyWith(listTileTheme: const ListTileThemeData(textColor: Colors.white, iconColor: Colors.white)),
            child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Image.asset('lib/utils/logo.png', height: 200),
              ListTile(title: Text('Productos', style: GoogleFonts.lora()), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminProductsScreen())); }),
              ListTile(title: Text('Categorías', style: GoogleFonts.lora()), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCategoriesScreen())); }),
              ListTile(title: Text('Pedidos', style: GoogleFonts.lora()), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminOrdersScreen())); }),
              ListTile(title: Text('Proveedores', style: GoogleFonts.lora()), trailing: const Icon(Icons.arrow_forward_ios, size: 14), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminProvidersScreen())); }),
              const Divider(color: Colors.white24),
              ListTile(leading: const Icon(Icons.logout, color: Colors.redAccent), title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent)), onTap: () => Provider.of<AuthProvider>(context, listen: false).logout()),
            ],
          ),
        ),
      ),
    );
  }
}