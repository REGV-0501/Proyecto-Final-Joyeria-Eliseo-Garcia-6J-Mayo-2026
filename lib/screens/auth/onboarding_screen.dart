import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import 'login_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: PageView( // ESTO DA EL EFECTO DE DESLIZAR
          children: [
            // PÁGINA 1: Logo y Textos
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Imagen de ejemplo de logo web
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      'https://img.freepik.com/vector-premium/letra-b-logo-joyeria-lujo_417369-12.jpg',
                      height: 120, width: 120, fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Joyería B', style: AppStyles.logoStyle),
                  const SizedBox(height: 10),
                  Text('El lujo a tu alcance', style: AppStyles.subtitleStyle),
                  const SizedBox(height: 30),
                  Text(
                    'Descubre la elegancia y la esencia de la belleza con nuestra exclusiva colección. Desliza para comenzar tu experiencia.',
                    style: AppStyles.bodyTextLight,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.arrow_back_ios, color: Colors.white54, size: 16),
                      Text(' Desliza ', style: TextStyle(color: Colors.white54)),
                    ],
                  )
                ],
              ),
            ),
            
            // PÁGINA 2: Opciones de ingreso
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Bienvenido', style: AppStyles.titleStyle),
                const SizedBox(height: 40),
                _buildRoleButton(context, 'Soy Administrador', 'admin'),
                const SizedBox(height: 20),
                _buildRoleButton(context, 'Soy Cliente', 'client'),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRoleButton(BuildContext context, String text, String role) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        minimumSize: const Size(250, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => LoginScreen(role: role)));
      },
      child: Text(text, style: GoogleFonts.lora(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }
}