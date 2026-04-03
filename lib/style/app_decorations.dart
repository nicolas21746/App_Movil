import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppDecorations {
  // Decoración para los inputs de Login/Registro
  static BoxDecoration classicInput = BoxDecoration(
    borderRadius: BorderRadius.circular(50),
    color: Colors.white,
    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
  );

  // Botón con gradiente
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
  );
}