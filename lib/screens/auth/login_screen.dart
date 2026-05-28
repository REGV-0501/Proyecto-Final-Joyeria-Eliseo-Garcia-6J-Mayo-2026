import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isLoading = false;

  void _iniciarSesion() async {
    setState(() => _isLoading = true);
    try {
      await Provider.of<AuthProvider>(context, listen: false).login(_emailCtrl.text.trim(), _passCtrl.text.trim());
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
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
              child: Image.asset('lib/utils/logo.png', height: 150), // <-- Pon el nombre exacto de tu imagen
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
               // Cambio a color Negro porque el fondo ahora es blanco
              Text('Hola, Bienvenido', style: GoogleFonts.lora(color: Colors.black, fontSize: 24, fontWeight: FontWeight.w400)),
              const SizedBox(height: 80),
              Text('Correo:', style: GoogleFonts.lora(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w400)),
              TextField(
                controller: _emailCtrl,
                decoration: InputDecoration(filled: true, fillColor: AppColors.inputFill, border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none)),
              ),
              const SizedBox(height: 80),
              Text('Contraseña:', style: GoogleFonts.lora(color: Colors.black, fontSize: 16, fontWeight: FontWeight.w400)),
              TextField(
                controller: _passCtrl, obscureText: true,
                decoration: InputDecoration(filled: true, fillColor: AppColors.inputFill, border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none)),
              ),
              const SizedBox(height: 70),
              
              _isLoading ? const CircularProgressIndicator(color: AppColors.greenButton)
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.greenButton, minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
                      onPressed: _iniciarSesion,
                      child: const Text('Ingresar', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
              
              const SizedBox(height: 20),
              if (widget.role == 'client')
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: const Text('¿No tienes cuenta? Crea una', style: TextStyle(color: Color.fromARGB(255, 53, 49, 247))),
                )
            ],
          ),
        ),
      ),
    );
  }
}