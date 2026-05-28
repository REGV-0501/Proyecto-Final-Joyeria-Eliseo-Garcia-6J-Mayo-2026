import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/admin_provider.dart';
import '../../utils/constants.dart';

class AddEditProviderScreen extends StatefulWidget {
  final Map<String, dynamic>? providerData;
  const AddEditProviderScreen({super.key, this.providerData});

  @override
  State<AddEditProviderScreen> createState() => _AddEditProviderScreenState();
}

class _AddEditProviderScreenState extends State<AddEditProviderScreen> {
  final _nombreCtrl   = TextEditingController();
  final _materialCtrl = TextEditingController();
  final _contactoCtrl = TextEditingController();
  bool _isLoading = false;

  bool get _esEdicion => widget.providerData != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      _nombreCtrl.text   = widget.providerData!['nombre']   ?? '';
      _materialCtrl.text = widget.providerData!['material'] ?? '';
      _contactoCtrl.text = widget.providerData!['contacto'] ?? '';
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _materialCtrl.dispose();
    _contactoCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_nombreCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El nombre es obligatorio')));
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      'nombre'  : _nombreCtrl.text.trim(),
      'material': _materialCtrl.text.trim(),
      'contacto': _contactoCtrl.text.trim(),
    };

    final provider = Provider.of<AdminProvider>(context, listen: false);
    try {
      if (_esEdicion) {
        await provider.editarProveedor(widget.providerData!['idBase'], data);
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Proveedor actualizado ✅')));
      } else {
        await provider.agregarProveedor(data);
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Proveedor creado ✅')));
      }
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    setState(() => _isLoading = false);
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
            Text(_esEdicion ? 'Editar Proveedor' : 'Nuevo Proveedor', style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
            const SizedBox(height: 20),
            _buildInput(_nombreCtrl,   'Nombre del proveedor (Ej. OroMax S.A.)'),
            const SizedBox(height: 15),
            _buildInput(_materialCtrl, 'Material principal (Ej. Oro 18k, Plata)'),
            const SizedBox(height: 15),
            _buildInput(_contactoCtrl, 'Teléfono o correo de contacto'),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton, minimumSize: const Size(double.infinity, 50)),
              onPressed: _isLoading ? null : _guardar,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(_esEdicion ? 'Actualizar Proveedor' : 'Guardar Proveedor', style: const TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: hint, filled: true, fillColor: AppColors.inputFill,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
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