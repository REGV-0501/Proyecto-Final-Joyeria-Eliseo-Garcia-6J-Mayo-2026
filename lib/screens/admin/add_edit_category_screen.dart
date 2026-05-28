import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/product_provider.dart';
import '../../utils/constants.dart';

class AddEditCategoryScreen extends StatefulWidget {
  final Map<String, dynamic>? categoriaData;

  const AddEditCategoryScreen({super.key, this.categoriaData});

  @override
  State<AddEditCategoryScreen> createState() => _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends State<AddEditCategoryScreen> {
  final _nombreCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.categoriaData != null) {
      _nombreCtrl.text = widget.categoriaData!['nombre'];
    }
  }

  Future<void> _guardar() async {
    final provider = Provider.of<ProductProvider>(context, listen: false);
    if (widget.categoriaData == null) {
      await provider.agregarCategoria(_nombreCtrl.text);
    } else {
      // Implementa updateCategoria en tu provider si lo necesitas
      // await provider.updateCategoria(widget.categoriaData!['id'], {'nombre': _nombreCtrl.text});
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAdminAppBar(context),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.categoriaData == null ? 'Agregar Categoría' : 'Editar Categoría', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Row(
              children: [
                const SizedBox(width: 80, child: Text('Nombre:')),
                Expanded(
                  child: TextField(
                    controller: _nombreCtrl,
                    decoration: InputDecoration(
                      filled: true, fillColor: AppColors.inputFill,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton),
                icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                label: const Text('Guardar', style: TextStyle(color: Colors.white)),
                onPressed: _guardar,
              ),
            )
          ],
        ),
      ),
    );
  }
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
