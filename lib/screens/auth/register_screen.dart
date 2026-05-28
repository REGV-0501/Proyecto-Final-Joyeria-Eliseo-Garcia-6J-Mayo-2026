import 'package:flutter/material.dart';
import 'package:joyeriab/screens/auth/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _dirCtrl = TextEditingController();
  bool _isLoading = false;

  void _registrar() async {
    setState(() => _isLoading = true);
    try {
      await Provider.of<AuthProvider>(context, listen: false).registerCliente(
        _emailCtrl.text.trim(),
        _passCtrl.text.trim(),
        _nombreCtrl.text.trim(),
        _dirCtrl.text.trim(),
      );
      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // FONDO BLANCO
      // ENCABEZADO GIGANTE CON SOLO EL LOGO
      appBar: AppBar(
        toolbarHeight: 140, // Altura más grande
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white), // Botón regresar
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
          child: SafeArea(
            child: Center(
              child: Image.asset('lib/utils/logo.png', height: 150),
            ),
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Hola, Bienvenido', style: GoogleFonts.lora(color: Colors.black, fontSize: 24, fontWeight: FontWeight.w400)),
              const SizedBox(height: 50),
              Text('Nombre Completo:', style: GoogleFonts.lora(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w400)),
              _buildInput(_nombreCtrl),
              const SizedBox(height: 20),
              Text('Correo:', style: GoogleFonts.lora(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w400)),
              _buildInput(_emailCtrl),
              const SizedBox(height: 20),
              Text('Contraseña:', style: GoogleFonts.lora(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w400)),
              _buildInput(_passCtrl, obscure: true),
              const SizedBox(height: 20),
              Text('Direccion:', style: GoogleFonts.lora(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w400)),
              _buildInput(_dirCtrl),
              const SizedBox(height: 70),
              
              _isLoading
                  ? const CircularProgressIndicator(color: AppColors.greenButton)
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.greenButton,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      onPressed: _registrar,
                      child: const Text('Ingresar', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
              TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen(role: 'client'))),
                  child: const Text('¿Ya tienes cuenta? Inicia sesion', style: TextStyle(color: Color.fromARGB(255, 53, 49, 247))),
                )
              
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, {bool obscure = false}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      decoration: InputDecoration(
        filled: true, fillColor: AppColors.inputFill,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      ),
    );
  }
}