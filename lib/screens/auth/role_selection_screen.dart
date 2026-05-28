import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Añadida la importación de la fuente
import '../../utils/constants.dart';
import 'login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Aplicamos el fondo degradado oscuro
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: Image.asset('lib/utils/logo.png', height: 250), // <-- Pon el nombre exacto de tu imagen
               ), // Ya lo reconoce correctamente
              const SizedBox(height: 50),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 0, 128, 66),
                  foregroundColor: Colors.black,
                  minimumSize: const Size(250, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen(role: 'admin'))),
                child: Text('Soy Administrador', style: GoogleFonts.lora(fontSize: 16, fontWeight: FontWeight.w400)),
              ),
              const SizedBox(height: 150),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 0, 128, 66),
                  foregroundColor: Colors.black,
                  minimumSize: const Size(250, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen(role: 'client'))),
                child: Text('Soy Cliente', style: GoogleFonts.lora(fontSize: 16, fontWeight: FontWeight.w400)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}