import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/product_provider.dart';
import '../../utils/constants.dart';
import 'add_edit_product_screen.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  // Diálogo de confirmación antes de borrar
  void _confirmarEliminar(BuildContext context, String id, String nombre) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Eliminar Producto', style: GoogleFonts.lora()),
        content: Text('¿Estás seguro de eliminar "$nombre"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await Provider.of<ProductProvider>(context, listen: false).eliminarProducto(id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto eliminado ✅')));
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final productos = productProvider.productos;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAdminAppBar(context),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Productos', style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton),
                  icon: const Icon(Icons.add, color: Colors.white, size: 18),
                  label: const Text('Agregar', style: TextStyle(color: Colors.white)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditProductScreen())),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: productos.isEmpty
                  ? const Center(child: Text("No hay productos registrados en la base de datos."))
                  : ListView.builder(
                      itemCount: productos.length,
                      itemBuilder: (context, index) {
                        final prod = productos[index];
                        final imagenUrl = prod['imagen'] ?? '';

                        return Card(
                          color: Colors.white,
                          elevation: 2,
                          child: ListTile(
                            // Miniatura del producto
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: imagenUrl.isNotEmpty
                                  ? Image.network(imagenUrl, width: 50, height: 50, fit: BoxFit.cover,
                                      errorBuilder: (c, e, s) => Container(width: 50, height: 50, color: Colors.grey[200], child: const Icon(Icons.broken_image)))
                                  : Container(width: 50, height: 50, color: Colors.grey[200], child: const Icon(Icons.image, color: Colors.grey)),
                            ),
                            title: Text(prod['nombre'] ?? '', style: GoogleFonts.lora(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text('\$${prod['precio']}', style: const TextStyle(color: AppColors.greenButton, fontWeight: FontWeight.bold)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // BOTÓN EDITAR
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => AddEditProductScreen(product: prod)),
                                  ),
                                ),
                                // BOTÓN ELIMINAR
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _confirmarEliminar(context, prod['idBase'], prod['nombre']),
                                ),
                              ],
                            ),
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
                      Image.asset('lib/utils/logo.png', height: 50),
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