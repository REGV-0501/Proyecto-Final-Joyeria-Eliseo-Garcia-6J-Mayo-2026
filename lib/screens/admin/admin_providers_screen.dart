import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/admin_provider.dart';
import '../../utils/constants.dart';
import 'add_edit_provider_screen.dart';

class AdminProvidersScreen extends StatelessWidget {
  const AdminProvidersScreen({super.key});

  // Diálogo de confirmación antes de borrar
  void _confirmarEliminar(BuildContext context, String id, String nombre) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Eliminar Proveedor', style: GoogleFonts.lora()),
        content: Text('¿Estás seguro de eliminar a "$nombre"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await Provider.of<AdminProvider>(context, listen: false).eliminarProveedor(id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Proveedor eliminado ✅')));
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
    final adminProvider = Provider.of<AdminProvider>(context);
    final proveedores = adminProvider.proveedores;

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
                Text('Proveedores', style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton),
                  icon: const Icon(Icons.add, color: Colors.white, size: 18),
                  label: const Text('Agregar', style: TextStyle(color: Colors.white)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditProviderScreen())),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: proveedores.isEmpty
                  ? const Center(child: Text("No hay proveedores registrados en la base de datos."))
                  : ListView.builder(
                      itemCount: proveedores.length,
                      itemBuilder: (context, index) {
                        final prov = proveedores[index];
                        return Card(
                          color: Colors.white,
                          elevation: 2,
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFEEEEEE),
                              child: Icon(Icons.business, color: Colors.blueGrey),
                            ),
                            title: Text(prov['nombre'] ?? 'Sin nombre', style: GoogleFonts.lora(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text('Material: ${prov['material'] ?? ''}\nContacto: ${prov['contacto'] ?? ''}'),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // BOTÓN EDITAR
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => AddEditProviderScreen(providerData: prov)),
                                  ),
                                ),
                                // BOTÓN ELIMINAR
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _confirmarEliminar(context, prov['idBase'], prov['nombre']),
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