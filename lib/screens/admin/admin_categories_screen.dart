import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/product_provider.dart';
import '../../utils/constants.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  // DIÁLOGO REUTILIZABLE PARA AGREGAR O EDITAR
  void _mostrarDialogo(BuildContext context, {Map<String, dynamic>? categoria}) {
    final ctrl = TextEditingController(text: categoria?['nombre'] ?? '');
    final provider = Provider.of<ProductProvider>(context, listen: false);
    final esEdicion = categoria != null;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(esEdicion ? 'Editar Categoría' : 'Nueva Categoría', style: GoogleFonts.lora()),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Nombre de la categoría',
            filled: true, fillColor: AppColors.inputFill,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton),
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              if (esEdicion) {
                await provider.editarCategoria(categoria!['id'], ctrl.text.trim());
              } else {
                await provider.agregarCategoria(ctrl.text.trim());
              }
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(esEdicion ? 'Categoría actualizada ✅' : 'Categoría creada ✅')));
              }
            },
            child: Text(esEdicion ? 'Actualizar' : 'Guardar', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final categorias = productProvider.categorias;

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
                Text('Categorías', style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton),
                  icon: const Icon(Icons.add, color: Colors.white, size: 18),
                  label: const Text('Agregar', style: TextStyle(color: Colors.white)),
                  onPressed: () => _mostrarDialogo(context),
                )
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: categorias.isEmpty
                  ? const Center(child: Text("No hay categorías registradas."))
                  : ListView.builder(
                      itemCount: categorias.length,
                      itemBuilder: (context, index) {
                        final cat = categorias[index];
                        return Card(
                          color: Colors.white, elevation: 2,
                          child: ListTile(
                            title: Text(cat['nombre'], style: GoogleFonts.lora(fontWeight: FontWeight.bold)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // BOTÓN EDITAR
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _mostrarDialogo(context, categoria: cat),
                                ),
                                // BOTÓN ELIMINAR
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () async {
                                    await productProvider.eliminarCategoria(cat['id']);
                                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Categoría eliminada')));
                                  },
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