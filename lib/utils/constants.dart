import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primaryRed = Color(0xFF4F0000); // Rojo Oscuro exacto
  static const Color greenButton = Color(0xFF008042); // Verde exacto
  static const Color inputFill = Color(0xFFF5F5F5);

  // DEGRADADO CORREGIDO
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF000000), Color(0xFF4F0000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  static Widget gradientAppBar() {
    return Container(decoration: const BoxDecoration(gradient: backgroundGradient));
  }

}

class AppStyles {
  // Estilos de texto claros (Para cuando el fondo es el degradado como en el Onboarding o el Menú)
  static TextStyle logoStyle = GoogleFonts.lora(
    color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2
  );
  static TextStyle titleStyle = GoogleFonts.lora(
    color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold
  );
  static TextStyle subtitleStyle = GoogleFonts.lora(
    color: Colors.white70, fontSize: 16, fontStyle: FontStyle.italic
  );
  static TextStyle bodyTextLight = GoogleFonts.lora(
    color: Colors.white70, fontSize: 14, height: 1.5
  );
}