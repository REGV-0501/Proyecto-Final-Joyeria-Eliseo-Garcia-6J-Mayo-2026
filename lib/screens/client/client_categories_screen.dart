import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/product_provider.dart';
import '../../utils/constants.dart';
import 'product_detail_screen.dart'; // <-- NUEVO

class ClientCategoriesScreen extends StatelessWidget {
  final String categoriaId;
  final String categoriaNombre;

  const ClientCategoriesScreen({
    super.key,
    required this.categoriaId,
    required this.categoriaNombre,
  });

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);

    final productosFiltrados = productProvider.productos
        .where((prod) => prod['categoria_id'] == categoriaId)
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(categoriaNombre,
                style: GoogleFonts.lora(
                    fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
          ),
          Expanded(
            child: productosFiltrados.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off, size: 60, color: Colors.grey),
                        const SizedBox(height: 15),
                        Text('No hay productos en esta categoría',
                            style: GoogleFonts.lora(color: Colors.grey, fontSize: 16)),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: productosFiltrados.length,
                    itemBuilder: (context, index) {
                      final prod = productosFiltrados[index];
                      final imagenUrl = prod['imagen']?.toString() ?? '';
                      final precio = prod['precio']?.toString() ?? '0';
                      final nombre = prod['nombre']?.toString() ?? 'Sin nombre';

                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(product: prod)),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 3))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                  child: imagenUrl.isNotEmpty
                                      ? Image.network(
                                          imagenUrl,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          loadingBuilder: (context, child, progress) =>
                                              progress == null ? child : const Center(child: CircularProgressIndicator()),
                                          errorBuilder: (c, e, s) => Container(
                                              color: Colors.grey[200],
                                              child: const Icon(Icons.broken_image, color: Colors.grey)),
                                        )
                                      : Container(
                                          color: Colors.grey[200],
                                          width: double.infinity,
                                          child: const Icon(Icons.image, color: Colors.grey, size: 40)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(nombre,
                                        style: GoogleFonts.lora(
                                            fontWeight: FontWeight.bold, fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Text('\$$precio',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.greenButton,
                                            fontSize: 16)),
                                    const SizedBox(height: 8),
                                    
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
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
                      Text('Joyería B',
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