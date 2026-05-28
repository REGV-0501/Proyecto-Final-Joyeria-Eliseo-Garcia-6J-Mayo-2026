import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/product_provider.dart';
import '../../utils/constants.dart';

class AddEditProductScreen extends StatefulWidget {
  final Map<String, dynamic>? product;
  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _nombreCtrl    = TextEditingController();
  final _precioCtrl    = TextEditingController();
  final _descCtrl      = TextEditingController();
  final _imagenUrlCtrl = TextEditingController();
  String? _categoriaSeleccionada;
  bool _isLoading = false;

  bool get _esEdicion => widget.product != null;

  @override
  void initState() {
    super.initState();
    if (_esEdicion) {
      _nombreCtrl.text        = widget.product!['nombre']      ?? '';
      _precioCtrl.text        = widget.product!['precio'].toString();
      _descCtrl.text          = widget.product!['descripcion'] ?? '';
      _imagenUrlCtrl.text     = widget.product!['imagen']      ?? '';
      _categoriaSeleccionada  = widget.product!['categoria_id'];
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _descCtrl.dispose();
    _imagenUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_nombreCtrl.text.trim().isEmpty || _precioCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El nombre y el precio son obligatorios')));
      return;
    }
    if (_categoriaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona una categoría')));
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      'nombre'      : _nombreCtrl.text.trim(),
      'precio'      : double.tryParse(_precioCtrl.text.trim()) ?? 0,
      'descripcion' : _descCtrl.text.trim(),
      'imagen'      : _imagenUrlCtrl.text.trim(),
      'categoria_id': _categoriaSeleccionada,
    };

    final provider = Provider.of<ProductProvider>(context, listen: false);
    try {
      if (_esEdicion) {
        await provider.editarProducto(widget.product!['idBase'], data);
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto actualizado ✅')));
      } else {
        await provider.agregarProducto(data);
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto creado ✅')));
      }
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final categorias = Provider.of<ProductProvider>(context).categorias;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAdminAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_esEdicion ? 'Editar Producto' : 'Nuevo Producto', style: GoogleFonts.lora(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
            const SizedBox(height: 20),

            _buildInput(_nombreCtrl, 'Nombre del producto'),
            const SizedBox(height: 15),

            _buildInput(_precioCtrl, 'Precio (Ej. 199.99)', isNumber: true),
            const SizedBox(height: 15),

            // DROPDOWN DE CATEGORÍAS REALES
            DropdownButtonFormField<String>(
              value: _categoriaSeleccionada,
              decoration: InputDecoration(
                filled: true, fillColor: AppColors.inputFill,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
              hint: const Text('Selecciona una Categoría'),
              items: categorias.map((cat) => DropdownMenuItem<String>(value: cat['id'], child: Text(cat['nombre']))).toList(),
              onChanged: (value) => setState(() => _categoriaSeleccionada = value),
            ),
            const SizedBox(height: 15),

            // URL DE LA IMAGEN CON PREVISUALIZACIÓN
            _buildInput(_imagenUrlCtrl, 'URL de la Imagen (https://...)', onChange: (_) => setState(() {})),
            if (_imagenUrlCtrl.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Center(
                  child: Image.network(
                    _imagenUrlCtrl.text,
                    height: 100,
                    errorBuilder: (c, e, s) => const Text('URL inválida', style: TextStyle(color: Colors.red)),
                  ),
                ),
              ),
            const SizedBox(height: 15),

            TextField(
              controller: _descCtrl, maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Descripción',
                filled: true, fillColor: AppColors.inputFill,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton, minimumSize: const Size(double.infinity, 50)),
              onPressed: _isLoading ? null : _guardar,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(_esEdicion ? 'Actualizar Producto' : 'Guardar Producto', style: const TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String hint, {bool isNumber = false, Function(String)? onChange}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      onChanged: onChange,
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