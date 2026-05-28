import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _usuarioCtrl  = TextEditingController();
  final _direccionCtrl = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final data = authProvider.currentUserData;
    _usuarioCtrl.text  = data?['usuario']   ?? '';
    _direccionCtrl.text = data?['direccion'] ?? '';
  }

  @override
  void dispose() {
    _usuarioCtrl.dispose();
    _direccionCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final uid = authProvider.user?.uid;

    if (uid != null) {
      try {
        await FirebaseFirestore.instance.collection('Cliente').doc(uid).update({
          'usuario'  : _usuarioCtrl.text.trim(),
          'direccion': _direccionCtrl.text.trim(),
        });
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Perfil actualizado ✅')));
          setState(() => _isEditing = false);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error al guardar: $e')));
        }
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final uid = authProvider.user?.uid ?? '';
    final correo = authProvider.user?.email ?? '';

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // AVATAR Y CORREO
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.black87,
                    child: Text(
                      _usuarioCtrl.text.isNotEmpty
                          ? _usuarioCtrl.text[0].toUpperCase()
                          : '?',
                      style: GoogleFonts.lora(fontSize: 36, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(correo,
                      style: const TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // DATOS DEL PERFIL
            Text('Mis Datos',
                style: GoogleFonts.lora(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            _buildField(
              label: 'Nombre de usuario',
              controller: _usuarioCtrl,
              icon: Icons.person_outline,
              enabled: _isEditing,
            ),
            const SizedBox(height: 15),
            _buildField(
              label: 'Dirección',
              controller: _direccionCtrl,
              icon: Icons.location_on_outlined,
              enabled: _isEditing,
              maxLines: 2,
            ),
            const SizedBox(height: 25),

            // BOTONES
            if (!_isEditing)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: Text('Editar Perfil',
                      style: GoogleFonts.lora(color: Colors.white, fontSize: 15)),
                  onPressed: () => setState(() => _isEditing = true),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.grey),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () => setState(() => _isEditing = false),
                      child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.greenButton,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: _isLoading ? null : _guardarCambios,
                      child: _isLoading
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text('Guardar',
                              style: GoogleFonts.lora(color: Colors.white, fontSize: 15)),
                    ),
                  ),
                ],
              ),

            const Divider(height: 40),

            // MIS PEDIDOS
            Text('Mis Pedidos',
                style: GoogleFonts.lora(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('Pedido')
                  .where('usuario_id', isEqualTo: uid)
                  .orderBy('fecha', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text('Aún no tienes pedidos',
                          style: GoogleFonts.lora(color: Colors.grey, fontSize: 15)),
                    ),
                  );
                }

                final pedidos = snapshot.data!.docs;

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pedidos.length,
                  itemBuilder: (context, index) {
                    final pedido = pedidos[index].data() as Map<String, dynamic>;
                    final estado = pedido['estado']?.toString() ?? 'Pendiente';
                    final total  = pedido['total'];
                    final fecha  = pedido['fecha']?.toDate();

                    Color estadoColor;
                    switch (estado) {
                      case 'Enviado':   estadoColor = Colors.blue;  break;
                      case 'Entregado': estadoColor = AppColors.greenButton; break;
                      case 'Cancelado': estadoColor = Colors.red;   break;
                      default:          estadoColor = Colors.orange;
                    }

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long_outlined, color: Colors.black87),
                        title: Text('Pedido #${pedidos[index].id.substring(0, 6).toUpperCase()}',
                            style: GoogleFonts.lora(fontWeight: FontWeight.bold)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total: \$${total?.toStringAsFixed(2) ?? '0.00'}'),
                            if (fecha != null)
                              Text('${fecha.day}/${fecha.month}/${fecha.year}',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                              color: estadoColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: estadoColor)),
                          child: Text(estado,
                              style: TextStyle(color: estadoColor, fontSize: 12,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool enabled = true,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: enabled ? AppColors.inputFill : Colors.grey[100],
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[200]!)),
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
                      Text('Mi Perfil',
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