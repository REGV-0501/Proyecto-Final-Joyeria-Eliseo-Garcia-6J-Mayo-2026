import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/constants.dart';
import 'client_categories_screen.dart';
import 'profile_screen.dart';
import 'product_detail_screen.dart'; // <-- NUEVO
import 'cart_screen.dart';
import '../../providers/cart_provider.dart';

class HomeClientScreen extends StatelessWidget {
  const HomeClientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    
    final productProvider = Provider.of<ProductProvider>(context);
    final productos = productProvider.productos;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildClientAppBar(context),
      drawer: _buildClientDrawer(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text('Lo más destacado',
                style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
          ),
          Expanded(
            child: productos.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: productos.length,
                    itemBuilder: (context, index) {
                      final prod = productos[index];
                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: prod)),
                        ),
                        child: _buildProductCard(context, prod),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Map<String, dynamic> prod) {
    final imagenUrl = prod['imagen']?.toString() ?? '';
    final precio = prod['precio']?.toString() ?? '0';
    final nombre = prod['nombre']?.toString() ?? 'Sin nombre';

    return Container(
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
                    style: GoogleFonts.lora(fontWeight: FontWeight.bold, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('\$$precio',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.greenButton, fontSize: 16)),
                const SizedBox(height: 8),
                
              ],
            ),
          )
        ],
      ),
    );
  }

  PreferredSizeWidget _buildClientAppBar(BuildContext context) {
    return AppBar(
      toolbarHeight: 140,
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                const SizedBox(width: 48),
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
                Consumer<CartProvider>(
                  builder: (context, cart, _) => Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 28),
                        onPressed: () => Navigator.push(
                            context, MaterialPageRoute(builder: (_) => const CartScreen())),
                      ),
                      if (cart.totalItems > 0)
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                                color: AppColors.greenButton, shape: BoxShape.circle),
                            child: Text(
                              '${cart.totalItems}',
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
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

  Widget _buildClientDrawer(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final categorias = Provider.of<ProductProvider>(context).categorias;

    return Drawer(
      child: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Theme(
          data: Theme.of(context).copyWith(
              listTileTheme: const ListTileThemeData(textColor: Colors.white, iconColor: Colors.white)),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: Colors.white24))),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person_outline, size: 50, color: Colors.white),
                      const SizedBox(height: 10),
                      Text('Mi Perfil', style: GoogleFonts.lora(color: Colors.white, fontSize: 18))
                    ],
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: Text('Inicio', style: GoogleFonts.lora()),
                onTap: () => Navigator.pop(context),
              ),
              ExpansionTile(
                leading: const Icon(Icons.category, color: Colors.white),
                title: Text('Categorías', style: GoogleFonts.lora(color: Colors.white)),
                iconColor: Colors.white,
                collapsedIconColor: Colors.white,
                children: categorias.isEmpty
                    ? [const ListTile(title: Text('Sin categorías', style: TextStyle(color: Colors.white60)))]
                    : categorias.map((cat) {
                        return ListTile(
                          contentPadding: const EdgeInsets.only(left: 40),
                          title: Text(cat['nombre'], style: GoogleFonts.lora(color: Colors.white)),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClientCategoriesScreen(
                                  categoriaId: cat['id'],
                                  categoriaNombre: cat['nombre'],
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text('Mi Perfil', style: GoogleFonts.lora()),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.shopping_bag),
                title: Text('Mis Pedidos', style: GoogleFonts.lora()),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                },
              ),
              const Divider(color: Colors.white24),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.redAccent)),
                onTap: () async {
                  Navigator.pop(context);
                  await authProvider.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}