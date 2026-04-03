//import 'dart:convert';
import 'package:app_de_chats/services/auth_services.dart';
import 'package:app_de_chats/style/app_colors.dart';
import 'package:app_de_chats/widgets/boton.dart';
import 'package:app_de_chats/widgets/input.dart';
import 'package:flutter/material.dart';

class Registro extends StatefulWidget {
  const Registro({super.key});

  @override
  State<Registro> createState() => _RegistroState();
}

class _RegistroState extends State<Registro> {
  final TextEditingController controllerUser = TextEditingController();
  final TextEditingController controllerPass = TextEditingController();
  final TextEditingController controllerEmail = TextEditingController();

  String mensaje = '';
  bool cargando = false;

  Future<void> registrarUsuario() async {
    setState(() => cargando = true);

    final resultado = await AuthService.register(
      controllerUser.text, 
      controllerPass.text, 
      controllerEmail.text
    );

    setState(() {
      mensaje = resultado.message;
      cargando = false;
    });

    if (resultado.success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resultado.message)));
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }
  
  @override
  void dispose() {
    controllerUser.dispose();
    controllerPass.dispose();
    controllerEmail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Crear Cuenta"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text("Regístrate",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: AppColors.primary
              ),
            ),

            const SizedBox(height: 30),

            //Campo de usuario
            CustomInput(
              controller: controllerUser,
              hintText: "Usuario",
              icon: Icons.person
            ),
            const SizedBox(height: 15),

            //Campo de email
            CustomInput(
              controller: controllerEmail,
              hintText: "Email",
              icon: Icons.email
            ),
            const SizedBox(height: 15),

            //Campo de pasword
            CustomInput(
              controller: controllerPass,
              hintText: "Contraseña",
              icon: Icons.lock,
              isPassword: true,
            ),
            const SizedBox(height: 40),

            cargando
                ? const CircularProgressIndicator()
                :PrimaryButton(
                  text: "Registrarme",
                  onPressed: registrarUsuario,
                ),

            const SizedBox(height: 15),

            TextButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text("¿Ya tienes cuenta? Inicia sesión"),
            ),

            const SizedBox(height: 10),

            Text(mensaje, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
